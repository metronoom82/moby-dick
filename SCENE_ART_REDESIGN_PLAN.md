# Scene-background redesign — integrated plan v3

**Status:** the rebuilt backgrounds are active in `assets/`. Exact-coordinate pre-art contracts and blank overlays are versioned in `previews/art-redesign/preproduction/`; large original/candidate comparison sheets remain local QA artifacts and are not needed at runtime. The first-morning screen remains an unlinked draft; full in-browser gameplay QA remains open. Character sprites and game systems are unchanged; the deck adds a new scene ID and the approved story-route continuation from Nantucket.

## Evidence and confidence

- **Measured:** every active background and scene sidecar is exactly 1365 × 768 pixels, verified from PNG headers and JSON.
- **Existing authored constraint:** coordinates/radii in the scene JSON before redesign. These were not assumed to be measurements of painted pixels.
- **Visual estimate / assumption:** candidate object silhouettes, floor contact, and revised coordinates were traced from generated art and its overlay. They are explicit working estimates, not surveyed physical dimensions; browser gameplay and human visual review remain necessary.
- **Derived:** any canvas-relative fractions used while writing prompts or overlays are computed from the coordinates above.

Earlier background passes had landmark drift, so their active JSON coordinates are documented as draft estimates rather than surveyed facts. The current eight-scene rebuild supersedes those art-first revisions: exact pre-art geometry snapshots and blank overlays are staged under `previews/art-redesign/preproduction/`, and no candidate becomes active until it passes 1:1 comparison. The common-room's earlier reference-guided repaint remains the active old version pending the rebuild.

## Production gate (user direction)

For every subsequent scene/art revision, complete `SCENE_PREPRODUCTION_TEMPLATE.md` before generating even a candidate image: predefine the walkable envelope, solid floor collision, hotspot anchor/radius, safe standing point and path, spawns/exits, actor scale, and occlusion. Smoke-test the plan on a blank 1365 × 768 coordinate overlay using the player's collision radius. Treat generated art as a candidate to match that contract; if a landmark or walk lane misses, regenerate or consciously revise the plan and document the change before editing dependent geometry. Do not accept an art-first collision retrofit.

## Shared art and game constraints

- Fixed 1365 × 768 screens, mature painted adventure-pixel-art, muted colors, coherent lighting, clear object clusters; no scrolling, 3D, childish treatment, or new NPCs.
- Ishmael, Peter Coffin, Queequeg, and Father Mapple remain separate approved sprite assets; do not bake characters into backgrounds.
- The approved story backbone remains street → common room → bedroom → breakfast → Chapel → Nantucket → first Pequod deck. Later user-directed connector scenes now make breakfast-to-Chapel (rain street) and Chapel-to-Nantucket (Monday packet passage) playable between those established stops. No new item, quest, mechanic, or NPC identity was added.
- Visible silhouette, hotspot, floor collision, foreground occlusion, and depth remain distinct data. The plan/overlays do not replace playtesting.

## 1. New Bedford — harbour street

- **Beat/route:** opening screen; Ishmael approaches the Spouter Inn and remains outside until the door interaction.
- **Focal/path:** warm door in the centre-right; cobbled approach from foreground; water/ships recede left. Keep the approach free of foreground props.
- **Active layout:** player start `(650,690)`; Inn door anchor `(930,448)`, radius `82`; `from-inn` spawn `(930,478)`; barrel visual/solid area about `(140,490,145,145)`; crates about `(925,476,375,204)`. The walkable polygon now follows the generated street path toward the shifted door.
- **Intentional revision:** generated art omitted the previously authored mooring-post prop and placed the Inn entrance farther right. The invisible mooring-post collider was removed; door anchor, bounds, spawn and walkable polygon were revised together. Barrel/crate masks were traced approximately to the new painting.
- **Open:** verify door interaction and barrel/crate clearance in the actual game.

## 2. Spouter Inn — common room

- **Beat/route:** enter, speak with Peter Coffin, and use the stairs; the street door remains the return path.
- **Focal/path:** iron stove, clear central floor, rear-right stairs, far-right bar.
- **Active layout:** reference-guided repaint preserves the existing JSON anchors: entry frame `(98,198,239,390)`, stove `(549,215,174,316)`, stairs `(823,194,149,305)`, bar `(1034,389,264,346)`, Peter foot anchor `(1265,590)`, height `337`, facing west. Bar/right-table occlusion remains in place.
- **Geometry change:** none; the new painting was chosen specifically because the overlay retained the measured staging adequately.
- **Open:** inspect Peter’s sprite against the bar mask in the actual game.

