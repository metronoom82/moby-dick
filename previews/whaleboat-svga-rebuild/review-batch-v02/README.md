# Whaleboat art review batch v02

This is a curated package for the accepted 2D crew-pose and oar/hand art bases. The user visually reviewed this v02 packet and said it looks good, accepting it as an **art-only review basis**. It is not final production art, a production asset import, or connected to the Godot runtime.

## Review

Open `index.html` through a static server rooted at `previews/whaleboat-svga-rebuild/review-batch-v02/`. The package is self-contained and includes its scene boards, mask layers, and oar-registration map under `review/`. It provides:

- a crew selector and catch/drive/finish/recovery phase buttons;
- a full-scene oar/hand phase selector;
- colored mask overlay and individual grayscale mask views.

`manifest.json` is the source of truth for the canonical phase assets, locked heights/anchors, oar-side staging, and review paths.

## Style and content guard

- Follow the user's recent selected designs as the style authority: consistent muted SVGA-style pixel-painted maritime art.
- The current batch reuses already selected/generated candidate art; it introduces no new generative art, no ultra-realistic style shift, and no zombie characters.
- Keep Queequeg and each unnamed rower as a separate character asset. Keep oars separate from the character sprites.

## Geometry and scope guard

- Each canonical character PNG has a transparent canvas `2 × locked visible height` by `locked visible height`; the bottom-center anchor is centered on its lower edge. The art is magnified in the selector for readability, while native heights and game-view anchors are shown in the manifest.
- The four recovery PNGs repeat their corresponding catch frames as loop returns; they do not imply a unique recovery drawing or phase timing.
- Foreground masks are hard-edge screen-space estimates extracted from baked RGB / envelope polygons. White is opaque. They are visual occlusion only, never collision.
- Gameplay, collision, routes, canon, and runtime animation remain unchanged. Any runtime integration requires separate explicit approval.
