#!/usr/bin/env python3
"""Deterministic CLI for inspecting and editing Moby-Dick scene-layout JSON.

Examples:
  python3 tools/scene_layout.py list
  python3 tools/scene_layout.py inspect spouter-inn-common-room
  python3 tools/scene_layout.py validate
  python3 tools/scene_layout.py move spouter-inn-bedroom player 323 657
  python3 tools/scene_layout.py height spouter-inn-breakfast-room queequeg-at-breakfast 535
  python3 tools/scene_layout.py polygon spouter-inn-common-room bar-counter-collision occlusionPolygon '[{"x":10,"y":20},{"x":30,"y":25},{"x":20,"y":40}]'
  python3 tools/scene_layout.py apply spouter-inn-bedroom /tmp/spouter-inn-bedroom.json --dry-run
"""
from __future__ import annotations

import argparse
import json
import math
import os
import struct
import sys
import tempfile
from pathlib import Path
from typing import Any

DEFAULT_ROOT = Path(__file__).resolve().parent.parent


def read_json(path: Path) -> dict[str, Any]:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read JSON {path}: {exc}") from exc
    if not isinstance(value, dict):
        raise ValueError(f"Expected a JSON object in {path}")
    return value


def scene_path(root: Path, scene_id: str) -> Path:
    if Path(scene_id).name != scene_id:
        raise ValueError(f"Invalid scene id: {scene_id}")
    stem = scene_id[:-5] if scene_id.endswith(".json") else scene_id
    return root / "assets" / f"{stem}.json"


def load_scene(root: Path, scene_id: str) -> tuple[Path, dict[str, Any]]:
    path = scene_path(root, scene_id)
    data = read_json(path)
    if data.get("sceneId") != path.stem:
        raise ValueError(f"sceneId mismatch in {path}: {data.get('sceneId')!r}")
    return path, data


def write_json_atomic(path: Path, data: dict[str, Any]) -> None:
    content = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    fd, tmp_name = tempfile.mkstemp(prefix=path.name + ".", suffix=".tmp", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(content)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp_name, path)
    finally:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)


def polygon_bounds(points: list[dict[str, float]]) -> dict[str, int]:
    xs = [p["x"] for p in points]
    ys = [p["y"] for p in points]
    x, y = min(xs), min(ys)
    return {
        "x": round(x), "y": round(y),
        "width": max(1, round(max(xs) - x)),
        "height": max(1, round(max(ys) - y)),
    }


def fit_polygon_to_bounds(points: list[dict[str, Any]], old: dict[str, Any], new: dict[str, Any]) -> list[dict[str, int]]:
    old_w, old_h = old.get("width", 0) or 1, old.get("height", 0) or 1
    return [{
        "x": round(new["x"] + (p["x"] - old["x"]) * new["width"] / old_w),
        "y": round(new["y"] + (p["y"] - old["y"]) * new["height"] / old_h),
    } for p in points]


def parse_points(value: str) -> list[dict[str, float]]:
    if value.startswith("@"):
        value = Path(value[1:]).read_text(encoding="utf-8")
    try:
        raw = json.loads(value)
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"Polygon points must be a JSON array: {exc}") from exc
    if not isinstance(raw, list) or len(raw) < 3:
        raise ValueError("A polygon needs at least three points")
    points = []
    for i, point in enumerate(raw):
        if not isinstance(point, dict) or "x" not in point or "y" not in point:
            raise ValueError(f"Point {i + 1} must contain numeric x and y")
        x, y = float(point["x"]), float(point["y"])
        if not math.isfinite(x) or not math.isfinite(y):
            raise ValueError(f"Point {i + 1} has a non-finite coordinate")
        points.append({"x": round(x), "y": round(y)})
    return points


def find_target(scene: dict[str, Any], target_id: str) -> dict[str, Any]:
    for collection in ("objects", "props", "npcs"):
        for item in scene.get(collection, []):
            if item.get("id") == target_id:
                return item
    target = scene.get("measurementReferences", {}).get(target_id)
    if isinstance(target, dict):
        return target
    raise ValueError(f"No object, prop, NPC or measurement reference named {target_id!r}")


