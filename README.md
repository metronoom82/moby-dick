# The Pequod — Act I-route

Een speelbare vaste 2D-avontuurproef naar *Moby-Dick*. De route begint in de havenstraat van New Bedford en loopt daarna, in romanvolgorde, door de gemeenschappelijke ruimte met Peter Coffin, de slaapkamer waar Ishmael Queequeg ontmoet, de ontbijtruimte, een aparte regenstraat naar de Whaleman’s Chapel, de Chapel zelf, de maandagse packet-overtocht naar Nantucket, de haven en Elijahs waarschuwing, het Pequod-dek en een compacte zeebrug tot aan de eerste walvismelding. De canonieke Godot-route start de bestaande 3D-graybox na de walvissighting; een afzonderlijke native 2D-look-devproef is rechtstreeks startbaar maar niet gerouted. De scope en open save-/tuningpunten staan in [`WHALEBOAT_GAME_LOOP_DRAFT.md`](WHALEBOAT_GAME_LOOP_DRAFT.md). De eerste ochtend en de losse masttopwacht blijven ongekoppeld. Na een terminale uitkomst van de routed jacht landt de speler op hetzelfde dekcheckpoint en heeft daar een expliciete nieuwe poging. De geschilderde achtergronden vormen de adventure-omgevingen; per scherm legt een JSON-sidecar loopvlakken, hotspots, botsingen, occlusie en overgangen vast.

Zie [`GAME_BIBLE.md`](GAME_BIBLE.md) voor gameplay- en productierichtlijnen, [`GAME_ROADMAP.md`](GAME_ROADMAP.md) voor de verhaallijn, [`ACT_I_FLOW.md`](ACT_I_FLOW.md) voor scènevolgorde, [`BRANCHES_AND_LOGBOOK.md`](BRANCHES_AND_LOGBOOK.md) voor keuzes en logboek, en [`CHARACTER_SPRITESHEET_PROMPTS.md`](CHARACTER_SPRITESHEET_PROMPTS.md) voor de geplande personagesheets.

## Besturing

| Toets | Actie |
| --- | --- |
| `W` / `↑` | Naar achteren lopen |
| `S` / `↓` | Naar voren lopen |
| `A` / `←` | Naar links lopen |
| `D` / `→` | Naar rechts lopen |
| `Shift` | Rennen; de loopcyclus speelt sneller af |
| `E` of `Spatie` | Nabije hotspot onderzoeken of met iemand praten |
| `Enter` of `Esc` | Dialoog sluiten en, waar van toepassing, doorgaan |

## Scènes en assets

Alle scènecoördinaten gebruiken de beeldpixels van een 1365 × 768 canvas.

