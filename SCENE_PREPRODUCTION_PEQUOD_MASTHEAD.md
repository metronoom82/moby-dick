# Preproductie — Pequod masthead watch

**Status:** layout v1 met brede vloer is achterhaald door Melvilles masttopbeschrijving. Boekgetrouwe layout v2 met twee smalle t'gallant cross-trees is op de unlinked draft-scène en art toegepast; de scène blijft buiten de canonieke flow. De sparmaat en spacing zijn expliciete pixel-aannames, geen maten uit de roman.

## 1. Verhaal en route

- **Scene ID / titel:** `pequod-masthead-watch` / Pequod — de eerste masttopwacht.
- **Verhaalbeat:** na de eerste dagen op zee krijgt Ishmael zijn eerste masttopwacht. De speler richt zijn aandacht op horizon, water of wind; de wacht leert signalen lezen en vormt later de ingang naar de valse *spirit-spout* en echte walvismelding.
- **Doel:** neem de wacht waar, kies een focus, meld wat Ishmael werkelijk heeft gezien en keer veilig terug naar het dek.
- **Vorige scène:** beoogd `pequod-deck`, via een nog niet toegevoegde interactie bij de mainmast; tijdelijke verticale slice. De draft staat bewust nog los van de entry-flow. De uiteindelijke roman-flow plaatst de beat na Ahab’s eerste verschijning en vóór de Quarter-Deck-toespraak.
- **Volgende scène:** `pequod-deck`, spawn `from-masthead-watch`, na de wachtmelding. De spawn is toegevoegd; geen entry-link is toegevoegd.
- **Scopegrens:** `pequod-first-morning` blijft ongekoppeld. Geen walvisboot, Ahab-sprite, andere nieuwe NPC, crow’s nest, extra prop of tweede gameplay-systeem in deze scène.

## Boekcorrectie — leidend plan v2 vóór nieuwe art

Melville beschrijft in **“The Mast-Head”** Ishmaels plek als het uiteinde van de t’gallant-mast, waar hij staat op **“two thin parallel sticks … called the t’ gallant cross-trees”**. Hij benadrukt dat de standplaats blootgesteld en oncomfortabel is; de drie masttoppen worden in de daglichturen in beurten bemand. Voor de zuidelijke walvisvaarder is er geen beschut crow’s nest. De eerdere brede houten vloer en v12-voorstellen zijn daarom niet langer leidend.

| Element | Plan v2 | Waardestatus |
|---|---|---|
| Canvas / horizon | 1365×768; horizon y=310 | **Gemeten/behouden** uit scene- en artcontract |
| Mast | centerline x=683; loopt door de kruisbomen | **Gemeten** aan `pequod-deck.png`; beperkte lower-mast-footprint voor collision is **afgeleid** |
| Cross-trees | twee losse, parallelle spars van x=360 tot 1005; elk circa 18 px dik; bands y=671–689 en y=695–713, met 6 px open tussenruimte | **Aanname** voor leesbaarheid op 1:1; de roman geeft geen pixelmaat |
| Staanplaats / start | Ishmael `(525,680)`, rug naar horizon, op de achterste spar | **Aanname**, gekozen voor de bestaande sprite en zichtlijn |
| Collision | ground-band omsluit alleen de twee smalle spars; radius far 5 / near 8 px; mast footprint x=667–699 blokkeert oversteken door de mast | **Afgeleid/aanname**; cirkel van Ishmael past op een 18 px spar en kan niet door het hout of open water lopen |
| Occlusion | de mast-masker ligt boven de actor bij overlap; de voorste spar occludeert alleen een actor die erachter staat; geen collision op de occlusion-only spar | **Afgeleid** uit dieptevolgorde; runtime-test controleert beide lagen |
| Interacties | focus → verslag/logboek → afdalen naar dek; alle drie ankers `(525,680)`, radius 42 px, met bestaande flags en gating | **Afgeleid** uit de gevaarlijk smalle standplaats; geen heen-en-weer lopen over een brede vloer of nieuw systeem |
| Animatiezones | watermasker `assets/pequod-masthead-watch-water-mask.png`, bounds x=0–1365/y=325–610; mast, horizon, vier wantlijnen en verticale halyard als cut-outs | **Afgeleid** om later shimmer/drift alleen op de zee te beperken; mask is voorbereid, animatie niet geïmplementeerd |