## 3. Spouter Inn — shared bedroom

- **Beat/route:** Ishmael waits; Queequeg arrives; exit leads to breakfast.
- **Focal/path:** one shared bed, sea chest, right-hand candle table and wall harpoon, with clear foreground floor and left exit.
- **Active layout:** player start `(320,700)`; bed interaction `(685,644)`; Queequeg `(905,677)`, height `530`; harpoon interaction `(1245,650)`; downstairs exit `(145,675)`, radius `82`. The bedroom start was moved off the chest’s collision footprint; the return spawn is `(270,680)`.
- **Intentional revision:** bed/chest visual and occlusion silhouettes were redrawn to candidate contours; solid bed collision is now a lower floor footprint rather than the full painted bed height. Chest and side-table masks, harpoon bounds, and story hotspot bounds were re-fitted.
- **Open:** confirm Queequeg’s sprite does not visually merge with the bed or side table.

## 4. Spouter Inn — breakfast room

- **Beat/route:** Ishmael and Queequeg share breakfast, then leave for the Chapel.
- **Focal/path:** table in the center, hearth at the right, left exit and a broad foreground route.
- **Active layout:** table hotspot `(704,580)`, radius `108`, visual bounds `(490,340,560,210)`; Queequeg remains `(913,653)`, height `535`; exit anchor `(150,560)`, radius `90`. Walkable floor and table/chair/hearth masks were revised against the candidate.
- **Open:** ensure Ishmael can approach the table and left-hand exit without being trapped by the furniture collision.

## 5. Whaleman’s Chapel

- **Beat/route:** Father Mapple’s sermon is required before the exit to Nantucket is available.
- **Focal/path:** central ship-prow pulpit, sprite above its front, pews framing a clear aisle.
- **Active layout:** Father Mapple foot anchor `(680,390)`, height `250`; pulpit bounds approximately `(530,150,290,258)`; exit `(682,731)`, sermon-gated. The aisle and pew footprints retain their existing positions.
- **Intentional revision:** the generated pulpit center was about 60 px left of the previous authored anchor; the preacher anchor, bounds, pulpit visible polygon, solid floor footprint, occlusion mask, and measurement reference were revised together.
- **Open:** visually confirm the pulpit covers Father Mapple’s lower sprite without hiding his face; test approach from the aisle.

## 6. Nantucket — harbour and Pequod gangplank

- **Beat/route:** after the Chapel, Ishmael and Queequeg reach the whaler; the gangplank hotspot narrates boarding. This is not yet the Pequod deck scene.
- **Focal/path:** ship hull and diagonal gangplank; clear stone-quay approach; rope coil and bollard remain foreground obstacles.
- **Active layout:** player `(350,700)`; Queequeg `(500,697)`, height `310`; gangplank hotspot `(580,590)`, radius `112`; gangplank bounds about `(520,310,450,302)`. Rope-coil mask remains close to its prior position; bollard masks moved to approximately `(995,445,145,175)`.
- **Intentional revision:** the candidate’s dock contact was roughly 120–140 px left of the previous authored hotspot, so hotspot, bounds, collision/occlusion and gangplank reference were moved together. Bollard masks were also re-fitted to the new silhouette.
- **Open:** test a real approach to the hotspot and check foreground actor overlap around rope and bollard.

## 7. Pequod — first deck screen *(first playable draft)*

