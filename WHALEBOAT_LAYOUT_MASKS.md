# Legacy record — sloepgraybox layout and provisional masks

> **Latest scope decision:** the game target is real-time 2D in the established SVGA-style art direction, not 3D. This file is retained as historical technical documentation only. Its 3D world-unit dimensions and assumptions are not the production-art scale. The frozen close pixel layout remains a 2D screen-space reference only; follow `ART_PREPRODUCTION_SKILL.md` for new art.

**Historical phase:** 3D-graybox layout/mask contract and placeholder gameplay were completed. The close/first-person pre-art pixel grid and visual mask bounds were approved and frozen as a layout reference; no production art was approved by that record.
**Scene:** `godot/whaleboat-graybox.tscn` (`godot/whaleboat-graybox.gd`).
**Contracttest:** `tests/godot-whaleboat-graybox-smoke.gd`.
**Browser-preview:** port 4179; standalone WebGL visual proxy, not the Godot runtime. It now uses a depth buffer rather than painter-order face sorting; Godot remains the source of truth for scene physics and final rendering.

Na de feedback dat het testbootje te blokkerig oogde, is het hull-profiel getaperd: vijf langsstations, smalle uiteinden, bredere midscheeps, met convergerende zijpanelen/gunwales. De walvis-placeholder is ongewijzigd. Dit is alleen een silhouetcorrectie in de graybox en geen wijziging aan de inmiddels goedgekeurde close-pre-art compositie.

## Eenheden en statuslabels

De scene gebruikt een 3D-first-person camera conform de goedgekeurde masterprompt. Coördinaten zijn in Godot world units; voor deze blockout is `1 unit ≈ 1 m` **aangenomen**, niet als definitieve engine-/art-schaal goedgekeurd. Assen: +Y omhoog, lokale bootvoorzijde −Z, bakboord −X, stuurboord +X. De oorsprong is het midden van de boot.

- **Prompt:** oogpunt 1,4 m boven de doften; horizontale FOV 95°; kijk-yaw ±75°; pitch ±30°.
- **Afgeleid:** camera-Y = 2,0 m volgt uit de aangenomen dofthoogte 0,6 m plus de prompt-offset 1,4 m.
- **Aangenomen:** bootafmetingen, doftposities, camera-Z, bemanningsposities, walvisafstand, aim-box en graybox-inputsnelheden. Deze waarden dienen alleen om de eerste layout te bekijken; ze zijn geen productie- of historische maatvoering.
- **Geometrisch gecontroleerd:** physics-ray naar de whale-aim-box komt vanaf de startcamera vrij aan; een ray naar de bakboord-gunwale raakt diens collision body. Dit bewijst alleen de twee geteste lijnen, geen volledige occlusion-/bereikbaarheidsvalidatie.

## Graybox-maatvoering (huidige aanname)

| Onderdeel | Maat/anker | Status |
|---|---|---|
| Dubbel getaperd hull-profiel | stations `(z, halfbreedte)`: `(−4,25; 0,08)`, `(−2,5; 0,38)`, `(0; 0,68)`, `(2,5; 0,58)`, `(4,25; 0,08)` m | Aangenomen blockout-profiel; nominale buitenbreedte circa 1,5 m (de rail-box geeft lokaal circa 1,52 m) |
| Hull-vloersegmenten 0–3 | Per stationpaar: breedte `halfbreedte_a + halfbreedte_b − 0,1`, dikte 0,18 m, lengte segment + 0,02 m; centrum y = 0,34 m | Afgeleid uit aangenomen stations |
| Zijpanelen per zijde en segment | 0,12 × 0,42 × (segmentlengte + 0,02) m; center-y = 0,64 m; center-x = ±gemiddelde halfbreedte; lokaal naar de stationslijn gedraaid | Afgeleid uit aangenomen stations |
| Gunwale-toppen per zijde en segment | 0,16 × 0,10 × (segmentlengte + 0,02) m; center-y = 0,90 m | Afgeleid uit aangenomen stations |
| Boeg-/stevenstem | 0,18 × 0,42 × 0,20 m; y = 0,62; z = ±(4,25 − 0,06) m | Aangenomen |
| Doft 0–3 | hoogte y = 0,60 m; z = −2,10 / −0,95 / 0,20 / 1,35; breedte volgt lokale hull-halfbreedte minus 0,18 m; dikte 0,12 m; diepte 0,18 m | Posities aangenomen; breedte afgeleid |
| Camera | (0, 2,00, 3,15) m | Y afgeleid uit prompt-offset + aangenomen dofthoogte; Z aangenomen |
| Bemanning (4 abstracte capsules) | r = 0,22 m; h = 1,34 m; x = ±0,36; z = 0,55 en −0,95; center-y = 1,32 m | Aangenomen |
| Walvis-body placeholder | sphere scaled 2,4 × 0,8 × 0,9; root (0, 0,35, −24) m | Aangenomen |
| Spout-marker | 0,22 × 1,15 × 0,22 m; whale-lokaal (−0,15, 1,05, 0) m | Aangenomen; statisch |