De bands zijn smalle houten staven, geen platform: het kleine gat ertussen blijft zichtbaar; de runtime-collision bevat alleen het smalle omsluitende loopvlak waar de speler-radius door beide spars gedragen wordt. Alle drie safe interactions delen dezelfde standplek. Geen crow’s nest, reling, walvis, spuit of zichtbare bemanning. Dit plan vervangt de oude safe zones `(790,690)` en `(410,700)`; de exit gebeurt interactief vanaf de wachtplek.

**Pre-art QA v2 afgerond vóór beeldgeneratie:** overlay op 1365×768 met mast, twee exacte bands, veilige stand en interaction radius gecontroleerd; `node tests/masthead-watch-layout-v2.test.js` bevestigt veilige stand, mast-solid, bereikbaarheid van de sequentiële hotspots en blokkade door de mast. Runtime-QA test de mast- en voorste-spar-occlusion; `tests/masthead-water-mask.test.js` controleert dat zee alpha krijgt maar horizon, mast, wantlijnen, halyard en sparren uitgesloten blijven. De 1:1 art is in `assets/pequod-masthead-watch-cross-trees.png` gezet; de scene-sidecar gebruikt de smalle collisionband, co-located focus/report/exit en watermasker. De draft blijft ongekoppeld aan de canonieke flow.

## Historisch plan v1 — Canvas, schaal en ruimte (vervangen door boekplan v2)

> Alle geometrie en safe zones in deze historische sectie, plus de oorspronkelijke kandidaatnotities verderop, zijn vervangen door het boekplan v2 hierboven. Niet gebruiken voor nieuwe art/runtimewijzigingen.

- **Canvas/camera:** 1365 × 768, fixed, top-left pixel origin. **Gemeten:** dit is de projectspecificatie en de bestaande Pequod-achtergrondmaat.
- **Bron van actor-schaal:** Ishmael sprite metadata meldt een cel van 160 × 260 px en foot-anchor `(80,260)`. **Gemeten.** De zichtbare pixels zijn kleiner dan de cel; controleer de alpha-bounds bij scene QA.
- **Spelerstart:** `(525,690)`, facing up/horizon. **Aanname.** Dit zet Ishmael links van het mastbeslag op de open kruisbalk.
- **Walkbare kruisbalk:** polygon `(360,630) → (1005,630) → (1040,738) → (330,738)`. **Aanname.** Alleen deze open, blootgestelde t'gallant cross-trees zijn grond; géén afgesloten crow’s nest. De smalle, horizontale baan ondersteunt beperkt lopen en houdt de uitkijk kwetsbaar.
- **Collision:** scene radius far 10 / near 22 px; waarden overgenomen/afgeleid van de huidige Pequod-deck-schaal, daarna met de balkbreedte controleren. Geen collision op horizon of water.
- **Routecheck:** start naar de drie focus-/report-/exit-ankers over de balk; houd minimaal de near-radius (22 px) binnen de polygonrand. De centrale mastvoet wordt visueel boven de vloer gehouden en krijgt alleen collision als de gegenereerde vloerfootprint dit nodig maakt.

### Interaction plan

Alle interaction bounds zijn **aannames** tot native-resolutie artreview; veilige standzones zijn vooraf vastgelegd.