- **Story / route:** the Nantucket gangplank transitions to this fixed screen; the separate first-morning-at-sea screen now exists as an unlinked draft.
- **Scope:** one brief arrival beat, not a ship tutorial, crew introduction, quest, inventory feature, or new NPC. Ishmael remains playable; Queequeg is the only visible companion. No Ahab/crew sprites are introduced.
- **Focal hierarchy:** open deck aisle leading toward bow and rigging; mainmast as central ship structure; one optional starboard-rail interaction to look out to sea.
- **Measured:** active background is normalized to 1365 × 768; player start `(400,700)`; Queequeg anchor `(560,690)`, height `310`; hotspot `(1100,520)`, radius `185`.
- **Current rebuild contract:** mast centerline x=683; compact base footprint remains at the native-plan coordinates in `previews/art-redesign/preproduction/pequod-deck.json`. Port/starboard rails use narrow floor strips; the walk path is open on both sides. This intentionally supersedes the earlier x≈740 art estimate to make the ship layout symmetric and shared with the dawn scene.
- **Required art set:** deck planks, bulwarks/rails, mainmast and rigging as ship structure only. No whaleboat, crew, loose cargo, additional interactables, signage, or decorative clutter.
- **Geometric separation:** mast/rail visible contours, floor-only collision footprints, occlusion silhouettes for actors behind foreground ship structure, and a rail interaction point with a stand zone. The mast uses a base-only blocker; port/starboard rail collision is a narrow deck-edge strip, not the full painted wall face.
- **Exit/state:** no onward exit yet; the rail dialogue is optional and does not gate the scene. Do not invent an unbuilt transition target.
- **Open:** confirm through browser gameplay that both sides of the mast are passable and the starboard-rail interaction can be reached without crossing rail collision.

## 8. Pequod — first morning at sea *(art-/scene-draft; route link open)*

- **Story / route:** next chronological screen after the arrival deck, a quiet first morning aboard. Retain Ishmael as player and Queequeg as the only visible companion; no captain/crew appearance or tutorial/task system. The route transition from the arrival deck remains unspecified because that screen was explicitly drafted without an onward exit; do not silently repurpose its optional rail interaction.
- **Camera / format:** fixed 1365 × 768 canvas, same fore-to-aft deck viewpoint and ship architecture as the arrival screen. A different time-of-day is the visual change: cool early-morning light with a narrow warm sunrise at the horizon.
- **Measured:** canvas 1365 × 768; arrival-screen player scale rules and collision radii (far 10, near 25); player start `(400,700)` and Queequeg anchor `(560,690)` are shared continuity references.
- **Current rebuild contract:** use the exact x=683 mast line and the same ground/rail geometry as `pequod-deck`; it is an authored plan coordinate, not a claim about an unapproved candidate.
- **Derived / plan revision before rebuild candidate:** the first-morning walkable polygon, mast, and rail collision/visual geometry now match `pequod-deck` exactly because both screens show the same physical deck. Player/companion placement and deck silhouette are also held consistent; only lighting/time-of-day changes.
- **Checked against the active candidate:** player start `(400,700)`; Queequeg `(560,690)`; mast foot around the planned centerline and y=475–555; open planked path from foreground to bow splits around the mast; narrow rail collision strips stay at the deck edges. No hatch, ladder, wheel, cargo, tools, crew, or extra foreground object.
- **Interaction:** retain only one optional observation at the starboard rail, using the existing interaction pattern and approximate anchor `(1100,520)`, radius `185`. It comments on first light and the quiet sea; it does not introduce a watch objective, quest, inventory, or scene transition.
- **Geometry separation:** trace the walkable deck from the actual new art; separate mast floor collision from tall mast occlusion; rails are visually prominent but collision only covers the obstructing edge; establish the interaction point on a reachable deck stand-zone. Queequeg is rendered as an independent sprite and is not painted into the background.
- **Open:** browser-playtest the active candidate and confirm sprite rendering/rail clearance. Keep this as an unlinked draft until the next-scene transition is approved or specified.

## Verification record and limits

- `python3 tools/scene_layout.py validate` passes for all eleven scene sidecars, including the unlinked masthead-watch draft. The original eight rebuild backgrounds plus two transit-scene backgrounds remain 1365 × 768; authored transition targets/spawns resolve, and the morning and masthead drafts intentionally have no incoming transition.
- A custom 10-pixel-grid smoke test found every start/spawn standable and every authored hotspot reachable, including both Pequod rail interactions. A separate runtime harness executed the real `game.js` scene/interaction methods with a mocked DOM/canvas and file-backed assets: it moved through the authored route from New Bedford to the arrival deck, exercised prerequisites and selected every expected hotspot, then checked the first-morning rail hotspot independently. This is not a visual browser test.
- A separate geometry check found 80 polygons with non-zero area and no non-adjacent self-intersections. It does not establish image-to-polygon accuracy.
- `node --check game.js`, the editor-script syntax check, and `git diff --check` pass. The static preview serves the new background and JSON successfully.
- Full geometry overlays and 100-pixel references were used during local QA; only the blank pre-art contracts are included in the commit. Full in-browser visual playtesting remains open.