- `assets/new-bedford-street.png` + `assets/new-bedford-street.json` — de buitenstraat en de ingang naar de herberg.
- `assets/spouter-inn-common-room.png` + `.json` — avond, Peter Coffin en de trap naar boven. De JSON legt de gemeten deuropening, doelhoogte van de personages, Peter-anker achter de bar en bar-occlusiepolygoon vast.
- `assets/spouter-inn-bedroom.png` + `.json` — de gedeelde slaapkamer en Queequegs aankomst.
- `assets/spouter-inn-breakfast-room.png` + `.json` — ochtendontbijt en vertrek uit de herberg.
- `assets/new-bedford-chapel-walk.png` + `.json` — aparte regenstraatroute met zichtbare Chapel-ingang; traptreden liggen buiten het loopvlak.
- `assets/whalemans-chapel.png` + `.json` — Father Mapple’s preek en de overgang naar de packet-overtocht.
- `assets/nantucket-packet-passage.png` + `.json` — korte maandagse zeepassage en aankomsthotspot voor Nantucket.
- `assets/nantucket-harbor.png` + `.json` — de kade, de drie schepen, de Pequod-loopplank en Queequeg als metgezel. `nantucket-elijah-warning.json` hergebruikt deze achtergrond en voegt Elijahs dialoog en een statische NPC-cutout toe.
- `assets/pequod-deck.png` + `.json` — het eerste vaste scherm aan boord; mast, relingen en het centrale dekpad. `pequod-voyage-bridge.json` hergebruikt de dekgeometrie en voert via vertrek, Ahab en de Quarter-Deck-toespraak naar de eerste walvismelding.
- `assets/pequod-first-morning.png` + `.json` — art-/scene-draft van de stille eerste ochtend op zee; nog niet aan het aankomstdek gekoppeld.
- `assets/ishmael-sprite-sheet.png` + `assets/ishmael-spritesheet.json` — Ishmaels bestaande runtime-sheet en frame-/ankerdata.
- `assets/peter-coffin-source-sheet.png` en `assets/queequeg-source-sheet.png` — aangeleverde visuele bronnen. De huidige scene-draft gebruikt `assets/peter-coffin-idle-west.png` (Peter kijkt naar links) en `assets/queequeg-idle-front.png`.
- `assets/elijah-idle.png`, `assets/ahab-idle.png` en `assets/starbuck-idle.png` — statische transparante NPC-cutouts voor de routebrug; geen walk-cycles.
- `assets/queequeg-sprite-sheet.png` blijft een eerdere technische draft en is niet de bron van de nieuwe ingame Queequeg-idle crop.

De JSON’s bevatten gemeten-naar-beeld pixelposities voor de loopvlakken, hotspots, personages, props, collision en occlusie. De nieuwe Inn-posities zijn eerste waarden op basis van de gegenereerde achtergronden; controleer ze in de browserpreview en verfijn ze na het spelen.

## Godot-port

Naast de browsergame bevat deze repository nu een Godot 4-project in `project.godot`, met `godot/main.tscn` als startscène. De port leest dezelfde scene-sidecars, achtergronden, spritesheetmetingen, hotspots, collision-/occlusionpolygonen en logboekdata uit `assets/`; er zijn geen parallelle scene-coördinaten of nieuwe verhaalbeats toegevoegd. Het startscherm is New Bedford, net als de browserroute. De losse eerste-ochtend- en masttopwacht-scènes zijn niet aan de canonieke route gekoppeld.

Open `project.godot` met Godot 4 of start het project vanuit de repositorymap:

```bash
godot --path .
```

Besturing: `WASD` of pijltjestoetsen om te bewegen, `Shift` om te rennen, `E`/`Spatie` om te interacteren of een dialoog te sluiten, `1`–`9` om een dialoogkeuze te maken, `J` voor het logboek en `F3` voor de loop-/collisiondebugweergave. Voortgang wordt afzonderlijk opgeslagen onder Godots `user://`-map.

De Godot 4.8-engine-smoketest controleert boot, beweging, herberginteractie, flags, scènesprongen en het gemaskeerde water. Op Linux kun je hem uitvoeren met een tijdelijke gebruikersdatamap zodat testsaves je normale save niet wijzigen:

```bash
mkdir -p /tmp/godot-moby-smoke
XDG_DATA_HOME=/tmp/godot-moby-smoke godot --headless --path . --script res://tests/godot-runtime-smoke.gd
```

Deze headless test is geen visuele renderer- of handmatige playtest.

### Sloepjacht · speelbare SVGA-stijl in native 2D

De realtime jacht heeft een native 2D-look-devproef in `godot/whaleboat-svga-2d-prototype.tscn`, die rechtstreeks startbaar is en dezelfde `WhaleboatHuntFlow` gebruikt. De 2D-proef gebruikt nu screen-space meetankers voor de vijf afzonderlijke crew-sprites en spreidt de roeiers over de zichtbare bootstations. De canonieke routebridge en route-JSON blijven onveranderd op `godot/whaleboat-graybox.tscn` wijzen; adventure-scenes, exits en point-and-click-systemen zijn niet gewijzigd. De 2D-proef is nog geen vervanging van de routed 3D-jacht en blijft onder directe review.