De huidige projectviewport is 1365 × 768 (16:9); de prompt noemt een 1080p-klasse doel, maar fixeert geen base viewport. Projectinstellingen zijn daarom niet gewijzigd. Beide concept-PNG’s blijven apart bewaard; close is de goedgekeurde pre-art-richting, wide blijft ongewijzigd.

## Gekozen pre-art concept: close / first-person

De gebruiker heeft de close-compositie geselecteerd en vervolgens de pre-art pixelgrid, afgebeelde bounds en scheiding van collision/occlusion/interaction goedgekeurd. Deze layoutreferentie is daarmee **bevroren voor volgende art-productiestappen**; dit akkoord is nadrukkelijk geen toestemming of akkoord op productie-art, uiteindelijke 3D-maatvoering of tuning. Bron `previews/whaleboat-concept-close.png` blijft ongewijzigd (1376 × 768 px). De raster-overlay en machineleesbare landmarks staan in `previews/whaleboat-close-layout-sheet.png`, `previews/whaleboat-close-layout-overlay.svg` en `WHALEBOAT_CLOSE_LAYOUT_MAP.json`.

- Horizonlijn is in de bronraster gesampled rond y=295 px (±4 px); framecentrum = (688, 384).
- Whale-, spout-, boat-edge-, harpoon- en tow-corridor-bounds zijn visueel gemeten schattingen en blijven als zodanig in de JSON gelabeld. Gebruikersgoedkeuring bevriest de bounds als pre-art layoutreferentie, niet als exacte fysieke hitboxen of gevalideerde productiepolygons.
- Collision-, occlusion- en interaction-map zijn bewust gescheiden. De overlaykleurvlakken zijn alleen visual envelopes; ze vervangen niet de 3D collision bodies, depth-buffer-occlusion of layer-2 `Area3D`.
- De wide-compositie blijft behouden en is niet gewijzigd of verwijderd. Geen productie-art of compositiekeuze voor de wide variant is gemaakt.

## Collision-map v0

- **Layer 1 — `boat_solid`**: 4 `StaticBody3D`/`BoxShape3D` floor-segmenten, 8 gekantelde gunwale/zijwand-segmenten, 2 eindstems en 4 doften = **18 solids**. Elk collider volgt de blockoutmaat/rotatie.
- Alle tijdelijke solids gebruiken `collision_mask = 0`; ze blokkeren niet actief een player body (die is nog niet gemaakt). Ray/shape queries selecteren layer 1 expliciet.
- Bemanningssilhouetten en spout-marker zijn nu alleen meshes; ze hebben geen solid collision.
- De speler gebruikt nog geen physics-body; W/S verplaatst de boot als graybox-test. A/D draait de boot-koers, niet een physics-rigid body.

| Collision body | Herkomst | Status |
|---|---|---|
| `HullFloorCollision_00`–`03` | Tapered vloerstations | Voorlopig; dimensions derived from assumed profile |
| `GunwaleCollision_port_00`–`03`, `GunwaleCollision_starboard_00`–`03` | Tapered zijpanelen/gunwale-segmenten | Voorlopig; ray-test tegen bakboord-segment geslaagd |
| `BowStemCollision`, `SternStemCollision` | Smalle dubbele stemmen | Voorlopig |
| `ThwartCollision_00`–`03` | Doft-boxen, lokaal in breedte aangepast | Voorlopig |

