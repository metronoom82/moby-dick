# Sloepjacht — first-person pre-art mapping draft

**Status:** Draft for review; no production-art approval. This document reuses existing approved/frozen references and graybox records. The source map and collision bodies are unchanged. A companion runtime demo now uses five visible primitive crew rigs and clearly labeled **AANGENOMEN** temporary anchors listed below; no anchor is presented as measured or production-approved. Generated cutout art remains a separate candidate and is not runtime-applied.

**Selected scope:** only the close / first-person whaleboat hunt and its rowing-animation composition. No Act I adventure scene, route, exits, or gameplay systems are in scope.

## Source inventory — audit steps 1–5

| Source | Used for | Handling in this pass |
|---|---|---|
| `previews/whaleboat-concept-close.png` | Frozen 1376 × 768 px close composition | Read-only; no pixels edited or resampled |
| `WHALEBOAT_CLOSE_LAYOUT_MAP.json` | Existing image-space landmarks and estimated visual envelopes | Read-only; existing measurements/estimates retained with their statuses |
| `WHALEBOAT_LAYOUT_MASKS.md` | Graybox axes, provisional dimensions, collision/occlusion/interaction separation | Read-only; no physical values promoted to measured production values |
| `godot/whaleboat-graybox.tscn`, `godot/whaleboat-graybox.gd` | Existing camera, crew placeholders, thwarts, and look-dev oar-pivot records | Inspected only; no scene or script changed |
| `previews/whaleboat-close-layout-sheet.png` and `previews/whaleboat-close-layout-overlay.svg` | Existing visual aid for the frozen close-layout map | Read-only; not used to infer crew or active-oar coordinates |

This pass is an inventory and source audit, not a new measurement campaign. Keep each source's coordinate space and status separate; do not infer a pixel-to-world conversion.

## Coordinate and camera contract

| Item | Value / record | Status |
|---|---|---|
| Reference canvas | `previews/whaleboat-concept-close.png`, 1376 × 768 px | Source raster; approved/frozen pre-art composition |
| Image origin | Top-left; +X right; +Y down | Existing map convention |
| Horizon | y ≈ 295 px, tolerance ±4 px | MEASURED from source raster in `WHALEBOAT_CLOSE_LAYOUT_MAP.json` |
| Frame / aim center | (688, 384) px | MEASURED frame center; camera aim is specified at image center |
| Player view | First-person camera just behind Starbuck at the stern steering position; Starbuck is visible from behind, with four others ahead and the bow/whale beyond | User-approved relative staging; preserve it |
| Camera spec | Eye height 1.4 m above thwarts; horizontal FOV 95°; yaw ±75°; pitch ±30° | Explicit prompt values, not inferred from the artwork |
| Pixel-to-world scale | No approved final conversion | OPEN. Do not convert image pixels to 3D meters from this map |

The 1376 × 768 whaleboat reference is a different coordinate contract from the 1365 × 768 adventure backgrounds. Do not resample or merge them.

## Separate maps — do not conflate

### Visible image-plane envelopes

The existing `WHALEBOAT_CLOSE_LAYOUT_MAP.json` records visual estimates for the port/starboard gunwale bands, bow stem, whale, spout, whale aim region, harpoon origin/target, and tow-line corridor. These are **screen-space composition guides**, not physical colliders or final hitboxes. The source map gives the whale bounds as x=548–866, y=296–379 px; spout bounds x=620–672, y=228–321 px; and whale aim bounds x=540–874, y=286–390 px. They remain visual estimates even though the close composition itself is frozen.

### Physical collision — 3D world

The graybox records 18 provisional layer-1 solids: four hull-floor segments, eight gunwale/side-wall segments, two stems, and four thwarts. Their sizes derive from an **assumed** 8.5 m × 1.5 m boat profile and other blockout assumptions. The solids have `collision_mask = 0`; the player is a camera, not a physics body, so these do not currently block player movement. They are used by explicit ray/shape queries. Treat these values as graybox only, not measured production dimensions.

### Occlusion — 3D depth buffer

Opaque hull, gunwale, stem, and thwart meshes write to the depth buffer. There is no separate 2D pixel occlusion mask for the hunt scene. The source map's clear target corridor is a review guide, not an occlusion polygon. Keep it clear of foreground boat geometry; do not turn it into collision.

### Interaction — separate target mask