def find_actor(scene: dict[str, Any], actor_id: str) -> tuple[str, dict[str, Any] | None]:
    if actor_id in ("player", "ishmael"):
        return "player", None
    for npc in scene.get("npcs", []):
        if npc.get("id") == actor_id:
            return "npc", npc
    for obj in scene.get("objects", []):
        if obj.get("id") == actor_id and obj.get("type") == "character":
            anchor = obj.get("anchor", {})
            npc = next((n for n in scene.get("npcs", []) if n.get("anchor") == anchor), None)
            if npc:
                return "npc", npc
    raise ValueError(f"No actor named {actor_id!r}; use 'player' or an NPC/object id")


def set_actor_position(scene: dict[str, Any], actor_id: str, x: int, y: int) -> None:
    kind, actor = find_actor(scene, actor_id)
    anchor = {"x": int(x), "y": int(y)}
    if kind == "player":
        scene["player"]["start"] = anchor
        return
    assert actor is not None
    old = actor.get("anchor", {})
    actor["anchor"] = anchor
    for obj in scene.get("objects", []):
        if obj.get("type") == "character" and obj.get("anchor") == old:
            obj["anchor"] = dict(anchor)
            dx, dy = int(x) - int(old.get("x", x)), int(y) - int(old.get("y", y))
            if isinstance(obj.get("bounds"), dict):
                bounds = obj["bounds"]
                bounds["x"] = round(int(x) - bounds.get("width", 0) / 2)
                bounds["y"] = int(y) - int(bounds.get("height", actor.get("heightPx", 0)))
            if isinstance(obj.get("boundsPolygon"), list):
                obj["boundsPolygon"] = [{"x": p["x"] + dx, "y": p["y"] + dy} for p in obj["boundsPolygon"]]


def depth_scale_at(scene: dict[str, Any], y: float) -> float:
    cfg = scene["player"].get("depthScale")
    if not cfg:
        return 1.0
    depth = min(1.0, max(0.0, (y - cfg["farY"]) / (cfg["nearY"] - cfg["farY"])))
    curve = cfg["curve"]
    preserve, breakpoint = curve["preserveNearFraction"], curve["preservedBreakpointScale"]
    if depth >= preserve:
        return breakpoint + ((depth - preserve) / (1 - preserve)) * (cfg["nearScale"] - breakpoint)
    return cfg["farScale"] + math.pow(depth / preserve, curve["farEaseExponent"]) * (breakpoint - cfg["farScale"])


def visible_frame_height(root: Path) -> int:
    metadata = read_json(root / "assets" / "ishmael-spritesheet.json")
    row = metadata["directionsByRow"].index("right")
    column = metadata["idleColumn"]
    return int(metadata["measuredVisibleHeightPxByFrame"][row][column])


def set_actor_height(root: Path, scene: dict[str, Any], actor_id: str, height: int) -> None:
    if height <= 0:
        raise ValueError("Visible height must be positive")
    kind, actor = find_actor(scene, actor_id)
    if kind == "player":
        visible = visible_frame_height(root)
        scale = depth_scale_at(scene, scene["player"]["start"]["y"])
        scene["player"]["renderScaleMultiplier"] = round(height / (visible * scale), 4)
        refs = scene.get("measurementReferences", {})
        ref = refs.get("characterScale")
        doorway = refs.get("entryDoorway", {}).get("bounds", {})
        if ref is not None and doorway.get("height"):
            ref["targetVisibleHeightPx"] = int(height)
            ref["targetRatioToDoorway"] = round(height / doorway["height"], 4)
        return
    assert actor is not None
    actor["heightPx"] = int(height)
    old_anchor = actor.get("anchor", {})
    width, image_height = png_size(root / "assets" / actor["sprite"])
    new_width = round(height * width / image_height) if image_height else 1
    for obj in scene.get("objects", []):
        if obj.get("type") == "character" and obj.get("anchor") == old_anchor:
            old_bounds = obj.get("bounds", {"x": old_anchor["x"] - new_width / 2, "y": old_anchor["y"] - height, "width": new_width, "height": height})
            new_bounds = {"x": round(old_anchor["x"] - new_width / 2), "y": round(old_anchor["y"] - height), "width": new_width, "height": int(height)}
            if isinstance(obj.get("boundsPolygon"), list):
                obj["boundsPolygon"] = fit_polygon_to_bounds(obj["boundsPolygon"], old_bounds, new_bounds)
            obj["bounds"] = new_bounds


