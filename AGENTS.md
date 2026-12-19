# Instructions for AI coding agents

When a task concerns scene layout, character scale, hotspots, collision, foreground occlusion, or the layout editor:

1. Read [`SCENE_LAYOUT_AGENT_PROMPT.md`](SCENE_LAYOUT_AGENT_PROMPT.md) and inspect the target scene JSON plus its background before changing coordinates.
2. Use `python3 tools/scene_layout.py` for deterministic scene inspection, validation, and JSON edits. Use the HTML editor at `tools/scene-layout-editor.html` as the human-facing visual fallback; do not require the user to hand-edit JSON when the CLI can safely perform the change.
3. Keep image composition and game logic aligned: distinguish a visual polygon, interaction bounds, solid collision polygon, and occlusion polygon. Preserve unrequested scene fields.
4. After edits, run `python3 tools/scene_layout.py validate <scene-id>` (or `validate` for all scenes), `node --check game.js` when runtime code changed, and `git diff --check`. Inspect the diff and the served preview when available.
5. Do not commit or push without explicit user approval. Before risky edits, ask the user to create a local Git checkpoint if one is not already available.

The CLI edits local JSON deterministically; it does not call an AI API, alter model weights, or learn across sessions. Project decisions persist in these repository instructions and scene data.
