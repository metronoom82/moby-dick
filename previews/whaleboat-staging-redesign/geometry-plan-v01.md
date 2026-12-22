# Sloepcrew: geometry first, art second

**Status:** planning only. No new boat or character generation is authorized by this plan. V04 remains a non-approved scale experiment, not a target layout.

## What I got wrong

I kept changing sprite pixel coordinates and overall height before defining the boat coordinate system, camera mapping, seat/hip anchors, actor footprints, occluder masks, or a steering-pose contract. I called those values “measured” even though they were only screen-space guesses from a perspective illustration. The 45% pass was especially misleading: I used gaps between benches as if they established human height. They do not. I also forced the existing Starbuck image into the aft area without first resolving that the picture's view is from the aft end too. That is why repeated scaling could make the characters larger while still leaving the placement wrong.

## Fresh raster measurement pass (v02)

I re-read the selected 1376 × 768 source plate from its full-resolution pixels rather than carrying forward the v01/v04 actor-layout measurements. The new data and traced surface polygons are in `geometry-measurements-v02.json`; the current preview overlays them on the untouched boat plate. Source SHA-256 is recorded there so a later redraw can be registered to this exact image.

| Station | Centerline y | Top-face x extent | Max span |
|---|---:|---:|---:|
| Bow-most thwart | 236 px | 534–842 px | 308 px |
| Row thwart 2 | 292 px | 467–909 px | 442 px |
| Row thwart 3 | 378 px | 352–1024 px | 672 px |
| Row thwart 4 | 492 px | 224–1152 px | 928 px |
| Visible tiller/pivot | (688, 612) px | point only; no seat or reach inferred | — |

The centerline is traced through the bow stem, thwart centers, and tiller axis at x=688 px. The measurement JSON also records top-face polygons, sampled port/starboard outer gunwale and inner-hull traces, horizon, and tiller-shaft bounds. The visual trace is `geometry-measurement-overlay-v02.png` (gold = thwart top faces, teal = outer gunwale, blue = inner hull, red = tiller pivot). Painted edges remain manually traced at about ±3 px (±5 px on sampled hull profiles); uncertainties are explicit rather than claiming soft/antialiased edges are exact. These files describe raster anchors, not physical units, camera calibration, collision volumes, or historical dimensions. Review the overlay against the source before treating the traced edges as locked.

The remeasured cross-thwart widths toward the camera are **928, 672, 442, 308 px**. If all four are equal world-space widths, relative projected scale is **1.000, 0.724, 0.476, 0.332** from aft/nearest to bow/farthest. Diagnostic only: the plate is not a calibrated projection, so this does not establish character size.

## Coordinate contract to use

- **Across the boat:** `u ∈ [-1, 1]`; `-1 = port`, `0 = centerline`, `+1 = starboard`.
- **Screen x at a measured station:** `x_px = centerline_x + u × half_thwart_span_px(station)`.
- **Along the boat:** use discrete station IDs from bow to stern. Do not turn the image's y-pixel distances into meters or assume evenly spaced world seats.
- **Deck normal / character height:** remain uncalibrated until the selected POV projection and one physical or approved normalized size reference are solved.
- The logical assignment is unchanged: Queequeg at the forward boatsteerer station; three rowers at the next three thwarts; Starbuck at the aft steering station; Ishmael is the player camera, not an extra visible body. Under the selected POV, only the four forward crew are full-body sprites. **No transverse x positions or sprite sizes are approved.**

## Occlusion and collision must be separate

### Render order / masks

The existing boat PNG is one baked RGB image. It has no separate floor, thwart lip, hull rail, or steering-oar masks, so sprites simply drawn on top cannot look reliably seated. The art/layout needs explicit layers: backdrop → floor/inner hull → crew ordered by camera depth → thwart/footrest foreground masks → gunwales/foreground hull → oar and hands. The occlusion masks must be reviewed with placeholder silhouettes before character art is generated.

### Collision / occupancy

Seat ownership and physical intersections belong in boat-local coordinates, not in the screenshot. Each station needs a hip/seat anchor plus a local occupied volume for torso, knees/feet, and its oar sweep; Starbuck needs a separate steering-oar reach envelope. Check all of these against the hull and each other. A screen-space overlap may be legitimate if depth order explains it; a screen-space gap does not prove physical clearance.

## Camera decision — confirmed

The user chose **true Ishmael POV**, inside the boat looking forward. The camera is behind the aft steering station, but its world-space eye position and projection are still uncalibrated. That decision means Starbuck is behind the camera: **do not place a full-body Starbuck sprite into the forward view**. At most, show a steering hand/oar cue at a frame edge after its reach and occlusion are mapped. Four full-body crew can be visible forward of the camera (Queequeg plus the three rowers). Ishmael remains the invisible player/camera.

Starbuck's existing cutout is therefore **not approved for this POV composition**. Its aft steering pose must be designed separately as a cue or saved for an external-camera illustration.

## Gates before generating boat or crew art

1. Verify the pixel landmarks and station bounds against the source image (and save the measurement overlay).
2. Solve the selected true-POV camera projection; keep its world position provisional until calibrated.
3. Solve a screen↔boat-local map and establish one human-to-beam scale reference; label any unprovided physical dimension as an assumption.
4. Place colored placeholder volumes only; calculate visible seat occupancy, foot room, oar sweep, hull clearance, depth order, and any steering-cue reach.
5. Add tests for coordinate round-trips, station ownership, local collision, and screen occlusion/mask order.
6. Review the geometry plan; only then generate a new boat plate and character poses to those coordinates.

The machine-readable version is `geometry-plan-v01.json`. The current v04 pixel overlay remains available only as a historical scale experiment; it must not be used as production placement data.