def png_size(path: Path) -> tuple[int, int]:
    try:
        with path.open("rb") as f:
            header = f.read(24)
    except OSError as exc:
        raise ValueError(f"Cannot read sprite {path}: {exc}") from exc
    if len(header) < 24 or header[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"Expected PNG sprite: {path}")
    return struct.unpack(">II", header[16:24])


def set_polygon(scene: dict[str, Any], target_id: str, field: str, points: list[dict[str, float]]) -> None:
    allowed = {"solidPolygon", "occlusionPolygon", "boundsPolygon", "visualPolygon", "walkablePolygon"}
    if field not in allowed:
        raise ValueError(f"Unsupported polygon field {field!r}; choose one of {sorted(allowed)}")
    if field == "walkablePolygon":
        if target_id not in ("ground", scene["sceneId"]):
            raise ValueError("walkablePolygon target must be 'ground' or the scene id")
        target = scene["ground"]
    else:
        target = find_target(scene, target_id)
    target[field] = points
    if field == "boundsPolygon":
        target["bounds"] = polygon_bounds(points)
    elif field == "visualPolygon":
        target["visualBounds"] = polygon_bounds(points)


def set_rectangle(target: dict[str, Any], field: str, rect: dict[str, int]) -> None:
    shape_field = "boundsPolygon" if field == "bounds" else "visualPolygon" if field == "visualBounds" else None
    old_rect = target.get(field)
    if shape_field and isinstance(target.get(shape_field), list) and isinstance(old_rect, dict):
        target[shape_field] = fit_polygon_to_bounds(target[shape_field], old_rect, rect)
    target[field] = rect


