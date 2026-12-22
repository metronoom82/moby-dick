# Hand/oar sweep contract — v07 (visual proposal only)

- Four separate **front-facing** rowing pose candidates now exist and are keyed: Queequeg, unnamed 01, unnamed 02, unnamed 03. The 1376×768 1:1 placement is `layout-candidate-v07-review.png`.
- `whaleboat-svga-rebuild-oar-map-v01.json` records each selected PNG's local hand-pair bounding box and derives its screen box using the fixed actor height and bottom-center anchor. Hand boxes were manually estimated from candidate rasters and carry uncertainty; they are not validated rig/hand-contact points.
- The reviewed proposal alternates oar sides (Q starboard; U1 port; U2 starboard; U3 port). The user approved this side assignment for visual staging. Pivot points just outside the derived inboard spans and broad blade-sweep regions are accepted only as rough art-planning estimates, not measured physical dimensions.
- The broad sweep regions stay below y=420 px; the approved whale aim envelope ends at y=390 px, so the proposal leaves 30 px of screen-space separation. This is a visual overlay check only, not a collision-clearance proof.
- `oar-sweep-v01-review.png` is a labeled overlay: colored bands are estimated blade-sweep regions, thin lines show estimated hand-to-pivot-to-blade centerlines, and circles identify hand/pivot centers. It contains no production oar art.
- Gameplay routes, timing, interactions, and all collision shapes remain unchanged. No gameplay/collision values are derived from this drawing.

**Review outcome:** user approved the alternating side assignment, and accepted the pivots and sweep regions as provisional visual-planning estimates. This permits progressing to isolated oar-art/pose-cycle candidates only; it does not turn estimates into measured data or approve final assets. Production/runtime integration remains blocked by final character art/pose review, exact foreground masks, and art-vs-interaction separation.