The whale aim target is a separate layer-2 `Area3D`, documented as a provisional 4.8 × 1.28 × 1.8 m box centered on the assumed whale root (0, 0.35, −24). It is not boat collision. Its dimensions and world position remain **ASSUMED** graybox values.

## Rowing-cycle composition requirements

- Lock the approved first-person camera contract and close composition for every frame: stern viewpoint, looking forward over the crew toward the bow. Do not reverse the view to show faces or place an extra person between the camera and scene.
- **User decision:** Ishmael is the unseen first-person player; place the camera just behind Starbuck at the stern. Show Starbuck from behind at the steering position and the other four crewmembers ahead of him. Do not draw Ishmael or add a separate foreground avatar/back-of-head.
- **Book count:** Chapter LVII, “The Line,” says the boat crew comprises six men. With Ishmael represented by the camera, the frame must show the other **five** people: Starbuck plus four ahead. Keep exactly five visible people in every frame.
- **Book roles:** Chapter LIX, “The Dart,” describes the headsman as temporary steersman when the boat pushes off and the harpooneer at the foremost oar. After a successful dart, when the whale runs, the two change places and the headsman takes the bow. These are phase-dependent roles; do not freeze the post-dart arrangement into the pre-dart rowing cycle.
- **Player agency (user-approved):** controls represent Ishmael's intent; the assigned crew perform the physical rowing, steering and harpoon actions. This is a gameplay abstraction, not a claim that Ishmael is canonically the headsman or physically performs every crew task. Do not add actions or change the approved control scheme.
- The player's body is not a visible character layer; the camera represents the player. Do not draw Ishmael or a separate foreground avatar/back-of-head.
- The five visible crew comprise Starbuck (headsman), Queequeg (harpooneer), and three unnamed boatmen. In the pre-dart rowing phase, stage the book's headsman/harpooneer roles; after the successful dart, use the book-described place swap. No identity or seat is assigned to the three unnamed men.
- **Runtime gap, inspected but not changed:** the current harpoon aim ray and visible flight-art both originate at `player_camera` in `godot/whaleboat-graybox.gd`. To make the crew perform the action, retain camera aim/input but move only the visible throw-art origin to Queequeg's mapped bow/harpoon stance. That actor anchor is still OPEN, so do not move it by guess.
- Preserve the visible boat/whale relationship and screen landmarks above. A 2D frame's visual envelopes do not authorize moving any 3D collider or aim mask.
- Keep all five visible crew and oar geometry within the same mapped composition. Compare one frame at a time to the approved source before extending a cycle.

| Animation-map item | Status |
|---|---|
| Six-person crew total; Ishmael is the unseen first-person player; five others visible | User decision + Chapter LVII source; fixed for this cycle. Camera is just behind Starbuck; Starbuck is visible from behind at the stern and four crew are ahead. |
| Named members linked to Starbuck's boat | Starbuck is a headsman/boat commander; Queequeg is the harpooneer selected by Starbuck (Chapter XXV, “Knights and Squires”). |
| Remaining three members of Starbuck's six-person crew | OPEN as individual identities: the novel does not name/assign these three in Ishmael's boat. Tashtego is paired with Stubb and Daggoo with Flask; do not silently move them into Starbuck's boat. |
| Pre-dart role layout | User-approved camera staging + Chapter LIX, “The Dart”: Starbuck is visible from behind steering at the stern; Queequeg pulls the foremost oar; three other crew are ahead with no named-seat assignment. |
| Post-dart role swap | Chapter LIX, “The Dart”: after a successful dart and the whale's run, headsman and harpooneer change places and the headsman takes the bow. This is a later action state, not part of the initial rowing cycle. |
| Crew seat/foot/body anchors for each of the five visible figures | OPEN; current graybox capsules are placeholders, not approved art anchors |
| Oarlock, handle, and blade screen-space anchors | OPEN; no measured animation anchors are recorded |
| Oar sweep envelopes and acceptable crossings over boat/crew silhouettes | OPEN; must be mapped before another frame is generated |
| Timing / final frame count for a production cycle | OPEN; current eight generated images are not approved animation |

### Existing-anchor audit (draft; no scene changes)