def validate_scene(root: Path, scene: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    bg = scene.get("background", {})
    width, height = bg.get("width"), bg.get("height")
    if not isinstance(width, int) or not isinstance(height, int):
        return ["background.width/height must be integers"]
    if not (root / "assets" / bg.get("file", "")).is_file():
        issues.append(f"background file missing: {bg.get('file')}")
    def point_check(point: Any, where: str) -> None:
        if not isinstance(point, dict) or not isinstance(point.get("x"), (int, float)) or not isinstance(point.get("y"), (int, float)):
            issues.append(f"{where}: point needs numeric x/y")
            return
        if not math.isfinite(point["x"]) or not math.isfinite(point["y"]):
            issues.append(f"{where}: coordinates must be finite")
        elif not (0 <= point["x"] <= width and 0 <= point["y"] <= height):
            issues.append(f"{where}: ({point['x']}, {point['y']}) is outside {width}x{height}")
    def walk(value: Any, where: str) -> None:
        if isinstance(value, dict):
            for key, child in value.items():
                loc = f"{where}.{key}"
                if key in {"solidPolygon", "occlusionPolygon", "boundsPolygon", "visualPolygon", "walkablePolygon"}:
                    if not isinstance(child, list) or len(child) < 3:
                        issues.append(f"{loc}: polygon needs at least 3 points")
                    else:
                        for i, point in enumerate(child):
                            point_check(point, f"{loc}[{i}]")
                elif key in {"bounds", "visualBounds"} and isinstance(child, dict):
                    x, y, w, h = (child.get(k) for k in ("x", "y", "width", "height"))
                    if not all(isinstance(v, (int, float)) and math.isfinite(v) for v in (x, y, w, h)) or w <= 0 or h <= 0:
                        issues.append(f"{loc}: expected positive x/y/width/height")
                    elif x < 0 or y < 0 or x + w > width or y + h > height:
                        issues.append(f"{loc}: rectangle is outside {width}x{height}")
                else:
                    walk(child, loc)
        elif isinstance(value, list):
            for i, child in enumerate(value):
                walk(child, f"{where}[{i}]")
    walk(scene, scene["sceneId"])
    for npc in scene.get("npcs", []):
        if not (root / "assets" / npc.get("sprite", "")).is_file():
            issues.append(f"NPC sprite missing: {npc.get('sprite')}")
    multiplier = scene.get("player", {}).get("renderScaleMultiplier", 1)
    if not isinstance(multiplier, (int, float)) or not math.isfinite(multiplier) or multiplier <= 0:
        issues.append("player.renderScaleMultiplier must be a positive finite number")
    return issues


def persist(path: Path, data: dict[str, Any], dry_run: bool) -> None:
    errors = validate_scene(path.parent.parent, data)
    if errors:
        raise ValueError("Refusing invalid scene:\n- " + "\n- ".join(errors))
    if dry_run:
        print(json.dumps(data, ensure_ascii=False, indent=2))
        print(f"\nDRY RUN: no file written ({path})", file=sys.stderr)
    else:
        write_json_atomic(path, data)
        print(f"Updated {path}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT, help="repository root (defaults to this script's parent repository)")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="list available scene JSON files")
    inspect = sub.add_parser("inspect", help="show actor/object summary")
    inspect.add_argument("scene_id")
    validate = sub.add_parser("validate", help="validate one scene or all scenes")
    validate.add_argument("scene_ids", nargs="*")
    move = sub.add_parser("move", help="set player/NPC anchor (background pixels)")
    move.add_argument("scene_id"); move.add_argument("actor_id"); move.add_argument("x", type=int); move.add_argument("y", type=int)
    move.add_argument("--dry-run", action="store_true")
    size = sub.add_parser("height", help="set visible player or NPC height in pixels")
    size.add_argument("scene_id"); size.add_argument("actor_id"); size.add_argument("height", type=int)
    size.add_argument("--dry-run", action="store_true")
    rect = sub.add_parser("rect", help="set rectangle bounds: x y width height")
    rect.add_argument("scene_id"); rect.add_argument("target_id"); rect.add_argument("field", choices=("bounds", "visualBounds"))
    rect.add_argument("x", type=int); rect.add_argument("y", type=int); rect.add_argument("width", type=int); rect.add_argument("height", type=int)
    rect.add_argument("--dry-run", action="store_true")
    polygon = sub.add_parser("polygon", help="set an arbitrary polygon using a JSON array of {x,y} points")
    polygon.add_argument("scene_id"); polygon.add_argument("target_id"); polygon.add_argument("field")
    polygon.add_argument("points", help="JSON array inline or @path-to-json-file")
    polygon.add_argument("--dry-run", action="store_true")
    apply = sub.add_parser("apply", help="apply a complete scene JSON exported by the editor")
    apply.add_argument("scene_id"); apply.add_argument("json_file", type=Path); apply.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    try:
        if args.command == "list":
            for path in sorted((root / "assets").glob("*.json")):
                data = read_json(path)
                if "sceneId" in data:
                    print(f"{data['sceneId']}\t{data.get('title', data['sceneId'])}")
            return 0
        if args.command == "validate":
            ids = args.scene_ids or [p.stem for p in (root / "assets").glob("*.json") if "sceneId" in read_json(p)]
            failed = False
            for scene_id in ids:
                _, data = load_scene(root, scene_id)
                issues = validate_scene(root, data)
                if issues:
                    failed = True
                    print(f"FAIL {scene_id}:\n  " + "\n  ".join(issues))
                else:
                    print(f"OK   {scene_id}")
            return 1 if failed else 0
        if args.command == "inspect":
            _, data = load_scene(root, args.scene_id)
            print(json.dumps({"sceneId": data["sceneId"], "background": data["background"], "player": data["player"], "npcs": data.get("npcs", []), "objects": data.get("objects", []), "props": data.get("props", []), "measurementReferences": data.get("measurementReferences", {})}, ensure_ascii=False, indent=2))
            return 0
        path, data = load_scene(root, args.scene_id)
        if args.command == "move":
            set_actor_position(data, args.actor_id, args.x, args.y)
        elif args.command == "height":
            set_actor_height(root, data, args.actor_id, args.height)
        elif args.command == "rect":
            if args.width <= 0 or args.height <= 0:
                raise ValueError("Rectangle width and height must be positive")
            target = find_target(data, args.target_id)
            set_rectangle(target, args.field, {"x": args.x, "y": args.y, "width": args.width, "height": args.height})
        elif args.command == "polygon":
            set_polygon(data, args.target_id, args.field, parse_points(args.points))
        elif args.command == "apply":
            imported = read_json(args.json_file)
            if imported.get("sceneId") != data.get("sceneId"):
                raise ValueError(f"JSON sceneId must be {data.get('sceneId')!r}, got {imported.get('sceneId')!r}")
            data = imported
        else:
            parser.error("unknown command")
        persist(path, data, args.dry_run)
        return 0
    except (ValueError, OSError, KeyError, IndexError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