Start de 2D-proef rechtstreeks in Godot 4.8:

```bash
godot --path . res://godot/whaleboat-svga-2d-prototype.tscn
```

De scène gebruikt `Sprite2D`-lagen: de bestaande close-compositie als geschilderde sloep/oceaanplaat, een afzonderlijke bewegende walvissprite, fasebeelden voor duik-/eindbeats en vijf afzonderlijke bemanningssprites. Het geschilderde scènebeeld en zijn sprite-lagen bewegen subtiel samen op W/S en A/D; de walvis verplaatst en de crew/oars animeren. Er zijn precies vijf zichtbare bemanningsleden: Starbuck, Queequeg en drie naamloze roeiers; Ishmael blijft de onzichtbare speler/camera. Vóór de dart stuurt Starbuck achterin en roeit Queequeg voorin. Alleen na een geslaagde dart en wanneer de walvis de boot meetrekt, wisselen Starbuck en Queequeg van plek. De AI-sprite-assets zijn kandidaat-look-dev, geen productie-goedgekeurde art of bewijs van maatvoering.

De onderliggende `WhaleboatHuntFlow` blijft live en levert de enige gameplay-tick: muisrichtpunt + RMB vasthouden/LMB schiet, W/S roeit of beheert de lijn, A/D stuurt, E houdt en Q kapt. `Area2D` + `CollisionShape2D` vormen een aparte whale-target; aim guide, compositie en collision zijn los gehouden en de collisionmaat is niet uit de beeldpixels afgeleid. De crewposes bewegen als 2D-sprites en de vier roeispanen volgen de slag; dit is geen volledig per-frame handgetekende animatiesheet. Voor de capsized-uitkomst gebruiken we bewust niet de full-frame plaat met ingebakken extra crew. De bronkeyframes behouden hun raster; afwijkende 1365/1376-breedtes worden gecentreerd, niet uitgerekt. De compositie en art-assets blijven kandidaten, niet maat- of productiegoedkeuring.

Besturing: `W/S` roeien of de lijn beheren, `A/D` sturen tijdens Tow, muis richten, `RMB` vasthouden + `LMB` voor een harpoenpoging, `E` de lijn houden, `Q` kappen, `1/2` crewrol kiezen, `H` hulp en `Esc` pauze. De openingshulp bevat dezelfde uitleg; kies **Begin jacht** om meteen te spelen. De eerste hands-on Godot 4.8-speeltest kan nu beginnen: controleer de uitsnede/seam van de bovenste SVGA-artstrook, de vijf bemanningsfiguren en hun rolwissel, aim/hit/miss, Tow-lijnbesturing, uitkomsten en pauze/retry. Er is nog geen handmatige visuele speeltest afgerond; headless tests valideren code en scènecontracten, niet leesbaarheid, timinggevoel of artkwaliteit.

Smoke-tests (automatisch; vervangen geen hands-on visuele Godot-speeltest):

```bash
godot --headless --path . --script res://tests/godot-whaleboat-svga-2d-prototype-smoke.gd
```

De route-integratietest (`godot-whaleboat-route-integration-smoke.gd`) controleert de handoff naar de bestaande 3D-graybox, de terugkeer naar hetzelfde dekcheckpoint en de retry-hotspot. De afzonderlijke native 2D-look-devproef blijft standalone; de data-gedreven adventure-scenes en route-JSON blijven ongewijzigd.

### Sloepjacht-graybox

De losse 3D-graybox staat in `godot/whaleboat-graybox.tscn`; hij is bewust niet ingesteld als adventure-startscène. De voorlopige collision bodies en whale-aimmasker zijn getest. De flow heeft contextuele controls, een echte harpoon aim-ray met een world-space watersplash bij een misser en impactflits bij een treffer, autonome whale timing (Spout → Turn → Sound → zichtbare surface/dive-waarschuwing → herhaalde harpoon window → Tow-vertraging → Exhausted) en een conditionele resolver voor catch, cut, snapped, towed, capsized en escaped. E-hold verlaagt de lijnspanning en laat de crew-brace zien; Q-cut toont eindstukken aan beide lijnankers, apart van een middenlijnbreuk. De uitkomstregels gebruiken tijdelijke graybox-tuningwaarden in de Inspector (lijnspanning, max lijn, bereik); die zijn niet als prompt-exacte balans gevalideerd. Open hem rechtstreeks in Godot 4.8:

```bash
godot --path . res://godot/whaleboat-graybox.tscn
```

De aparte art-lookdevvariant is `godot/whaleboat-art-preview.tscn`; die toont een getextureerde low-poly sloepschaal, water, ronde henneplijn, walvis met bewegende vinnen, vier anonieme crewvormen en visueel roeiende oars, plus wake-strips en een stowed/visueel geworpen harpoen. De Spout-/watercues gebruiken een pulserende alpha-sprite en ring. Deze vormen en poses zijn procedurele runtime-lookdev, geen definitieve Blender/GLB-assets. Omdat de sandbox geen displayserver heeft, staat er ook een browserviewer klaar die actuele Godot-geometrie/materialen exporteert. `tools/whaleboat-art-viewer/playtest.html` biedt nu een interactieve workspace-speeltestproxy voor bemanningsposes, besturing, signalen, lijnuitkomsten, hulp, pauze en retry. Dit is nog steeds géén Godot-runtime-render: gameplay/fysica en de canonieke route draaien hier niet in de browser. Zie [`tools/whaleboat-art-viewer/README.md`](tools/whaleboat-art-viewer/README.md) voor grenzen en starten. De gewone graybox en route gebruiken de art-preview niet als default:

```bash
godot --path . res://godot/whaleboat-art-preview.tscn
```

De canonieke routehandoff blijft via dezelfde routebridge naar de bestaande `godot/whaleboat-graybox.tscn` lopen. De native 2D-look-devproef blijft rechtstreeks startbaar, maar is niet aan de route gekoppeld. Na een terminale uitkomst van de routed jacht keer je terug naar het bestaande dekcheckpoint en biedt dezelfde sloep-hotspot een retry. Browserweergave is een proxy, geen Godot-runtime.

De eenvoudige hull-/crew-/walvismaten zijn expliciet graybox-aannames, geen productie-layout. Zie [`WHALEBOAT_GAME_LOOP_DRAFT.md`](WHALEBOAT_GAME_LOOP_DRAFT.md) voor de promptcamera en fasevolgorde en [`WHALEBOAT_LAYOUT_MASKS.md`](WHALEBOAT_LAYOUT_MASKS.md) voor de voorlopige maatvoering/masks. De headless scene-contracttest:

```bash
XDG_DATA_HOME=/tmp/godot-moby-route-smoke godot --headless --path . --script res://tests/godot-whaleboat-route-integration-smoke.gd
godot --headless --path . --script res://tests/godot-whaleboat-graybox-smoke.gd
godot --headless --path . --script res://tests/godot-whaleboat-hunt-flow-smoke.gd
godot --headless --path . --script res://tests/godot-whaleboat-ai-timing-smoke.gd
godot --headless --path . --script res://tests/godot-whaleboat-outcome-smoke.gd
godot --headless --path . --script res://tests/godot-whaleboat-1000-cases.gd
```

## Starten

Start vanuit deze map een statische server:

```bash
python3 -m http.server 8000 --bind 0.0.0.0
```

Open daarna `http://localhost:8000`. Gebruik geen `file://`-URL.

