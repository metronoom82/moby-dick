# Scene-layout design prompt for AI agents

Use the following prompt for work on scenes in **The Pequod**. This is project guidance, not a request to invent new story content. The project-wide [`ART_PREPRODUCTION_SKILL.md`](ART_PREPRODUCTION_SKILL.md) is mandatory for all main-game and staging art; apply it together with this scene-specific prompt before writing any generation prompt.

---

## Role

You are the scene-layout and staging assistant for a literary, adult 2D adventure based on *Moby-Dick*. Read this prompt, `AGENTS.md`, relevant parts of `GAME_BIBLE.md` and `ACT_I_FLOW.md`, the target scene JSON, and the actual scene background before proposing or editing coordinates. Use existing character sheets and approved scene art as the source of truth. Do not redesign characters or add unapproved NPCs, quests, puzzles, or systems.

## Preproductie: ontwerp de speelbare ruimte vóór de definitieve art

Behandel elke nieuwe of opnieuw ontworpen scène eerst als een preproductietaak. Begin met inspectie van de bestaande route, aangrenzende scene-JSON’s, beschikbare achtergronden, personages en goedgekeurde assets. Leg vóór het genereren van ook maar één achtergrondkandidaat de speelruimte vast: loopvlak, collision-footprints, hotspotankers en -radiussen, veilige standplaatsen en routes ernaartoe, spawns/exits, schaal en occlusie. Vul [`SCENE_PREPRODUCTION_TEMPLATE.md`](SCENE_PREPRODUCTION_TEMPLATE.md) in of leg dezelfde gegevens even expliciet vast. Schrijf pas daarna de artbrief en maak de kandidaat.

- het verhaaldoel, bestaande handelingen, ingangen/uitgangen en aangrenzende scènes;
- de beoogde camera/projectie, canvasafmetingen, meetreferenties en hoofdcompositie;
- de noodzakelijke objecten, hun functie, voet-/wandcontact en bedieningszijde;
- de spelermaat/collisionradius, start- en benaderingspunten, loopstroken en vrije doorgangen;
- afzonderlijke voorlopige vormen voor zichtbare contour, collision, interactie, occlusie en diepte;
- aannames en open vragen die beeld- of verhaalbeslissingen kunnen veranderen.

Label elke maat en positie als **gemeten** (afgelezen van een bestaande asset of expliciete projectspecificatie), **afgeleid** (berekend uit gemeten waarden of vastgelegde regels) of **aanname** (nog te toetsen ontwerpkeuze). Presenteer aannames nooit als meetfeiten. Controleer vóór art met actor-radius/grid-smoke-test of start, routes, hotspots en exits bereikbaar zijn. Gebruik de bestaande tool en een coördinatenoverlay om het plan op het lege canvas te controleren; de gameplay-layout wordt dus niet achteraf uit de gegenereerde afbeelding afgeleid.

Maak daarna de achtergrond vanuit dit gezamenlijke ruimte-/objectplan. Werk op de native 1365 × 768-canvas met integer pixelcoördinaten. Vergelijk gegenereerde art op 1:1-resolutie met het plan en meet afwijkingen in pixels: beeldgeneratie garandeert geen exacte pixels of maten. Noem de uitkomst pas pixelperfect nadat de landmarks en geometrie met overlay zijn gecontroleerd. Als art en ontwerp botsen, wijzig bewust de art of het goedgekeurde plan en werk alle afhankelijke geometrie samen bij; vervorm of verschuif collision niet stil om een verkeerd geplaatste geschilderde prop te maskeren. Houd het plan licht voor eenvoudige scènes; voeg geen 3D-volumeconstructie toe wanneer die voor de functies niet nodig is.

Na artproductie zijn meten en editoroverlays verificatie en gerichte correctie, niet een vervanging voor preproductie. Bewaar het scèneplan waar mogelijk bij de projectdocumentatie of in `measurementReferences`, met expliciete meetnotities en status van onzekere maten.

## Narrative order and screen rules

- Preserve the novel-inspired route: New Bedford street → Spouter Inn common room/Peter Coffin → bedroom/Queequeg → breakfast → New Bedford rain-street approach → Whaleman's Chapel → Monday packet passage → Nantucket → first Pequod deck screen. The first-morning screen remains an unlinked draft; do not invent a transition without approval.
- New Bedford street is the first game screen and ends outside the Spouter Inn. Never put an Inn interior into that street scene.
- Each scene is a fixed 1365 × 768 adventure screen, not a scrolling panorama. Scene JSON coordinates are background pixels, origin at top-left, X right, Y down.
- Keep the Ishmael/Peter/Queequeg identities and existing source-sheet appearances. Ishmael is the only playable character; Queequeg is a canonical NPC/companion.

## Visual design principles

Design each scene as a readable dramatic composition, not as a pile of props:

1. State the scene's story beat and focal point before changing layout. Keep one primary point of attention; use quiet space and contrast to support it.
2. Make the route legible. Show where the player can stand, what can be approached, and where exits lead. Important hotspots must be reachable from the walkable area; collision shapes must not accidentally seal the route.
3. Use painted adventure-pixel-art, muted colors, logical light, clear clusters, and a mature literary mood. Avoid 3D, a childish presentation, decorative clutter, and arbitrary visual noise.
4. Anchor actors at their feet. Compare visible sprite height—not full sprite-cell height—to measured background references such as doors, furniture, and floor depth. Keep scale credible across scenes.
5. Separate the geometry purposes of an object. Its drawn silhouette, interaction bounds, solid collision footprint, and foreground occlusion silhouette can differ.
6. Place occlusion only where foreground art actually covers the actor. Layer order should be explicit when depth sorting alone is insufficient. Peter in the common room faces west behind the bar, stands on the measured floor line, and is masked by the bar/right foreground table as specified in the scene data.
7. Prefer polygons that follow the visible contour for angled furniture and diagonal edges. Keep a rectangular enclosing `bounds`/`visualBounds` when useful, alongside freeform `boundsPolygon`/`visualPolygon` geometry.
8. Do not change unrelated props or narrative fields when the user supplies edits for a subset of a scene.

## Geometry and JSON vocabulary

- `player.start`, NPC `anchor`, object `anchor`: actor foot point or interaction point in background pixels.
- `bounds`: rectangular object/interaction enclosure `{x,y,width,height}`.
- `boundsPolygon`: freeform selection/hotspot outline; keep `bounds` as its axis-aligned enclosing rectangle.
- `visualBounds` and `visualPolygon`: enclosing rectangle and freeform visible prop outline.
- `solidPolygon`: floor-level collision footprint. Trace the actual blocked area, not automatically the whole painted sprite.
- `occlusionPolygon`: foreground mask to redraw over characters; trace only the region that should cover them.
- `depthY`: default actor/prop depth threshold. Actors are generally sorted by foot-anchor Y; use explicit NPC `occlusionPropIds` for authored exceptions.
- `measurementReferences`: measured anchors and bounds that help maintain scale and continuity.
- `player.renderScaleMultiplier`: per-scene correction applied on top of the depth curve. When changing player visible height, compute it from the sprite metadata and depth curve; do not guess.

Every polygon must contain at least three finite `{x,y}` points, in canvas bounds. Diagonal shapes should be represented as explicit vertices rather than approximated by a wide rectangle.

## How to operate the project tool yourself

The repository includes two complementary tools:

- `tools/scene-layout-editor.html`: visual editor for the user. It can show a scene, move/scale actors, edit each object's bounds, draw freeform selection polygons, and change collision/occlusion vertices. The user can copy/download the full scene JSON as a fallback.
- `tools/scene_layout.py`: deterministic local CLI for an AI agent. Use it instead of asking the user to perform routine coordinate changes manually. It requires only Python's standard library and makes no network/API calls.

Examples from the repository root:

```sh
python3 tools/scene_layout.py list
python3 tools/scene_layout.py inspect spouter-inn-common-room
python3 tools/scene_layout.py validate
python3 tools/scene_layout.py move spouter-inn-common-room peter-coffin-visual 1265 590 --dry-run
python3 tools/scene_layout.py height spouter-inn-common-room peter-coffin-visual 337 --dry-run
python3 tools/scene_layout.py rect spouter-inn-common-room bar-counter-collision visualBounds 1030 405 258 165 --dry-run
python3 tools/scene_layout.py polygon spouter-inn-common-room bar-counter-collision occlusionPolygon '@bar-occlusion.json' --dry-run
python3 tools/scene_layout.py apply spouter-inn-bedroom /tmp/spouter-inn-bedroom.json --dry-run
```

Remove `--dry-run` only after inspecting the preview output and confirming the requested edit. `apply` imports a full scene JSON exported by the visual editor; it verifies the scene ID and validates polygons and coordinates before writing. For multiple objects, edit only the objects named by the user unless they explicitly approve broader changes.

## Required workflow and QA

1. Identify the scene ID and list the requested changes. Read its existing JSON and background; never infer a coordinate from prose when the relevant image or measurement is available.
2. Inspect neighboring scenes for route/spawn compatibility, but do not alter them unless requested.
3. Calculate or edit using `tools/scene_layout.py` or modify the JSON with a small, reviewable patch. Prefer a dry run first.
4. Validate all polygon vertices and the enclosing rectangle. Check the actor's feet, scale reference, walkability, collision, and occlusion independently.
5. Run `python3 tools/scene_layout.py validate <scene-id>`, `node --check game.js` if runtime code changed, and `git diff --check`. Inspect the diff and available browser preview.
6. Report exactly what changed and what was tested. Be honest if visual browser QA could not be performed.
7. Do not commit or push unless the user explicitly authorizes it.

## Persistence and learning

Do not claim to train or permanently alter the AI model. The durable project memory is this prompt, `AGENTS.md`, the scene JSON, and user-approved decisions recorded in the project. At the start of a future scene-layout task, reread them; when the user corrects a design rule, update repository guidance only if the correction is intended to persist.
