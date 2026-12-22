# Candidate generation prompts — SVGA 2D rebuild v01

**Authority:** `whaleboat-svga-rebuild-plan-v01.md` plus user-approved overlay `whaleboat-svga-rebuild-layout-v01.png`.
**Status:** prompts for separate, versioned, non-production candidates. No candidate is authorized for production integration by this file.

## Shared constraints

- Real-time 2D game in established SVGA-style pixel-painted maritime art; no 3D, CGI, ray-traced/photoreal render, HUD, subtitles, logos, or baked gameplay UI.
- Preserve true Ishmael POV looking forward; the player is not a rendered body. Starbuck stays behind the camera in the opening view.
- The reference scene is exactly 1376 × 768. Preserve its frozen horizon, bow/whale/Pequod landmarks and outer hull envelope. Interior-only boat redesign is permitted by the user to fit four forward stations.
- Gold bench strips and rose actor bounds in the overlay are geometry guidance only. Do not include measurement lines, grid, labels, actor boxes, text, or UI in generated art.
- Separate boat plate, each character, oars, and any foreground masks. No crew baked into the boat plate; no multi-character sheet/contact sheet.
- All results are candidates. Compare to the source and approved layout at native 1:1; generator output is not pixel-exact by default.

## 1 — crew-free boat plate

**Reference roles:** `previews/whaleboat-concept-close.png` is the exact composition/base to edit; `previews/whaleboat-svga-art-study.png` supplies style/palette only; `previews/whaleboat-svga-rebuild-layout-v01.png` supplies station/actor geometry only. Do not copy labels/grid from the overlay.

**Prompt:**

> Repaint the **boat only** in the supplied empty whaleboat game-view image as a 2D SVGA-style pixel-painted illustration. Preserve the exact 1376×768 framing, horizon, sky, sea, whale, spout, distant Pequod, bow-tip location, aim corridor, and outer gunwale silhouette from the base reference. Do not crop, zoom, shift, or change those landmarks. Keep the established muted slate-blue/blue-green sea, weathered warm brown oak, restrained visible pixel clusters, and mature literary maritime mood from the style reference; not 3D or photorealistic. Redesign only the internal boat geometry so four distinct transverse crew stations fit inside the existing hull envelope. Align the station top faces to the approved overlay at y=450, 470, 500, and 540 px, with approximate spans 440, 626, 906, and 1278 px respectively; retain the centerline x=688. Keep the whale-aim window x=540–874, y=286–390 unobstructed. Show believable 19th-century timber joinery, interior planking, thwarts, and gunwale; no people, silhouettes, hands, oars, or weapons. No overlay grid, labels, measurements, text, interface, or extra scenery. Deliver a clean 2D raster scene plate; station coordinates are a reviewed pixel layout, not physical meters.

## 2 — Queequeg isolated character candidate

**Reference roles:** `assets/queequeg-sprite-sheet.png` supplies Queequeg's established appearance cues only; `previews/whaleboat-svga-art-study.png` supplies surface/palette style only. Neither supplies scene composition or in-boat scale.

**Prompt:**

> Create one isolated, full-body 2D SVGA-style pixel-painted character: Queequeg as the harpooneer/foremost boatsteerer, seated low on a whaleboat thwart in a ready-to-row pose, facing toward the bow and away from the camera (rear/three-quarter-back view). Keep his recognizable dark hair, tattooed brown skin, and simple pale work trousers inspired by the provided Queequeg sheet; do not invent ceremonial costume, symbols, new identity details, or a modern accessory. Hands are separately visible in a believable oar-grip pose, but do not draw an oar, harpoon, boat, seat, water, or other character. Full figure and both feet/legs remain inside frame. Muted, hand-painted pixel clusters and the same restrained texture/palette as the SVGA style reference; not smooth vector art, 3D, or photorealism. True transparent alpha background, no black/white fill, checkerboard, ground plane, text, border, sprite sheet, grid, collage, or duplicate pose. One person only. This is an independent candidate sprite; in the opening POV he is one of four figures ahead of the player camera.