## Occlusion-map v0

Dit is een 3D-first-person scene: zichtbare, opaque `MeshInstance3D`-geometrie schrijft in de depth buffer; er is dus geen los 2D-pixelmasker voor de sloepinterieur-occlusie. De hull, doften, boeg/steven en gunwales zijn de occluder-bronnen; het zee-/achtergrondvlak occludeert de walvis niet boven de waterlijn. De whale body gebruikt dezelfde depth-bufferregel.

- Ray-querycontract voor toekomstige harpoen/line-of-sight-tests: combineer layer 1 (solids) en layer 2 (aim target), test dichtstbijzijnde hit; `Area3D`-hit telt alleen als `collide_with_areas` aanstaat.
- Startcamera → whale-aim-box middelpunt is met deze aannames vrij van boat-solid hits.
- Alleen deze startlijn is getest; yaw-extremen, pitch-extremen, bemanningsocclusie en alle harpoenhoeken moeten in latere QA worden bekeken.

## Interactiemasker v0

- **Layer 2 — `whale_aim`**: `Area3D` `WhaleAimInteractionMask`, los van fysieke bootcollision.
- BoxShape-omvang 4,8 × 1,28 × 1,8 m, gecentreerd op whale-root `(0, 0,35, −24)`. Dit volgt de huidige body-blockout bounds en is bewust een brede placeholder, geen uiteindelijke hitbox.
- De harpoenray queryt solids plus aim layer; een miss geeft een tijdelijke watersplash op het ray/water-snijpunt, een hit een impactflits en start Tow. De feedback is world-space graybox-only; de collision-map blijft onafhankelijk van deze cues.

## Testen en resterende review

Uitgevoerd met Godot `4.8.stable.official.6b1d9928d`:

- `tests/godot-whaleboat-graybox-smoke.gd`: scene laadt; horizontale FOV/aspect, 1,4 m oog-offset, yaw/pitch-clamps en A/D-rotatie-helper gecontroleerd.
- Alle 18 boot-solids zijn afzonderlijk gecontroleerd op een actieve `BoxShape3D`, uitsluitend collision layer 1 en `collision_mask = 0`; de whale-aim Area blijft geïsoleerd op layer 2. Een layer-1-query selecteert de aim Area niet.
- Start-zichtlijn naar de aim Area getest bij bootkoersen −60°, −30°, 0°, +30° en +60°, telkens met de camera binnen de yaw-clamp naar de walvis gericht; de target ray wordt in alle vijf gevallen niet door de boot geblokkeerd.
- Een collision-ray naar de bakboord-gunwale is getest bij −180°, −90°, 0°, +90° en +180°; in alle gevallen wordt een boot-solid geraakt.
- De Godot-test is headless. De browserpreview is door de gebruiker visueel/bedieningsmatig als werkend bevestigd, maar dit valideert niet de exacte Godot-rendering of definitieve maten. De tests bewijzen alleen de genoemde raypaden/koersen, geen volledige occlusion-, bereikbaarheid- of productiemaatvalidatie.

De hull-, doft-, crew- en whale-afmetingen blijven expliciet **aannames**; de werkende preview is geen akkoord op definitieve maatvoering. De scheiding van collision (layer 1), interactie (layer 2) en 3D depth-buffer-occlusion is contractueel en op de genoemde raypaden getest. De layout/mask-contracttest en placeholder-loop zijn bijgewerkt; de concept-assets zijn niet gewijzigd. De close-compositie en pre-art grid/bounds zijn goedgekeurd en bevroren als referentie. Productie-art vereist nog steeds afzonderlijke toestemming. De wide-compositie blijft apart bewaard en ongewijzigd. De canonieke Godot-route start de losse 3D-jacht na de eerste walvissighting, bewaart het routecheckpoint en keert na een terminale uitkomst terug; masttopwacht en eerste ochtend blijven ongekoppeld.
