# Whaleboat 2D art candidates

These are individual image candidates used by the native 2D hunt look-dev. They are not production-approved or geometry/collision evidence; collision shapes and screen-space anchors remain separately tuned in `godot/whaleboat-svga-2d-prototype.gd`.

- `whale-sperm-side-candidate.png` — generated single sperm-whale sprite; the magenta chroma-key background is retained as the source candidate.
- `whale-sperm-side-alpha-candidate.png` — alpha-keyed runtime derivative of the source candidate.
- `crew/unnamed-rower-01-candidate-v02.png`, `crew/unnamed-rower-02-candidate-v03.png`, `crew/unnamed-rower-03-candidate-v03.png` — three separate anonymous rower concepts.
- `crew/processed/unnamed-rower-*-alpha-candidate.png` — alpha-keyed derivatives of those individual source images.
- `crew/processed/starbuck-stern-back-alpha-candidate.png` — cropped derivative of `previews/whaleboat-crew-starbuck-stern-back-alpha-candidate.png`.
- Queequeg uses the existing raster sheet `assets/queequeg-sprite-sheet.png`.

The 2D preview consumes the alpha derivatives; the source candidates are preserved for review. AI output is not a guarantee of period accuracy, production readiness, exact scale, or collision dimensions.

## Whaleboat close-view SVGA rebuild experiments

`previews/whaleboat-svga-rebuild/candidates/` contains the fixed-geometry pose/orientation reviews and separate oar/hand studies. The user accepted the all-crew pose cycles and phase-specific oar/hand registration as **art-only bases**; they are not production/runtime art. The cleaned phase package and manifest are in `previews/whaleboat-svga-rebuild/review-batch-v02/`; its phase selector follows the user's selected recent designs/current SVGA-style pixel-painted line consistently, contains only human crew, and introduces no zombie or ultra-realistic-style variation. The v02 foreground masks are split into gunwale, bow-stem, and thwart candidates; all remain estimated visual occlusion only. The user visually reviewed `review-batch-v02/` and said it looks good; the packet is accepted as an **art-only review basis**, not final production art. The v02 mask edges remain estimated visual occlusion. The interactive review page is not a Godot/runtime controller. Full-scene AI generation remains paused after missing the locked pixel geometry. No gameplay, collision, canon, route, or runtime integration is authorized by these art-basis approvals.
