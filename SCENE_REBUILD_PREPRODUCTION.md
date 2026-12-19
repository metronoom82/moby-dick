# Eight-scene rebuild — pre-art contracts

**Status:** plans were locked before the selected rebuild candidates were generated. The eight rebuilt backgrounds are active in `assets/`; 1:1 comparisons were performed against the exact geometry snapshots and blank-canvas plans. The compact blank pre-art plans are included in `previews/art-redesign/preproduction/`; larger comparison sheets remain local QA artifacts. Every active image is 1365 × 768. Visual landmark precision still needs in-game/browser QA before claiming zero error.

## Pixel contract

- Each generated scene background must keep the composition corresponding to its pre-art overlay: green is walkable floor, red is solid floor collision, yellow circles are hotspot reach, blue outlines are visible-only bounds; cyan/magenta circles are actor foot anchors.
- The overlay is the layout contract, not an image-generation result. Generated art must be reviewed at 1:1 against it. A mismatch is a failed candidate, not permission to quietly move polygons.
- Background plates contain no characters. NPCs remain separate sprite assets.
- Existing scene story, interactions, props, route, and systems remain unchanged unless a named plan correction is recorded.

## Scene briefs

| Scene | Focal composition to generate against the plan | Existing gameplay geometry to preserve |
|---|---|---|
| `new-bedford-street` | Night harbour street; inn entrance center-right; clear cobbled path, quay water/ships left; barrel and inn-side crate cluster stay on planned footprints. No interior visible. | Door hotspot `(930,448) r82`; barrel is scenery/collision only; existing two spawns and street walk polygon. |
| `spouter-inn-common-room` | Warm, dim common room; entrance left, stove/hearth mid-left, stairs rear-right, bar to far right. Clear center floor; Peter remains an independent sprite. | Peter `(1265,590) r142`, stairs `(896,477) r78`, hearth `(649,506) r72`, street door `(215,525) r80`; preserve prop solids and bar/actor occlusion. |
| `spouter-inn-bedroom` | Spare shared bedroom; one bed, sea chest, side table, wall harpoon, broad clear floor and lower-left exit. No characters baked into art. | Wait `(685,644) r100`, Queequeg interaction `(905,677) r105`, harpoon `(1245,650) r64`, stairs `(145,675) r82`; bed/chest/table floor footprints retained. |
| `spouter-inn-breakfast-room` | Morning dining room; table center, hearth right, clear left exit and foreground route. | Table `(704,580) r108`, Queequeg `(913,653) r102`, exit `(150,560) r90`; preserve table/chair/hearth collision. |
| `whalemans-chapel` | Somber whaling chapel; prow-shaped pulpit centered above the aisle, pews framing but not sealing the center aisle; Father Mapple separate sprite. | Mapple `(680,390) r140`; exit `(682,731) r78`, gated by existing sermon state; pulpit/pew floor footprints remain separate from visible masks. |
| `nantucket-harbor` | Stone quay beside the Pequod; hull and diagonal gangplank meet quay at the existing hotspot, rope coil/bollard stay on planned footprints. | Gangplank `(580,590) r112`, transitions to `pequod-deck/from-harbor`; rope and bollard collisions retained. |
| `pequod-deck` | First arrival at sea; broad deck aisle, central mast, open water and rails. Keep the sides of the mast passable. No crew, cargo, tutorial props, or extra interactables. | Optional starboard rail `(1100,520) r185`; player `(400,700)`, Queequeg `(560,690)`; mast base and narrow rail strips collide, not full-height artwork. No exit. |
| `pequod-first-morning` | Quiet cool dawn on the same deck plan; warm horizon accent. Keep ship geometry pixel-identical to arrival. No crew, Ahab, hatch, cargo, tutorial props, or extra interactables. | Before candidate generation, walk polygon and mast/rail geometry were synchronized exactly to `pequod-deck`. Optional starboard observation `(1100,520) r185`; player `(400,700)`, Queequeg `(560,690)`. Remains unlinked until transition is specified. |

## Candidate review log

- After the original eight-scene rebuild, two user-requested transit scenes were added with geometry fixed before art: `new-bedford-chapel-walk` and `nantucket-packet-passage`. Both backgrounds were normalized by a center crop to 1365×768 without stretch; the Chapel front steps are excluded from the walk polygon, and the packet foredeck approach is unobstructed. Their JSON/spawn/exit geometry passes the all-scene reachability test. Browser playtest remains open.

- The active New Bedford, common-room, bedroom, breakfast-room, and Nantucket candidates were normalized to the native canvas without stretch and compared against their collision, walkable and hotspot plans; full comparison sheets are local QA outputs, not committed game assets.
- Chapel `v2` was rejected because it introduced a floor hatch/arched floor prop at the exit; `v2b` removed it and preserved the open aisle. The reviewed `v2b` is active.
- Pequod deck `v2` was rejected for an unplanned windlass/capstan-like structure. `v2b` missed the then-locked mast line and had an unplanned rail fitting. Both deck plans were deliberately recentered to x=683 before a fresh candidate; `v3` was then minimally edited to remove a box and blue rail fixture. Reviewed `v4` and matching cool-dawn `v4` are active.
- First-morning candidate `v2` was rejected because it did not produce cool dawn light. `v3` matched the arrival composition and dawn lighting; `v4` removed the same unplanned box and rail fixture. The reviewed `v4` is active.

- Nantucket harbor secondary vessels were planned in `assets/nantucket-harbor.json` before placement: Devil-Dam `(270,327,126×87)` and Tit-bit `(404,330,126×83)`. Separate transparent cutouts were composited only in those water bounds; the existing seawall bollard was restored above the Devil-Dam layer. The active-image diff is confined to the 260×87 ship region; all walkability/collision/hotspot geometry is unchanged. In-game browser QA remains open.

## Generation and acceptance gate

1. Generate a candidate from its scene brief **and matching blank-canvas plan overlay**.
2. Normalize only to 1365 × 768 without changing aspect or cropping away planned geometry.
3. Compare landmarks, walk lane widths, prop footprints, and hotspot stand zones at native resolution; record pixel offsets in a review overlay.
4. Reject/regenerate art that contradicts the plan. If a deliberate plan change is needed, record it here, update the exact JSON/overlay, rerun reachability, then regenerate against the updated plan.
5. Promote a candidate into `assets/` only after collision/hotspot review, scene validation, topology/reachability checks, and browser playtest where available.