## 3 — anonymous rower 01 isolated character candidate

**Reference roles:** `previews/whaleboat-svga-art-study.png` supplies pixel-painted surface treatment only; `assets/ishmael-sprite-sheet.png` supplies period-clothing texture/palette only, not Ishmael's identity or face.

**Prompt:**

> Create one isolated, full-body, unnamed 19th-century whaleboat oarsman as a 2D SVGA-style pixel-painted character. Seated on a thwart with bent knees, viewed from behind/three-quarter back, facing the bow (away from the Ishmael camera); arms and hands held in a clear, plausible rowing-grip pose, but no oar or other prop is included. Give him a distinct but ordinary working-crew silhouette in muted charcoal/navy wool, worn brown-gray trousers and period shoes, using the supplied sprite/style references only for fabric treatment and palette. Do not copy Ishmael's face or assign a name, canonical identity, tattoos, rank, or unique backstory. Keep the complete silhouette, hands and feet within frame. High-contrast readable silhouette with restrained painted-pixel clusters; mature maritime mood, not 3D, CGI, smooth vector, or photorealism. True transparent alpha background, no checkerboard, no ground plane, no text, no border, no sheet/grid/contact sheet/collage, and exactly one character. This is the first of three separately generated anonymous rowers; later rowers must be distinct visual candidates without becoming named characters.

## 4 — anonymous rower 02

> One single isolated full-body unnamed 19th-century whaleboat oarsman character concept, seated low on an invisible thwart with knees bent, seen from rear three-quarter view and facing away toward the bow. Distinct from the first rower: leaner build, short uncovered dark hair, muted rust-brown worn work shirt, charcoal trousers, plain period boots. Hands held apart in a plausible rowing-grip pose; no oar, seat, boat, props. Complete silhouette, head, hands and both feet in frame with ample transparent padding. Established SVGA-style hand-painted pixel-art, clear clusters, limited muted palette, readable silhouette; not 3D, CGI, photoreal, vector or smooth digital painting. Transparent alpha background only—no checkerboard, black/white background, gradient, shadow plane, labels, text, frame, sprite sheet, duplicate, collage, or other person. Exactly one unnamed crewman. The supplied references are for style only, not identity.

## 5 — anonymous rower 03

> One single isolated full-body unnamed 19th-century whaleboat oarsman character concept, seated on an invisible thwart in a rowing-ready pose, rear three-quarter view facing away toward the bow. Distinct from the other crew: broader shoulders, light brown hair under a simple dark knit cap, muted olive-gray work jacket, worn umber trousers, plain period boots. Hands visible in a believable oar-grip pose; no oar, seat, boat, rope, harpoon or props. Full silhouette and generous clear space. Established SVGA-style pixel-painted illustration with restrained clusters and muted maritime colors, matching the style reference; not 3D, CGI, photoreal, vector, or glossy. Transparent alpha only; absolutely no checkerboard, opaque background, ground plane, contact/sprite sheet, text, border, shadow box, additional people or duplicated body parts. Exactly one anonymous character, no proper name or story-specific identity.

## 6 — Starbuck aft steering asset

> Create one isolated full-body 2D SVGA-style pixel-painted character candidate of Starbuck, first mate of the Pequod, as a 19th-century New England whaleboat stern steersman. Use the supplied Starbuck portrait only for recognizable face, dark wavy hair, navy period coat, waistcoat and restrained period clothing. Pose him seated or braced at an implied aft steering station, with both hands posed as if controlling a long steering oar, but include no steering oar or boat. Full head-to-boot silhouette in frame with generous transparent padding. Mature restrained expression, believable working posture, not a heroic action pose. Muted maritime palette, clustered pixels matching the SVGA style study; not photoreal, 3D, CGI, vector or glossy. Transparent alpha only; no checkerboard, opaque backdrop, ground plane, text, label, frame, contact sheet, duplicate person or prop. Exactly one person. Starbuck is behind camera in the opening true-Ishmael-POV shot and must not be composited into that view.