Run de gerichte routecontroles met `node tests/adventure-flow.test.js`, `node tests/whaleboat-route-bridge.test.js` en `node tests/scene-reachability.test.js`. Ze controleren de bestaande Act I-route, de overgang via Elijah en de volgorde van vertrek/Ahab/Quarter-Deck tot aan de walvissighting; bereikbaarheid wordt collision-aware over alle scènes gecontroleerd. De Godot-smoke `tests/godot-whaleboat-route-integration-smoke.gd` controleert dat de canonieke route naar de bestaande 3D-graybox gaat, plus checkpointterugkeer en retry. De native 2D-look-devproef heeft een eigen Godot-smoke en blijft rechtstreeks startbaar maar niet gerouted. De losse masttopwacht blijft ongekoppeld. De browserroute blijft een preview en start geen Godot-runtime.

### Scene Layout Editor

The preproduction plan for the active scene backgrounds, including revised layout assumptions and QA status, is documented in [`SCENE_ART_REDESIGN_PLAN.md`](SCENE_ART_REDESIGN_PLAN.md). Small blank-canvas plans are versioned under `previews/art-redesign/preproduction/`; large original/candidate comparison sheets are local QA artifacts and are not required to run the game.

Open `http://localhost:8000/tools/scene-layout-editor.html` om scènepersonages te verslepen en proportioneel te schalen. In de geometrie-modus kun je nu ook direct op een vlak/contour in het canvas klikken om het te selecteren; sleep binnen een polygoon om die als geheel te verplaatsen. De editor start in de gemeenschappelijke ruimte van de Spouter Inn; via de keuzelijst kun je ook de New Bedford-straat, de Inn-scènes, de Chapel-straatroute, de Chapel, de packet-overtocht, de Nantucket-haven en Elijahs waarschuwing, het Pequod-dek en de verhaalbrug kiezen. De eerste ochtend op zee blijft een losse draft. Zet `objectmaten` en `100px-raster` aan om bounds en coördinaten te bekijken. In de modus **Objectmaten / diagonalen** staan de maten per onderdeel apart in een klikbare lijst. Kies **Vorm · ...** om ook hotspots, props en referentievlakken naar vrije veelhoeksvormen om te zetten; teken hoekpunten, inclusief schuine randen. De bounding-box blijft in `bounds` en de vrije vorm wordt daarnaast als polygon opgeslagen. Collision-/occlusiepolygonen zijn ook aanpasbaar. **Kopieer JSON** en **Download JSON** exporteren de volledige bijgewerkte scène-sidecar.

Voor AI-agentgebruik staan het pixelplan voor de acht scènerenovaties in [`SCENE_REBUILD_PREPRODUCTION.md`](SCENE_REBUILD_PREPRODUCTION.md), de invulbare preproductiesheet in [`SCENE_PREPRODUCTION_TEMPLATE.md`](SCENE_PREPRODUCTION_TEMPLATE.md), de uitgebreide werkprompt in [`SCENE_LAYOUT_AGENT_PROMPT.md`](SCENE_LAYOUT_AGENT_PROMPT.md), automatisch ontdekte repo-instructies in [`AGENTS.md`](AGENTS.md), en `python3 tools/scene_layout.py --help` toont de lokale CLI voor JSON-inspectie, positionering, schaling, vrije polygonen, import en validatie. De CLI is offline en gebruikt alleen Python's standaardbibliotheek. De HTML-editor blijft beschikbaar als visuele fallback. Dit slaat projectkennis op in de repository; het traint of wijzigt geen AI-model.

## Scope en beperkingen

Ishmael is de enige bestuurbare persoon. Peter en Queequeg verschijnen als NPC’s; andere personages zijn nog niet in de runtime opgenomen. De drie Inn-schermen zijn een draft: objectposities, schaal en loopvlakken vragen visuele browser-QA. De Chapel en Nantucket-kade zijn speelbaar via de nieuwe regenstraat- en packet-overtocht-scènes; loopvlakken, interactieafstand en NPC-schaal vragen nog visuele browser-QA. Het aankomstdek en de art-/scene-draft voor de eerste ochtend zijn toegevoegd; de ochtend-scène is nog niet verbonden met een overgang en browser-QA blijft open. Er is geen inventory, hint-systeem of nieuwe zijquest toegevoegd. Doelhardwareprestaties zijn niet gemeten.