| Mapping target | Finding from existing source | Status / limit |
|---|---|---|
| Camera / boat orientation | The approved close raster looks forward over the converging hull toward the centered bow tip and whale; the user's camera-behind-Starbuck staging remains the controlling relative placement. The graybox uses local bow −Z and an unrotated camera facing local −Z. Its camera rig is `(0, 2.0, 3.15)` m: Y=2.0 is **AFGELEID** from assumed thwart height 0.6 m plus the prompt's 1.4 m eye offset; Z=3.15 m and the boat dimensions are **AANGENOMEN**. | Raster direction is **AFGELEID** from visible hull/bow/whale landmarks; relative staging is user-approved. The graybox camera coordinates are not measured image-space placement for Starbuck. No pixel-to-world conversion is established. |
| Crew visible bounds and seat/foot/body anchors | The frozen close reference contains no visible crew. It therefore cannot provide screen-space bounds or foot, seat, torso, or head anchors for any of the five figures. At the time of this source audit, the graybox had only four generic placeholders; a later temporary demo increment replaced them with five **AANGENOMEN** actors listed below. | **OPEN** for measured image-plane bounds and production anchors. The current temporary demo anchors are assumptions only; do not treat them as measured or approved. |
| Rowing hardware / oarlocks | The close raster shows a loose, foreground oar-like form across the thwarts, but does not expose a complete active rowing setup or unambiguous oarlock assignments. The graybox look-dev code has four pivots at x=`±0.52` m, y=`0.78` m, z=`0.55` and `-0.95` m; they are generated placeholders, not source-measured physical oarlocks. | Screen-space oarlock and handle anchors **OPEN**. Graybox pivot coordinates **AANGENOMEN**; do not elevate them to an anchor contract. |
| Oar blade and stroke envelope | Graybox look-dev shafts/blades are parented to those pivots; the current code places shaft and blade meshes locally and oscillates pivots by up to `0.13` rad while row input is nonzero. The frozen reference does not show the cycle, and no approved projection/occlusion review establishes the blade path or crossings against crew, hull, or water. | Blade screen bounds, stroke start/end, swept envelope, timing, and acceptable occlusion/crossings **OPEN**. Existing mesh offsets and oscillation are **AANGENOMEN** implementation values, not validated animation mapping. |
| Phase-specific crew arrangement | The novel-supported pre-dart roles and post-successful-dart headsman/harpooneer swap are already recorded above. Neither phase has measured image-space positions in the frozen empty-boat reference. | Role facts remain source-supported; per-phase crew coordinates and transition poses **OPEN**. Keep the initial rowing arrangement separate from the later swap. |

**Mapping conclusion (source audit):** the reference can anchor the camera's forward composition and existing boat/whale landmarks, but it cannot supply the requested crew or active oar-cycle coordinates. The original four-placeholder arrangement recorded at audit time was not sufficient; the later runtime demo now has five visible actors and temporary oar stations. Their explicit AANGENOMEN positions are tabulated in the runtime-build section below. They remain separate from measured source-map data; no pixel-to-world scale, production timing, or final frame count is inferred.

### Steps 6–8 — provisional staging and anchor register (draft only)

**Step 6 — working method:** no crew/oar source image was supplied. For this pass, use the existing graybox only as an **AANGENOMEN** inventory/reference for what the code currently contains—not as measured or approved character/oar placement. Keep the frozen reference unchanged. This draft method does not authorize scene edits, image generation, or runtime application.

**Step 7 — five-person staging register:** preserve the approved relative staging and the source-backed roles. Actor keys below are bookkeeping labels, not new character names. No pixel bounds, world positions, or seat coordinates are inferred.

| Actor key | Role / relative placement | Screen-space visible bounds | Seat / foot / body anchors | Status |
|---|---|---|---|---|
| S — Starbuck | Headsman; at the stern steering position, directly ahead of the camera, seen from behind | OPEN; absent from frozen reference | OPEN; current graybox has no corresponding identified Starbuck anchor | Relative placement: user-approved. Exact anchors: OPEN |
| Q — Queequeg | Harpooneer; assigned to the foremost-oar role in the pre-dart phase | OPEN; absent from frozen reference | OPEN; no specific side, pivot, or seat can be assigned from the available evidence | Role: book-supported. Exact anchors: OPEN |
| U1 — unnamed boatman | One of the four crew ahead of Starbuck; no individual seat assignment | OPEN | OPEN | Identity/seat: OPEN |
| U2 — unnamed boatman | One of the four crew ahead of Starbuck; no individual seat assignment | OPEN | OPEN | Identity/seat: OPEN |
| U3 — unnamed boatman | One of the four crew ahead of Starbuck; no individual seat assignment | OPEN | OPEN | Identity/seat: OPEN |

