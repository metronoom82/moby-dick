# Whaleboat art preview (browser renderer)

This small browser viewer displays a GLB exported from the actual Godot 4.8 look-dev scene. It is provided so the current art can be inspected without installing Godot on the user's machine.

## What is represented

- Procedural Godot mesh geometry, current texture materials, and visible scene hierarchy are exported by `../../tools/export-whaleboat-art-preview.gd`.
- Three.js supplies browser lighting, orbit/zoom, and a few preview-only motion controls (rowing, fin drift, Spout cue, and harpoon throw).
- The Spout billboard uses the same alpha PNG from the Godot art bundle.

This is **not a Godot runtime capture**: it does not execute Godot physics, scene scripts, the real camera pipeline, or Godot lighting. It is a browser-side presentation of exported geometry/materials to make shape and composition review possible while the sandbox has no display server. The built static version is included at `static/` and is linked from `scenes.html`, so the art is reachable from the normal scene-review page on the same site origin.

## Native 2D sprite look-dev preview (port 4193)

`svga-2d-preview.html` mirrors the current Godot 2D presentation with the same scene plate, existing phase art, isolated whale candidate and five individual crew sprite textures. It animates sprite bob/rowing, shifts the 2D scene with W/S and A/D, previews the station exchange, and has mouse aim plus hit/miss feedback. It is a browser proxy, not a Godot Web export; it does not execute `WhaleboatHuntFlow` or Godot physics. Use native Godot for gameplay/physics sign-off.

`staging-geometry-plan.html` is now the root page for the sloep review. It shows the empty source plate and provisional thwart/centerline measurements only—no character sprites or placements. Its coordinate, camera, collision, and occlusion gates are specified in `previews/whaleboat-staging-redesign/geometry-plan-v01.{json,md}`. No new art is to be generated until those gates and the camera decision are resolved. `staging-redesign-preview.html` is retained as a legacy v04 scale experiment only; its sprite heights and x-positions are explicitly not geometry-derived, approved, or production references. The empty boat and character source files remain separate; the old candidate inventory and processing caveats are in `previews/whaleboat-staging-redesign/{manifest.json,layout.json}`.

```bash
./node_modules/.bin/vite --config svga2d-preview.vite.config.js --host 0.0.0.0 --port 4193
```

The same Vite preview can also be served on port 4187 when needed; use the fresh 4193 link for the current review.

## Workspace playtest harness

`playtest.html` remains an interactive Three.js browser proxy using the latest GLB from the Godot 4.8 3D art-lookdev scene. It provides drag-look without requiring pointer lock, on-screen/touch controls as well as W/S rowing and line control, A/D turning, brace-and-throw, timed signals, Tow outcomes, help, pause, and retry/checkpoint buttons. The browser harness now drives the exported bone-hierarchy attachments for subtle idle breathing/head scans, the rowing arm/leg cycle, and the staged Queequeg throw; the post-hit/Tow swap keeps the steering oar visible and reassigns the fore-row seat. These are preview-side animations, not imported Godot AnimationPlayer clips. It is not the native 2D test scene (`godot/whaleboat-svga-2d-prototype.tscn`); its crew and action anchors belong to the 3D graybox test.

**Important limitation:** this remains a browser-side proxy, not Godot. Its timing/outcome handling is a mirrored test harness and does not execute the authoritative Godot scripts, physics, actual audio, or canonical adventure handoff. The playtest starts with an automatic 3D rowing loop behind its compact start card, then switches to interactive controls; the static SVGA illustrations are deliberately kept out of this 3D playtest. **Bekijk 2D artstijl** opens only the frozen close-composition reference (`previews/whaleboat-concept-close.png`). Use the proxy for an in-workspace interaction pass and report issues; do not treat it as the required native Godot sign-off or as a packaged build.

From this folder, run `./node_modules/.bin/vite --config playtest.vite.config.js --host 0.0.0.0 --port 4186`; the root redirects to `/playtest.html`. The root Vite config and `index.html` remain unchanged for the original art viewer.

## Regenerate and run

From the repository root, use the sandbox's Godot 4.8 executable:

```bash
XDG_DATA_HOME=/tmp/godot-whaleboat-export \
  .cache/godot-4.8/drive-distribution/Godot_v4.8-stable_linux.x86_64 \
  --headless --path . --script res://tools/export-whaleboat-art-preview.gd
```

Then start the viewer:

```bash
cd tools/whaleboat-art-viewer
npm ci
npm run dev -- --port 4182
```

The generated `.glb` files and copied sprite are ignored by Git and can be rebuilt from the Godot scene and source assets.
