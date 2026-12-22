# Whaleboat SVGA-style 2D art rebuild — preproduction plan

**Revision:** v01
**Status:** `GEOMETRY_LOCKED_BY_USER; FIT_BASIS_ACCEPTED; FACING_CONFIRMED; FOUR_POSE_CANDIDATES_SELECTED; OAR_STAGING_VISUALLY_REVIEWED`
**Scope:** new 2D boat and separate crew art for the real-time SVGA-style hunt; no 3D production assets. The user chose to preserve the frozen close-game framing and outer pixel envelope while redesigning the interior to accommodate four forward crew stations.

## User decisions now binding

- The target game is **real-time 2D in the existing SVGA-style art direction**. The previous 3D-art interpretation was incorrect. The old 3D graybox and its meter-like dimensions are not the visual production target.
- Use **true Ishmael POV** for the forward view. Ishmael is the camera, not a rendered body. Starbuck is behind the camera at the aft steering station and must not be composited as a full-body figure ahead of the camera. The user confirms the four rowing crew face aft toward Ishmael/camera (backs toward the bow) in the opening rowing pose. The selected front-facing cutouts remain non-production candidates pending final pose/edge review.
- Build five separate crew assets: Starbuck, Queequeg, and three unnamed crew. In the opening forward POV, only Queequeg and the three rowers are full-body figures in front of the camera. A Starbuck cue/body in the view is not permitted without a separately mapped later transition.
- Preserve the existing real-time hunt behavior, route, and canon. This task changes visual assets and their presentation contract only.
- Use the existing Queequeg/Ishmael sprite sheets for character-style/costume inspiration, not as approved pose, scale, seat, or composition measurements.
- The user approved this composition direction: keep the close-game frame and outer hull envelope; redesign the internal boat layout for four forward stations.

## Source hierarchy and coordinate contract

1. `previews/whaleboat-concept-close.png` — the approved, frozen **game-view composition**; 1376 × 768 px, top-left origin, x right/y down. Do not resample or move its composition landmarks without explicit approval.
2. `WHALEBOAT_CLOSE_LAYOUT_MAP.json` and `previews/whaleboat-close-layout-sheet.png` — approved screen-space layout annotations: 16 px minor / 64 px major grid; frame center `(688,384)`; horizon about `y=295 ±4 px`; bow tip about `(688,392)`; whale/ship/spout and boat visual envelopes. These are image-space guides, not physical dimensions or finalized 2D hitboxes.
3. `previews/whaleboat-svga-art-study.png` — **style only**: muted sea/sky, weathered timber, restrained pixel texture, literary maritime mood. Do not copy its composition or use its character sizes as measured scale.
4. `assets/queequeg-sprite-sheet.png` and `assets/ishmael-sprite-sheet.png` — character appearance/style reference only. Queequeg's current sheet is 576 × 512 px; the existing 2D code uses 64 × 128 px frame regions. Neither sheet establishes a boat-to-human scale.
5. `previews/whaleboat-staging-redesign/geometry-measurements-v02.json` — a separate, hand-traced four-thwart raster survey from `v01-empty-boat.png`. It is useful as an isolated screen-space station reference only; **do not merge its camera/layout into the frozen close game composition** or treat its edge traces as physical measures.

The earlier 3D graybox proposal and world-unit literals are historical/prototype data only. The former `graybox_envelope` choice is superseded by the user's explicit correction that the game/art target is 2D, not 3D. Use pixel-space registration; make no meter or historical-size claim.

## Intended asset package

- One crew-free boat/environment plate at the frozen 1376 × 768 game-view composition, with the approved horizon, bow/whale corridor, and Pequod landmark held to the screen-space contract. Keep the boat artwork separate from the four foreground crew and from gameplay hit areas.
- Five separate character assets (not baked into the boat plate or into one contact sheet). Maintain the established SVGA-style pixel/painterly treatment and role-specific poses. Candidate art remains separate from production/runtime paths until approved.
- Separate, reviewable 2D foreground/occlusion masks for boat parts that must cover crew/oars, plus independently maintained aim/collision bounds. Preserve existing real-time gameplay code unless an explicitly requested presentation-only change is required.

