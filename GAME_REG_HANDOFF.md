# Handoff naar game-reg — scene art en adventure clue

**Doel:** de Chapel→packet-overtocht→Nantucket→Pequod-adventureroute afronden, met de regenstraatroute naar de Chapel; de eerste-ochtend-scène blijft ongekoppeld.

De haven- en Chapel-artpakketten zijn lokaal geïmplementeerd; de twee transit-scènes zijn vervolgens als eigen, geometry-first route-schermen toegevoegd. Dit document registreert de overdracht/status; er zijn hier geen GBT-nummers verzonnen en er is geen externe workerstart geclaimd.

## Werkpakket A — alternatieve schepen zichtbaar in Nantucket

**Status: geïmplementeerd op deze branch; browser-speeltest blijft open.**

**Bronnen:** `assets/nantucket-harbor.png`, `assets/nantucket-harbor.json`, `assets/devil-dam-ship.png`, `assets/tit-bit-ship.png`; romanbron: hoofdstuk XV, *The Ship*.

De twee scheepsbounds zijn vóór compositing vastgelegd in `measurementReferences.secondaryWhalingShips`: Devil-Dam `(270,327,126×87)` en Tit-bit `(404,330,126×83)`. De bestaande seawall-bollard is opnieuw vóór Devil-Dam gezet. De oorspronkelijke achtergrondpixels buiten de scheepsregio zijn behouden. Er zijn geen nieuwe hotspots of colliders toegevoegd; de scheepskeuzedialoog blijft op de bestaande gangplank.

**Gecontroleerd:** 1365×768, drie herkenbare schepen, art-diff alleen in de bounds van de scheepslaag, scene validator en flow-/geometrieregressietests slagen. Browser-input is nog niet bevestigd.

## Werkpakket B — gedenkplaten als Chapel-aanwijzing

**Status: geïmplementeerd op deze branch; in-game browsercontrole blijft open.**

**Bronnen:**
- `assets/whalemans-chapel.png` en `assets/whalemans-chapel.json`
- Boekbron: `herman-melville-moby-dick.txt`, hoofdstuk VI, *The Chapel* (een zeeman verloren overboord, een roeibootbemanning door een walvis weggesleept en een kapitein gedood door een potvis)

Eerst zijn de plaatbounds (`x=377/947, y=278, 40×66px`) en de hotspot (`x=510, y=430`, radius 175) vastgelegd; daarna is de art binnen die twee wandvlakken aangepast. Ishmael staat op de loopbare rand van het gangpad op de inspectieplek. De decoratie heeft geen collider/occlusion en verandert de bestaande kaartgeometrie niet. De inspectie is optioneel en geeft extra context bij de latere keuze voor de oude, zeewaardige Pequod.

**Gecontroleerd:** platen zichtbaar op de 1365×768-art en buiten de ramen/kansel; de beeld-diff is beperkt tot het gebied tussen de twee tablet-bounds. Hotspot-/walkability-assertions, scene validator en adventure-flowtest slagen. Daadwerkelijke browserinteractie is nog niet bevestigd.

## Werkpakket C — integratie en regressie

**Status:** lokale route-/integratiechecks zijn uitgevoerd. Geautomatiseerde browserinteractie ontbreekt nog.

**Gecontroleerd:**
- `python3 tools/scene_layout.py validate` slaagt voor alle scènes.
- `node tests/adventure-flow.test.js` doorloopt de volledige herberg-tot-Pequod-route, de optionele tabletclue, beide foute scheepskeuzes en de juiste Pequod-overgang; de test bewaakt ook dat nergens naar de eerste-ochtend-draft wordt gelinkt.
- `node tests/scene-reachability.test.js` slaagt voor alle spawns en hotspots in alle tien scènes met runtime-walkability- en collisionchecks.
- `node --check game.js` en `git diff --check` slagen.
- Geen overgang naar de eerste-ochtend-scène; niet committen of pushen.

## Huidige technische context

- De ship-choice-UI en test staan al in `game.js`, `index.html`, `style.css` en `tests/adventure-flow.test.js`.
- De route gaat nu van ontbijt via `new-bedford-chapel-walk` naar de Chapel, daarna via `nantucket-packet-passage` naar de Nantucket-kade; de Pequod-keuze activeert daarna `pequod-deck`.
- Er is geen browser-engine/automatisering in de sandbox. De live preview op poort 4173 is beschikbaar; rapporteer handmatige runtime-QA als resterend totdat die daadwerkelijk is uitgevoerd.