The existing four graybox capsules at x=`±0.36` m, z=`0.55` and `-0.95` m (y=`0.55` m) are an **AANGENOMEN** two-pair blockout. They are not mapped to S/Q/U1–U3 and do not supply the fifth visible figure or any screen-space bounds. No capsule is relabeled or moved.

**Step 8 — oar-anchor register:** the close reference contains only the incomplete loose foreground oar-like form; the scene code contains four look-dev pivots. Treat the latter as provisional implementation records, not physical oarlocks or a measured cycle.

| Element | Existing record | Mapping result |
|---|---|---|
| Graybox pivot stations | Two z stations (`0.55`, `-0.95` m), each with x=`±0.52` m, y=`0.78` m pivots | **AANGENOMEN** code literals; no approved screen projection or physical oarlock confirmation |
| Shaft / blade meshes | Local shaft and blade mesh offsets exist under each pivot | **AANGENOMEN** look-dev geometry; grip point, blade tip, and visible bounds remain OPEN |
| Stroke | Pivot oscillation is capped at `0.13` rad while row input is active | **AANGENOMEN** implementation motion; not a reviewed stroke envelope or timing approval |
| Character-to-oar assignment | Book assigns Queequeg the foremost-oar role pre-dart; the code has no named character-to-pivot link | Role is source-backed; side-specific pivot and actor anchors OPEN |
| Sweep / crossings / occlusion | No measured start/end blade positions or reviewed projected envelope | OPEN; do not infer collision, water interaction, or acceptable silhouette crossings |

**Result for steps 6–8:** a role/actor register and the existing graybox oar literals are documented, but actual screen/world anchor placement remains **OPEN** because the chosen sources do not show the crew or an active rowing cycle. No new coordinate is proposed or promoted. To resolve those OPEN anchors, a crew/oar reference or a separately authorized source for measuring a new graybox staging is still required.

### Step 9 — phase, overlap, and timing map

Chapter LIX (“The Dart”) first describes the fishery's “invariable usage,” then separately gives Ishmael's opinion that this practice is foolish. Keep the described sequence distinct from his proposed alternative.

| Phase | Book-described crew action | First-person composition / occlusion constraint | Mapping status |
|---|---|---|---|
| Push-off and chase, before the dart | The headsman acts as temporary steersman. The harpooneer pulls the foremost oar, rows strenuously, and has his back to the fish while the boat closes. The remaining crew are not individually assigned seats by this passage. | Maintain the user-approved stern camera behind Starbuck and the four other visible figures ahead; keep the forward whale/aim corridor legible. Do not invent individual seat order for the unnamed men. | Role/action source: Chapter LIX. Screen positions, row poses, stroke bounds, and exposure are **OPEN**. |
| Dart cue and throw | On the cue, the harpooneer drops and secures the oar, turns half-way, takes the harpoon from its crotch, and throws. | This is a phase change, not a continuing row stroke. Keep the camera aim/input separate from the crew's physical action. Exact hand path and any silhouette crossings are unknown. | Action-order source: Chapter LIX. Visual anchors, throw arc, and occlusion are **OPEN**. |
| Successful dart; whale starts to run | At this conditional event, the headsman and harpooneer run fore and aft and change places; the headsman takes the bow. This is not the initial rowing layout. | A fore/aft crossing is explicitly part of the described event and risks colliding with others. Preserve the five-visible-person rule, but do not decide crossing paths or hide/reorder bodies without a mapped view. | Event/role-swap source: Chapter LIX. Exact trajectories, timing, body overlap, and screen-space occlusion are **OPEN**. |
| Unsuccessful dart / no run-triggered swap | The successful-dart condition for the described place change is absent. The passage does not supply a duration or alternate timed rowing loop. | Do not trigger the post-dart swap merely because a throw animation ended; follow the success/run condition. | Source condition: Chapter LIX. Gameplay transition timing and failure pose are **OPEN**. |

**Timing and cycle bounds:** Chapter LIX describes effort and event order, but provides no seconds-per-stroke, cycle period, frame count, interpolation, or pose hold durations. Leave all such values **OPEN**. The existing `0.13` rad graybox pivot motion is not a literary or approved animation timing source.

**Occlusion boundary:** use existing opaque boat/depth-buffer geometry as the occlusion system; do not turn the 2D clear-target corridor into a collision shape. Preserve a readable forward whale corridor. The source describes people crossing fore/aft during the successful-run transition, but the approved empty-boat raster cannot supply projected person/oar overlap envelopes; those remain **OPEN** pending an actual source image or separately measured staging. No rower is to be removed to simplify a crossing.