## Geometry proposal and status

The pixel contract and geometry overlay are:

- `whaleboat-svga-rebuild-geometry-v01.json` — machine-readable landmarks, proposed four stations, actor envelopes, and statuses.
- `whaleboat-svga-rebuild-layout-v01.png` — native-resolution review image; the editable overlay is `whaleboat-svga-rebuild-layout-v01.svg`.

The approved map's inner gunwale-envelope edges support derived screen-space spans at the proposed station rows. The station depths (`y=450, 470, 500, 540 px`), transverse lanes, and 260 px near-actor height reference are explicitly **ASSUMED**; the widths are **DERIVED** from screen-space hull-envelope lines. The actor boxes are visual envelopes, not final seated-pose silhouettes. The proposed values are accepted as the next design basis only after the pre-art overlay review; the plan itself does not make them measurements or historical facts.

## Measured vs. open

**Measured or source-annotated in screen pixels:** the approved canvas size and grid; horizon estimate; frame center; bow tip; boat side/bow visual envelopes; whale/spout/ship visual bounds; and aim corridor. The source hash and geometric derivations are recorded in the JSON.

**Still open for asset completion:** exact seat top-face details in the redesigned interior, validated oarlock/hand anchors, production oar-sweep envelopes, and pixel-accurate foreground masks where bodies/oars cross the gunwale/thwarts. The user reviewed and accepted the alternating side assignment (Queequeg starboard; unnamed 01 port; unnamed 02 starboard; unnamed 03 port), plus current pivot/sweep estimates as provisional visual-planning guides only; they are not physical measurements or gameplay/collision data. The frozen close plate is baked RGB and does not contain separated foreground masks. Keep this distinction in the later prompt and candidate notes; do not silently turn a proposed line into a measured production mask.

## Candidate-art permission and runtime gates

The user approved the native-resolution station/actor overlay. This passes the composition/scale **candidate-art** gate: write prompts from that approved pixel contract and create versioned, non-production boat/character candidates. Compare each result against the frozen 1376 × 768 layout at 1:1; do not call output pixel-perfect based solely on a generator, resized preview, or automated test.

The user explicitly chose to keep the approved pixel geometry and correct only the art. Preserve the four station rows at y=450/470/500/540 px, their approved spans, actor lanes/heights, true Ishmael POV, and close-frame composition. The user also confirmed that the four forward crew face aft toward Ishmael/camera in the opening rowing pose. The v02/v03 full-scene generator missed the exact pixel contract; further full boat generation is paused. The user-selected fit basis is recorded in `QA-v04.md`; `layout-candidate-v05-review.png` was accepted as the candidate seat/actor relationship, not finished art. Separate front-facing, keyed candidates now exist for Queequeg and unnamed rowers 01–03. `QA-v05.md` records selections. `layout-candidate-v07-review.png` composes them at locked anchors. The draft gunwale/thwart occlusion layer and map are in `QA-v06.md` and `whaleboat-svga-rebuild-layer-contract-v01.json`; visual masks remain approximate. The user reviewed the screen-space oar/hand sweep proposal and approved its alternating side assignment, accepting pivots and broad sweep regions as provisional visual-planning guides. The user accepted one isolated keyed oar candidate as a usable basis and accepted `oar-placement-v01-review.png` as a usable visual basis. `oar-stroke-phase-study-v01.png` was accepted as an illustrative isolated motion direction. A partial unnamed-rower-02 pose sequence is at `unnamed-rower-02-cycle-v03-review.png`: catch, drive, and finish differ; recovery currently reuses catch as loop return. The user accepted rower 02's partial cycle as a usable basis, with recovery returning to catch. The all-crew pose batch is consolidated in `all-crew-pose-cycles-v01-review.png` and documented in `QA-v13.md`; the user accepted the overall direction, and unnamed 01 has revised drive/finish candidates that now await display-scale review. These remain non-production. Oar art/pose-cycle candidates must not change collision/gameplay. Runtime remains blocked; keep visual occlusion, unchanged gameplay/collision shapes, and interaction separate. The close source is baked RGB; do not treat its estimated masks as pixel-exact. Do not alter hunt behavior, canon, or routes.