| ID / functie | Anchor / radius | Veilige standzone | Route vanaf start |
|---|---:|---|---|
| `choose-watch-focus` — kies horizon/water/wind in dialoog | `(525,690)` / 78 px | `(525,690)` | startpunt |
| `report-watch` — meld de waarneming; pas beschikbaar na focuskeuze | `(865,680)` / 78 px | `(790,690)` | langs de kruisbalk naar rechts |
| `return-to-deck` — verlaat de wacht; pas na melding | `(350,700)` / 62 px | `(410,700)` | langs de kruisbalk naar links |
| dynamische spirit-spout cue — later visuele eventlaag, niet in achtergrond gebakken | center `(1070,320)`, visueel ca. `100 × 85` px | niet benaderbaar; alleen kijken/melden | horizon wordt via focusdialoog bekeken |

Focusopties zijn keuzes in hetzelfde dialoogpaneel, geen drie losse props: **horizon**, **water vóór de boeg**, **wind/zeilen**. Er komt geen quest-item, verrekijker of nieuwe draagbare uitrusting bij.

## Historische artreview v1 (brede vloer; niet langer leidend)

Meerdere generatie- en paint-over-iteraties zijn tijdens layout v1 op 1:1 vergeleken. Die brede vloer is door de romancontrole afgewezen. `assets/pequod-masthead-watch-candidate.png` en retouche v3 zijn historische v1-art; de actieve draft gebruikt nu `assets/pequod-masthead-watch-cross-trees.png`. Plan v2 staat in `previews/art-redesign/preproduction/pequod-masthead-watch-plan-v2.png`.

**Stijlreferentie:** naast `assets/pequod-deck.png` gelegd. De basis behoudt de gedempte blauwgrijze zee, warm hout, centrale mast en gepixelde schildertextuur.

- **v3:** horizon circa y=394 (≈84 px te laag); balk circa x=160–1215 en y=603–680, dus te breed en te hoog.
- **v4 (dichtstbij als basis):** mastcenterline circa x=683; horizon rond y=298–300 (≈10–12 px boven plan). De open balk eindigt rond y=696 en beslaat x≈275–1105; de return-standzone valt buiten de zichtbare vloer. Niet bruikbaar zonder retouche.
- **v5:** edit is ontspoord naar een verhoogd, omheind platform/crow’s-nest-achtige vorm; achterrand rond y=486, die de gereserveerde zeezone bedekt. Afwijzen.
- **v6:** breed, diep platform met bovenzijde vanaf ongeveer y=510; geen cross-tree binnen de geplande bounds. Afwijzen.
- **Retouche v2:** alleen de dwarsbalkzone van v4 is opnieuw opgebouwd; lucht, zee, mast en camera zijn behouden. De nieuwe houten bovenzijde is projectief gemapt op polygon `(360,630) → (1005,630) → (1040,738) → (330,738)` en de voorrand loopt vanaf y=738. 1:1-pixelchecks op de drie safe zones tonen houtpixels; start→report en start→return blijven binnen de polygon met minimaal 48 px respectievelijk 38 px randafstand. De standzones zijn dus geometrisch ondersteund door de retouche.
- **Open artpunten v2:** zichtbare horizontale planknaden zijn onderdeel van de composiet; twee buitenste tuiglijnen eindigen net buiten de achterhoeken (ongeveer x=307 en1074 op y≈630), en de horizon uit v4 blijft circa 10–12 px boven het doel y=310. Beoordeel of deze details acceptabel zijn; ze zijn niet gladgestreken om de retouche strikt tot de dwarsbalk te beperken.
- **QA-retouche v3 (voorlopige preview, niet geïntegreerd/goedgekeurd):** inspectie bevestigde dat alleen de twee buitenste wantlijnen abrupt stopten bij y≈630, zonder zichtbare doorloop/afhechting. In `previews/pequod-masthead-watch-retouched-v3.png` zijn die lijnen in dezelfde diagonaal buiten de cross-tree voortgezet tot de onderrand. De 840 gewijzigde pixels liggen buiten de walkable polygon; canvas, vloerart, hotspots en collision zijn ongewijzigd. De productieasset blijft v2 totdat de preview is beoordeeld.
- **v12 is ingetrokken:** ook de rustiger geschilderde versie behield een brede plankenvloer en bleef daardoor strijdig met de romanpassage hieronder; niet gebruiken als productie-art. De eerdere v1-coördinaten/standzones en de v3-retouche zijn historisch, niet leidend voor het nieuwe ontwerp.

