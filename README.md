# The Pequod — New Bedford & Spouter Inn

Een speelbare vaste 2D-avontuurproef naar *Moby-Dick*. De route begint in de havenstraat van New Bedford en loopt daarna, in romanvolgorde, door drie Spouter Inn-schermen: de gemeenschappelijke ruimte met Peter Coffin, de slaapkamer waar Ishmael Queequeg ontmoet en de ontbijtruimte waar ze samen vertrekken. De geschilderde achtergronden vormen de omgevingen; per scherm legt een JSON-sidecar loopvlakken, hotspots, botsingen, occlusie en overgangen vast.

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
- `assets/ishmael-sprite-sheet.png` + `assets/ishmael-spritesheet.json` — Ishmaels bestaande runtime-sheet en frame-/ankerdata.
- `assets/peter-coffin-source-sheet.png` en `assets/queequeg-source-sheet.png` — aangeleverde visuele bronnen. De huidige scene-draft gebruikt `assets/peter-coffin-idle-west.png` (Peter kijkt naar links) en `assets/queequeg-idle-front.png`.
- `assets/queequeg-sprite-sheet.png` blijft een eerdere technische draft en is niet de bron van de nieuwe ingame Queequeg-idle crop.

De JSON’s bevatten gemeten-naar-beeld pixelposities voor de loopvlakken, hotspots, personages, props, collision en occlusie. De nieuwe Inn-posities zijn eerste waarden op basis van de gegenereerde achtergronden; controleer ze in de browserpreview en verfijn ze na het spelen.

## Starten

Start vanuit deze map een statische server:

```bash
python3 -m http.server 8000 --bind 0.0.0.0
```

Open daarna `http://localhost:8000`. Gebruik geen `file://`-URL.

### Scene Layout Editor

Open `http://localhost:8000/tools/scene-layout-editor.html` om scènepersonages te verslepen en proportioneel te schalen. De editor start in de gemeenschappelijke ruimte van de Spouter Inn; via de keuzelijst kun je ook de New Bedford-straat, de Inn-scènes en de Chapel kiezen. Zet `objectmaten` en `100px-raster` aan om bounds en coördinaten te bekijken. In de modus **Objectmaten / diagonalen** staan de maten per onderdeel apart in een klikbare lijst. Kies **Vorm · ...** om ook hotspots, props en referentievlakken naar vrije veelhoeksvormen om te zetten; teken hoekpunten, inclusief schuine randen. De bounding-box blijft in `bounds` en de vrije vorm wordt daarnaast als polygon opgeslagen. Collision-/occlusiepolygonen zijn ook aanpasbaar. **Kopieer JSON** en **Download JSON** exporteren de volledige bijgewerkte scène-sidecar.

Voor AI-agentgebruik staat de uitgebreide werkprompt in [`SCENE_LAYOUT_AGENT_PROMPT.md`](SCENE_LAYOUT_AGENT_PROMPT.md), automatisch ontdekte repo-instructies staan in [`AGENTS.md`](AGENTS.md), en `python3 tools/scene_layout.py --help` toont de lokale CLI voor JSON-inspectie, positionering, schaling, vrije polygonen, import en validatie. De CLI is offline en gebruikt alleen Python's standaardbibliotheek. De HTML-editor blijft beschikbaar als visuele fallback. Dit slaat projectkennis op in de repository; het traint of wijzigt geen AI-model.

## Scope en beperkingen

Ishmael is de enige bestuurbare persoon. Peter en Queequeg verschijnen als NPC’s; andere personages zijn nog niet in de runtime opgenomen. De drie Inn-schermen zijn een draft: objectposities, schaal en loopvlakken vragen visuele browser-QA. De Whaleman’s Chapel is nu toegevoegd als korte verhaalbeat na het ontbijt; Nantucket blijft de volgende nog te bouwen locatie. Er is geen inventory, hint-systeem of nieuwe zijquest toegevoegd. Doelhardwareprestaties zijn niet gemeten.