**Textual distinction:** after describing the customary role swap, Ishmael argues that the headsman should remain in the bows from the start and throw the iron himself. That is his explicit alternative opinion, not the preceding “invariable usage” sequence. This mapping follows the described customary phases already selected for the draft; it does not adopt Ishmael's counterproposal as a new gameplay or staging change.

The existing eight-frame generated sequence is **excluded from this mapping as a valid reference**: it reverses the approved first-person view and its visible person count changes across frames. Do not use it as the basis for additional frames.

## MeasureFirst workbench fit and gate

The Drive copy of MeasureFirst is a generic 2D canvas workbench. Its validator requires a 2D player radius, spawn/probe, and pixel-space walkability checks. Those fields do not describe this first-person 3D boat scene: there is no 2D walking player, and the real collision and occlusion live in Godot world space/depth. I therefore did **not** invent 2D player-clearance values or import the 3D solids as 2D polygons. The existing close-layout map and Godot mask contract are the appropriate source records for this audit; a faithful MeasureFirst bridge would need an explicit 3D-aware adapter or a separately approved image-plane-only map.

- **Measure:** existing source measurements and estimates inventoried above; no crew coordinates can be measured from the empty close reference.
- **Validate:** repository map-contract checks validate the approved source data only; they do not validate temporary demo staging.
- **Approve:** no production-art approval is implied. Temporary demo anchors are **AANGENOMEN**, not approved source measurements.
- **Generate:** the Starbuck cutout is a candidate only; no production-art integration is authorized by this mapping.

## Runtime build increment — temporary visible crew demo

`godot/whaleboat-hunt-flow.gd` retains the book-backed role/station transition, while `godot/whaleboat-graybox.gd` now uses a clearly marked **AANGENOMEN** temporary staging for a visual demo. The coordinates below are boat-local `(x, y, z)` metres, derived only as a blockout choice and not from the 1376 × 768 reference or a pixel-to-world conversion.

| Actor | Role | Temporary boat-local anchor | Status |
|---|---|---|---|
| Starbuck | Headsman; steers pre-dart | `(0.00, 0.55, 2.30)` | **AANGENOMEN** |
| Queequeg | Harpooneer; foremost oar, visible throw | `(0.30, 0.55, -1.85)` | **AANGENOMEN** |
| Unnamed 1 | Rower | `(-0.32, 0.55, 0.68)` | **AANGENOMEN** |
| Unnamed 2 | Rower | `(0.32, 0.55, -0.10)` | **AANGENOMEN** |
| Unnamed 3 | Rower | `(-0.30, 0.55, -0.88)` | **AANGENOMEN** |
| Starbuck steering-oar pivot | Steering prop | `(0.00, 0.96, 2.48)` | **AANGENOMEN** |
| Four rowing-oar pivots | One per visible rower | `x = sign(actor.x) × 0.50`, `y = 0.78`, `z = actor.z` | **AANGENOMEN** |

W/S visibly animates four oars and rowers; A/D visibly moves Starbuck's steering oar. Harpoon aim remains the player's approved camera ray, while the thrown visual starts at Queequeg's temporary hand anchor. A confirmed hit triggers a temporary fore/aft Starbuck–Queequeg place-change animation; miss does not. H opens an on-demand control sheet and Esc shows a pause/resume prompt; both are hidden during normal play. Retry resets actors, prop and prompts.

These are primitive demo rigs, not approved 2D production art. Anchors, projected silhouette overlap, oar sweeps, collision/occlusion, and run animation still require visual review. The demo staging does not alter the separate measured map, collision bodies, or approved source composition.

## Validation limits

The earlier audit could not run Godot at that time; Godot 4.8 is now present. Current headless checks passed for graybox layout, five visible demo actors, oar/steering/throw triggers, crew place-change/reset, pause/help prompts, AI timing, outcomes, stress cases, art-preview contracts, route handoff, and JavaScript route/layout contracts. The route smoke clears its prior-hunt progress flag for repeatability against persisted `user://` state. These are automated checks, not a visual runtime or hands-on full-loop playtest. This sandbox has no X11/Wayland display; a headless movie-capture attempt also failed in Godot's dummy renderer. Therefore no genuine keyboard/mouse playtest or packaged build is claimed. Static validation does not establish final collision dimensions, complete line-of-sight, exact pixel alignment, five-person staging, or animation continuity.