In layout v1 werd collision bewust niet aangepast om de brede art passend te maken. Layout v2 heeft daarna een nieuwe, vooraf geteste smalle loopband en mast-solid gekregen die rechtstreeks de twee getekende sparren modelleren; er is geen correctie achteraf om een artmismatch te verbergen. De actieve draft gebruikt bestaande dialoog/flags/logboek en blijft los van de entry-flow. De actorpreview staat in `previews/pequod-masthead-watch-cross-trees-v2-actor-test.png`.

### Historische pre-art bereikbaarheidsscan v1 (brede polygon; vervangen door v2-test)

Een integer/pixel-point-in-polygon check plus 1.001 samples per rechte route is uitgevoerd vóór beeldgeneratie. De drie safe-standpunten liggen binnen de aangenomen convexepolygon. Minimum afstand tot polygonrand: start `(525,690)` 48 px; report `(790,690)` 48 px; return `(410,700)` 38 px. De rechte routes start→report en start→return blijven binnen de polygon, met respectievelijk 48 px en 38 px minimale randafstand; beide overschrijden dus de aangenomen near-radius van 22 px. De return-hotspotanchor `(350,700)` ligt ook in de polygon, maar op circa 9 px van de rand; de actor staat veilig op `(410,700)`, binnen de interactieradius van 62 px. Dit bevestigt bereikbaarheid binnen de **planvorm**. Op retouche v2 zijn de pixelkleur van elke safe-zone en de polygonvloer gecontroleerd; geen geometriewijziging nodig. De statische Ishmael-test op scale 0.72 zet de foot anchor op `(525,690)`, maar vervangt geen runtime-/alpha-bound- of occlusietest.

## Historisch plan v1 — Visuele landmarks en laagplan

| Landmark/laag | Planbounds of anker (px) | Doel / geometrie | Status |
|---|---:|---|---|
| Open horizon | y 285–340 | Rustige verre horizon; genoeg lege ruimte om later een spuit te tonen. | Aanname |
| Lucht | x 0–1365, y 0–335 | Bewolkte maar heldere tropische lucht; géén storm in deze eerste watch. | Aanname |
| Zeevlak | x 0–1365, y 320–610 | Gelaagde deining en zachte reflectie; geen walvis of spuit in de basisplaat. | Aanname |
| T'gallant cross-trees / enige grond | x 330–1040, y 630–738 | Breed, blootgesteld houten dwarsbeslag met touwverbindingen; vlak voor actor-foot anchors. | Aanname |
| Mainmast | center x 682, y 0–680 | Verticale mast eindigt in het dwarsbeslag; geen grote mastvoet die de looproute doorsnijdt. | Afgeleid van `pequod-deck` centerline x=683 (gemeten referentie) |
| Staand want | diagonalen van masttop naar x 80/1280, y 430–630 | Leesbare rigging, maar dun en achter de speler; geen extra loopvlak/collider. | Aanname |
| Ishmael anchor | `(525,690)` | Separate sprite, rug naar camera/horizon (`up`); nooit in de achtergrond schilderen. | Aanname |
| Focus/return hotspots | tabel hierboven | Gameplayankers liggen op de houten kruisbalk; niet op water, horizon of rigging. | Aanname |

## 4. Animatiecontract (later; ongeacht layout v2)

De achtergrond blijft statisch en bevat geen tekst, karakter, spuit, particle, glow of bewegende zeilen. De plan-coördinaten reserveren ruimte voor aparte, optionele lagen:

- **Water:** masker x 0–1365, y 325–610; later een subtiele, naadloze horizontale shimmer/drift. Houd horizon en mastreferentie stil; geen hele achtergrond scrollen.
- **Lucht/wind:** masker x 0–1365, y 0–330; later enkele transparante wolk-/haze-schaduwen die langzaam dwars bewegen. Wind-effect mag de rigging niet vervormen of de actor verbergen.
- **Licht:** zachte, zeer langzame reflectie-/cloud-shadow over het water, hoofdzakelijk in x 450–1250, y 330–590. Geen flikkering, harde spotlight of bewegende structurele schaduw die op een gameplaycue lijkt.
- **Spirit-spout (latere eventlaag):** afzonderlijke tijdelijke effectlaag rond center `(1070,320)`, start aan de horizon, fade-in/out; moet van de rustige wateranimatie te onderscheiden zijn. Niet in de basisachtergrond tekenen.
- **Statisch:** mast, cross-trees, ropes, speleranker en hotspots blijven pixelvast; hun bounds/collision mogen nooit meebewegen met ambience.

Deze effectzones zijn alleen een animatiecontract; de huidige runtime heeft de effecten nog niet geïmplementeerd.

## Historisch plan v1 — Collision, occlusie en reachability

- **Solid floor:** alleen de echte houten cross-tree/kruisbalk krijgt een loopvlak; dunne touwen en verre lijnen zijn geen solids.
- **Occlusion:** de mast-/cross-tree-voorrand kan Ishmaels benen bedekken, maar alleen via een smal foreground-masker op de voorste balk; rigginglijnen voor de horizon zijn decoratief en niet als groot masker gebruiken.
- **Hotspot clearance:** focus is direct bereikbaar vanaf spawn; report vereist één korte stap rechts; return vereist een korte stap links. Geen hotspots op dezelfde anchor/radius.
- **Geen route door obstakels:** de mastcenterline is boven de vloer of een klein bovenvloers voetstuk; hij mag de open balk niet in twee onbereikbare eilanden verdelen.
- **Pre-art check:** test start + collisioncirkel op de polygon; sample alle drie veilige standzones met actor radius; verifieer connectivity van start naar report en exit op een grid.

## Historische artbrief v1 (brede vloer; vervangen door twee sparren)

Vaste 1365 × 768 geschilderde adventure-pixel-artplaat; een hoog, open uitkijkpunt op een walvisvaarder in kalm, helder tropisch weer. Camera kijkt vanaf de t'gallant cross-trees over een weidse, lege oceaanhorizon. De houten dwarsbalk loopt over de onderste strook en is breed genoeg als enige veilige speelgrond; mainmast op x≈683; wanten leiden naar buiten en kaderen de lucht zonder het zeevlak te versperren. Horizon rond y≈310; open water tussen y≈330 en 610; rustig wolkendek boven. Gedempte blauwgrijze zee, zacht diffuus daglicht en volwassen melancholische sfeer.

**Uitsluitingen:** geen crow’s nest, geen personages, geen walvis/spuit, geen Ahab, geen bemanning, geen UI, geen letters/tekst, geen extra dekprops, geen storm, geen golven die de mast/route verbergen, geen geanimeerde glow of particles. Deze prompt moet de compositie volgen; de afbeelding is geen maatbron.

## Historisch besluitrecord v1

- **Planversie:** v1, vóór generatie.
- **Open aannames:** exacte cross-tree-vorm, zichtbare breedte van de houten balk, rigginglandmarks, zichtbare spritehoogte op de verhoogde plek.
- **Planoverlay:** `previews/art-redesign/preproduction/pequod-masthead-watch-plan.png`.
- **Acceptatie na generatie:** 1:1-vergelijking met overlay; meet offsets van horizon, mastcenterline en cross-tree-einden. Als het beeld de geplande loopgrond/ankers niet ondersteunt, kandidaat afwijzen of expliciet het plan herzien vóór JSON-geometry wordt aangepast.
