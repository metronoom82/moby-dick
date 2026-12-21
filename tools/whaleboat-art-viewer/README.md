# Whaleboat art preview (browser renderer)

This small browser viewer displays a GLB exported from the actual Godot 4.8 look-dev scene. It is provided so the current art can be inspected without installing Godot on the user's machine.

## What is represented

- Procedural Godot mesh geometry, current texture materials, and visible scene hierarchy are exported by `../../tools/export-whaleboat-art-preview.gd`.
- Three.js supplies browser lighting, orbit/zoom, and a few preview-only motion controls (rowing, fin drift, Spout cue, and harpoon throw).
- The Spout billboard uses the same alpha PNG from the Godot art bundle.

This is **not a Godot runtime capture**: it does not execute Godot physics, scene scripts, the real camera pipeline, or Godot lighting. It is a browser-side presentation of exported geometry/materials to make shape and composition review possible while the sandbox has no display server. The built static version is included at `static/` and is linked from `scenes.html`, so the art is reachable from the normal scene-review page on the same site origin.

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
