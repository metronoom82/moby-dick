#!/usr/bin/env python3
"""Normalize the selected Queequeg concept sheet into the requested runtime grid.

Requires ImageMagick's `convert` and `montage` commands. This is a technical
normalizer, not a pose-drawing or animation-inbetweening tool; see the QA note
written to assets/queequeg-spritesheet.json.
"""
from __future__ import annotations

import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/queequeg-sprite-sheet-candidate.png"
OUTPUT = ROOT / "assets/queequeg-sprite-sheet.png"
MANIFEST = ROOT / "assets/queequeg-spritesheet.json"

# Source coordinates measured from the selected 2048x2048 generated sheet.
SOURCE_X = [8, 288, 584, 876, 1161, 1459, 1749]
SOURCE_Y = [0, 512, 1024, 1536]
SOURCE_CELL = (288, 512)
OUTPUT_CELL = (64, 128)
CHARACTER_HEIGHT = 108
FOOT_MARGIN = 8  # output anchor y = 128 - 8 = 120

# Output rows: south/front, north/back, west/left, east/right.
# The chosen image contains only seven columns and some mixed-facing poses;
# repeated source frames are recorded transparently in the manifest.
SOURCE_FRAME_MAP = [
    [(2, 0), (2, 2), (2, 3), (2, 4), (2, 5), (2, 6), (0, 0), (0, 2), (2, 3)],
    [(0, 1), (0, 3), (0, 4), (0, 5), (0, 6), (0, 3), (0, 4), (0, 5), (0, 6)],
    [(3, 0), (3, 1), (3, 2), (3, 3), (3, 4), (3, 5), (3, 6), (3, 2), (3, 5)],
    [(1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 2), (1, 5)],
]
DIRECTIONS = ["south", "north", "west", "east"]


def run(args: list[str]) -> None:
    subprocess.run(args, check=True)


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(f"Missing selected source sheet: {SOURCE}")
    temp_root = Path(tempfile.mkdtemp(prefix="queequeg-sheet-"))
    alpha_source = temp_root / "source-transparent.png"

    # Remove only the connected near-white page/background from the image edge.
    run([
        "convert", str(SOURCE), "-alpha", "off", "-fuzz", "12%", "-fill", "none",
        "-draw", "matte 0,0 floodfill", str(alpha_source)
    ])

    frame_paths: list[str] = []
    for out_row, source_row in enumerate(SOURCE_FRAME_MAP):
        for out_col, (source_row_index, source_col) in enumerate(source_row):
            crop_x = SOURCE_X[source_col]
            crop_y = SOURCE_Y[source_row_index]
            cell_path = temp_root / f"frame-r{out_row}-c{out_col}.png"
            run([
                "convert", "-size", f"{OUTPUT_CELL[0]}x{OUTPUT_CELL[1]}", "xc:none",
                "(", str(alpha_source), "-crop",
                f"{SOURCE_CELL[0]}x{SOURCE_CELL[1]}+{crop_x}+{crop_y}",
                "+repage", "-trim", "+repage", "-filter", "point",
                "-resize", f"x{CHARACTER_HEIGHT}", ")",
                "-gravity", "south", "-geometry", f"+0+{FOOT_MARGIN}",
                "-compose", "over", "-composite", str(cell_path)
            ])
            frame_paths.append(str(cell_path))

    run([
        "montage", *frame_paths, "-background", "none", "-tile", "9x4",
        "-geometry", f"{OUTPUT_CELL[0]}x{OUTPUT_CELL[1]}+0+0",
        "-mode", "concatenate", str(OUTPUT)
    ])

    repeated = []
    for row_index, row in enumerate(SOURCE_FRAME_MAP):
        seen: dict[tuple[int, int], int] = {}
        for col_index, source_frame in enumerate(row):
            if source_frame in seen:
                repeated.append({
                    "outputRow": row_index,
                    "outputColumn": col_index,
                    "reusesOutputColumn": seen[source_frame],
                    "sourceFrame": {"row": source_frame[0], "column": source_frame[1]}
                })
            else:
                seen[source_frame] = col_index

    manifest = {
        "schemaVersion": 1,
        "assetId": "queequeg",
        "sourceFile": SOURCE.name,
        "file": OUTPUT.name,
        "sourceSize": {"width": 2048, "height": 2048},
        "sourceGridEstimate": {"columns": 7, "rows": 4, "cellWidth": 288, "cellHeight": 512},
        "sourceCropOffsets": {"x": SOURCE_X, "y": SOURCE_Y},
        "sourceFrameMap": [
            [{"row": r, "column": c} for r, c in row]
            for row in SOURCE_FRAME_MAP
        ],
        "outputGrid": {
            "columns": 9, "rows": 4,
            "cellWidth": OUTPUT_CELL[0], "cellHeight": OUTPUT_CELL[1],
            "width": OUTPUT_CELL[0] * 9, "height": OUTPUT_CELL[1] * 4
        },
        "directionsByRow": DIRECTIONS,
        "idleColumn": 0,
        "walkColumns": list(range(1, 9)),
        "frameAnchor": {"x": 32, "y": 120},
        "characterHeightPx": CHARACTER_HEIGHT,
        "animation": {"walkFrameDurationMs": 150, "loop": True},
        "backgroundRemoval": "connected near-white flood fill from the source image's top-left corner",
        "reusedFrames": repeated,
        "qa": {
            "status": "draft-needs-art-review",
            "notes": [
                "The selected generated source was 2048x2048 with a white background and a 7x4 loose layout, not the requested 576x512 9x4 transparent sheet.",
                "The source has some inconsistent facing directions in its front/back rows.",
                "The 9-column runtime grid is normalized and foot-aligned, but some walk frames reuse source poses; this is not a final hand-corrected 8-frame cycle."
            ]
        }
    }
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")
    print(f"Wrote {OUTPUT} and {MANIFEST}")


if __name__ == "__main__":
    main()
