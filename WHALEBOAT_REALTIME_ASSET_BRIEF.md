# Walvisjacht — historisch realtime assetbrief

> **Current scope supersedes this brief:** the user wants the game in real-time 2D using the established SVGA-style art direction, not 3D character models/assets. Retain this file only as a record of prior candidate work and source notes. Do not use its 3D rig/model plans, five-visible composition, or world-unit assumptions as the current visual target. Follow `ART_PREPRODUCTION_SKILL.md` and the user-confirmed 2D true-POV contract before new art.

**Historical status:** the old 3D-oriented brief and its generated batches were candidate work, not production approval.

## Doel en runtime

Vervang de zichtbare tijdelijke demofiguren in de zelfstandige Godot 4.8-walvisjacht uiteindelijk door leesbare, rigged 3D-personages die in realtime bewegen. Gegenereerde PNG’s zijn uitsluitend **visuele conceptkandidaten** voor de 3D-vormgeving; geen runtime-sprites, rig, animatie, maatbron of productieasset. De modellen, rigs en animatieclips moeten afzonderlijk worden gemaakt en vervolgens in Godot worden getest.

## Leidende afspraken en bronrollen

1. **Vaste scope:** realtime besturing geldt alleen voor de walvisjacht; de adventure blijft point-and-click.
2. **Vaste bemanning:** precies vijf zichtbare bemanningsleden: Starbuck, Queequeg en drie naamloze roeiers. Ishmael is de onzichtbare speler/camera; geen extra voorgrond-avatar of -hoofd.
3. **Fasegebonden rollen:** vóór een geslaagde dart stuurt Starbuck vanaf achterin en roeit Queequeg aan de voorste riem. Alleen na een geslaagde dart én wanneer de walvis wegtrekt wisselen Starbuck en Queequeg van plaats. Een art-/faseknop mag die gameplaygebeurtenis niet veinzen.
4. **`previews/whaleboat-concept-close.png`** — bevroren compositiereferentie, exact 1376×768. Niet resamplen, niet als 3D-maatvoering of crewbron gebruiken.
5. **`previews/whaleboat-lookdev-batch-1.png`** — alleen stijlreferentie voor handgeschilderde, gedempte maritieme materialen en gecontroleerde pixel-/penseelstructuur. Niet kopiëren voor compositie, subjectvorm, aantal bemanningsleden of geometrie.
6. **`WHALEBOAT_GAME_LOOP_DRAFT.md`** en **`previews/whaleboat-firstperson-mapping-draft.md`** — bron voor runtimecamera, rolverdeling en scope. Tijdelijke actorankers blijven AANGENOMEN; geen pixel-naar-world-schaal afleiden.
7. De exacte walvisidentiteit/-soort en onbevestigde details van gezichten, kleding, wapens en fysieke maten blijven open. Concepten mogen die niet als feiten vastleggen.

De referentiebeelden krijgen elk één taak. De compositiereferentie wordt niet als technische blauwdruk aan een karakterbeeldprompt meegegeven. De stijlreferentie wordt uitsluitend voor stijl genoemd.

## Eerste beeldbatch: afzonderlijke karakterconcepten

Elk beeld is één zelfstandig, volledig zichtbaar karakterconcept op een eenvoudige effen, ondoorzichtige achtergrond. Portretoriëntatie, neutrale driekwart-achteraanzicht/A-pose en ruimte rond hoofd, handen en voeten ondersteunen de latere 3D-modellering. Geen meerdere aanzichten, raster, contact sheet, sprite sheet of scènecompositie. Geen tekst, logo, UI, boot, walvis, water, extra mens of ingebakken wapen.

| ID / prompt-ID | Onderwerp en harde inhoudseisen | Doelpad | Referenties en rol | Alpha | Status |
|---|---|---|---|---|---|
| WB-CHR-SB-01 | Eén volwassen Starbuck-concept, slanke/ingetogen headsman, volledig lichaam van achteren in driekwart, neutrale A-pose. Geen gezicht nodig; geen extra canonieke details verzinnen. | `previews/whaleboat-realtime-art/candidates/crew/starbuck-back-v01.png` | Look-devbeeld: stijl uitsluitend. Starbuck/headsman-rol: projecttekst, geen afbeeldingsbewijs voor exacte kleding. | Niet vereist; effen ondoorzichtige achtergrond | `needs_correction` |
| WB-CHR-Q-01 | Eén volledig Queequeg-concept, harpooneer, achteraanzicht in driekwart, neutrale A-pose. Geen wapen in de hand. Geen niet-onderbouwde culturele/ceremoniële details toevoegen; markeringen of tatoeages blijven kandidaatinterpretatie. | `previews/whaleboat-realtime-art/candidates/crew/queequeg-back-v01.png` | Look-devbeeld: stijl uitsluitend. Rol: projecttekst. Geen bestaande sprite als automatisch goedgekeurde subjectreferentie. | Niet vereist; effen ondoorzichtige achtergrond | `needs_correction` |
| WB-CHR-U1-01 | Eén volledig zichtbare, naamloze roeier; neutrale werkhouding/A-pose. Geen naam, verhaalidentiteit, unieke canonieke kenmerken of wapen. | `previews/whaleboat-realtime-art/candidates/crew/unnamed-rower-01-v01.png` | Look-devbeeld: stijl uitsluitend. Geen subjectreferentie. | Niet vereist; effen ondoorzichtige achtergrond | `needs_correction` |
| WB-CHR-U2-01 | Eén volledig zichtbare, naamloze roeier; afzonderlijk karakterkandidaat, subtiel ander leesbaar silhouet dan U1 zonder nieuwe identiteit te claimen. | `previews/whaleboat-realtime-art/candidates/crew/unnamed-rower-02-v01.png` | Look-devbeeld: stijl uitsluitend. Geen subjectreferentie. | Niet vereist; effen ondoorzichtige achtergrond | `needs_correction` |
| WB-CHR-U3-01 | Eén volledig zichtbare, naamloze roeier; afzonderlijk karakterkandidaat, subtiel ander leesbaar silhouet dan U1/U2 zonder nieuwe identiteit te claimen. | `previews/whaleboat-realtime-art/candidates/crew/unnamed-rower-03-v01.png` | Look-devbeeld: stijl uitsluitend. Geen subjectreferentie. | Niet vereist; effen ondoorzichtige achtergrond | `needs_correction` |

### Batch 1 — opgeslagen pixels en eerste visuele controle

Alle vijf gekozen bestanden bestaan, zijn leesbare PNG’s en bevatten elk één figuur op een volledig ondoorzichtige achtergrond; alpha was niet vereist. De gegenereerde afmetingen verschillen en zijn niet stilzwijgend naar elkaar of naar 1376×768 omgezet. Werkelijke bytegrootte en SHA-256 staan in `previews/whaleboat-realtime-art/manifest.json`.

| Kandidaat | Afmetingen | Eerste reviewbevinding | Status |
|---|---:|---|---|
| Starbuck | 1024×1536 | Volledige figuur, maar armen hangen omlaag in plaats van de gevraagde neutrale A-pose; detailstijl is realistischer dan de beoogde gecontroleerde penseel/pixellook. | `needs_correction` |
| Queequeg | 1776×2368 | Volledige figuur, maar armen omlaag; kap/utility-accessoires kunnen modern ogen en moeten historisch/stijlmatig worden herzien. | `needs_correction` |
| Naamloze roeier 1 | 1776×2368 | Volledige figuur, armen omlaag; silhouet onderscheidt zich nog onvoldoende van andere kandidaten. | `needs_correction` |
| Naamloze roeier 2 | 1344×1792 | Volledige figuur, maar dit is een T-pose in plaats van de gevraagde A-pose. | `needs_correction` |
| Naamloze roeier 3 | 1120×2240 | Volledige figuur, armen omlaag; onderscheid en stijl vragen nog review. | `needs_correction` |

De keuze uit twee generatoropties per bestand is **geen productiegoedkeuring**. De beelden blijven als aparte conceptreferenties bewaard; ze zijn niet naar `assets/` gekopieerd en niet aan runtime gekoppeld. Deze eerste batch voldoet nog niet aan de eigen pose-/stijlbrief en geldt dus niet als definitieve 3D-modelreferentie.

### Correctieronde v02

Voor elk personage is een nieuwe afzonderlijke v02-kandidaat gegenereerd; v01 is ongewijzigd behouden. De harde pose is aangescherpt: volledige figuur, voeten zichtbaar, heupbreedte stand, armen los van de romp in een zachte A-pose (ongeveer 30–40° omlaag vanaf horizontaal), ellebogen licht gebogen, handen leeg; nadrukkelijk geen T-pose en geen armen langs de zij. De prompts sloten moderne ritsen, hoodies, synthetische outdoor-uitrusting, cargobanden en wandelschoenen uit. Voor de drie roeiers zijn verschillende gewone kleding-silhouetten gevraagd, maar nadrukkelijk geen namen, persoonlijkheden of canonieke identiteit. De v02-uitvoer blijft conceptart.

| Kandidaat | Afmetingen | Eerste visuele controle | Status |
|---|---:|---|---|
| Starbuck v02 | 848×1264 | Volledig figuur, handen en voeten zichtbaar, rustige A-achtige pose; kleding blijft een kandidaatkeuze. | `candidate_reviewed` |
| Queequeg v02 | 768×1376 | Volledig figuur, armen vrij van romp; hoek toont meer zij-/driekwartprofiel dan recht van achteren. Geen definitieve tattoo- of kledingbron. | `candidate_reviewed` |
| Naamloze roeier 1 v02 | 1776×2368 | Volledig figuur, handen en voeten zichtbaar, A-achtige pose; identiteit/stoel blijven open. | `candidate_reviewed` |
| Naamloze roeier 2 v02 | 1120×2240 | Volledig figuur en A-achtige pose; pixelstructuur is sterker dan bij andere figuren, dus stijlconsistentie blijft open. | `candidate_reviewed` |
| Naamloze roeier 3 v02 | 1120×2240 | Volledig figuur, leesbare lange-jas-silhouet; kleding blijft tijdelijk. | `candidate_reviewed` |

SHA-256 en bytegroottes staan in het manifest. `candidate_reviewed` betekent alleen dat de PNG’s als concept zijn gecontroleerd; geen model/rig is gemaakt en geen kandidaat is vrijgegeven voor productie.

**Gezamenlijke visuele taal:** historische maritieme werkuitrusting zonder ongefundeerde details; gedempte leisteenblauwe, blauwgroene, houtbruine en verweerd-grijze kleuren; matte, geschilderde oppervlaktes; grote leesbare vormen. Het look-devbeeld stuurt alleen deze stijl. Karakters blijven afzonderlijk en herkenbaar als vijf mensen; de drie roeiers blijven naamloos.

## Zelfstandige promptcontracten

Per ID is één aparte generatie uitgevoerd. Onderstaande promptcontracten documenteren de zelfstandige opdracht; de daadwerkelijke onderwerpen en exacte paden staan in de inventaris en in het manifest.

> Maak precies één zelfstandig PNG-conceptbeeld voor een later met de hand te modelleren en riggen realtime 3D-personage in een historische walvisjachtgame. Dit is een conceptkandidaat, geen sprite, geen 3D-model, geen animatie en geen productie-goedkeuring.
>
> **Onderwerp:** [exact onderwerp uit de inventaris]. Toon één persoon van hoofd tot voeten, neutraal staand in een rustige A-pose, gezien van driekwart achteren. Houd handen, kledingranden en silhouet vrij en volledig in beeld; geen voorwerp in de handen.
>
> **Visuele stijl:** gedempte maritieme kleuren, handgeschilderde matte materialen en beheerste pixel-/penseelstructuur. Gebruik de meegeleverde referentie uitsluitend voor stijl; kopieer niet de compositie, personages, objecten, anatomie of exacte details ervan.
>
> **Achtergrond en uitvoer:** eenvoudige effen warmgrijze achtergrond, volledig ondoorzichtig; één figuur centraal met veilige marge; geen alpha nodig. PNG. Sla exact op als `[doelpad]`.
>
> **Vermijd:** tweede persoon, extra crew, boot, walvis, water, achtergrondscène, wapen, tekst, logo, UI, watermerk, afgesneden voeten/hoofd/handen, collage, raster, contact sheet, sprite sheet of meerdere aanzichten in één beeld.
>
> **Onzekerheden:** behandel uiterlijk/kledingdetails die niet in de bron zijn bevestigd als vrije, tijdelijke kandidaatkeuzes; voeg geen canonieke identiteit, precieze maat, cultureel symbool of productdetail toe. De compositiereferentie is geen maat- of modelbron.
>
> Lever één beeld op. Dit resultaat is `generated_unreviewed` totdat het bestand en de pixels gecontroleerd zijn; geen goedkeuring of productieclaim.

## Eerste realtime-rigprototype — uitsluitend Godot-look-dev

Er staat nu een eerste technische rig-blockout in `godot/whaleboat-graybox.gd`, zichtbaar wanneer `godot/whaleboat-art-preview.tscn` als aparte Godot-scène wordt gestart (`godot --path . res://godot/whaleboat-art-preview.tscn`). Het art-look-dev pad bouwt voor elk van de vijf zichtbare crew een eigen `Skeleton3D` met 17 botten en bot-bevestigde meshsegmenten. De torso is nu een op maat opgebouwde, getaperde facettenmesh met vertexkleur/textuur, naden en manchetten; Queequeg krijgt een contrasterend canvas-rugstuk volgens de v02-stijlreferentie. Dit vervangt de identieke gladde cilinderromp; details blijven look-dev, geen nieuwe canonieke identiteit voor de drie naamloze roeiers. W/S stuurt de roeiarm-/rompbeweging; de bestaande worpcue animeert Queequegs arm. De rolwissel en HuntFlow blijven de bestaande logica volgen.

Dit is **geen afgewerkt of geskin-weighted personagemodel**: het zijn voorlopige, capsule-/boxgebaseerde 3D-vormen met botten. De v02-PNG’s dienen niet als sprites of texturen en zijn niet rechtstreeks in runtime gezet. De gewone adventure-route, exits en systemen zijn niet aangepast. De afzonderlijke 3D-huntgraybox blijft speelbaar; het art-look-dev pad is bedoeld om het nieuwe skelet en de beweging technisch te toetsen. Headless validatie is geslaagd, maar een visuele Godot-speeltest is nog open.

## Volgende productiestap na review — geen AI-PNG als eindpersonage

Na afzonderlijke review/goedkeuring van de v02-conceptrichting:

1. Vervang de tijdelijke segmentvormen door vijf losse, handgemaakte 3D-figuren; houd de drie roeiers naamloos. Gebruik waar technisch passend een gedeeld/retargetbaar humanoid-rig, maar valideer elk model individueel.
2. Maak bewerkbare bronmodellen en Godot 4.8-imports (`.blend` en `.glb`, volgens het bestaande voorstel); leg botnamen, schaalbasis en animatieclips vast. Geen dimensie wordt uit het 1376×768-beeld afgeleid.
3. Maak uitsluitend de bij de bestaande HuntFlow en rollen passende clips: rust/ademhaling, roeien, Starbuck sturen, Queequeg van voorste riem naar worp en terug, brace/lijnhandeling en de post-hit plaatswissel. Voeg geen nieuwe actie of gameplayregel toe.
4. Integreer als visuele vervanging van de tijdelijke figuren in de zelfstandige Godot-hunt-scène. Houd camera, input, collision, occlusion en interactiedoelen gescheiden. Adventure-scenes, route en exits blijven onaangeroerd.
5. Valideer vijf zichtbare personages, geen Ishmael-avatar, fasevolgorde, crew-overlap, animatiecontinuïteit, hit/miss en reset in de echte Godot-runtime. Headless-smoketests of browserpreview gelden niet als visuele speelgoedkeuring.

## Review, herkomst en acceptatie

Per resultaat zijn prompt-ID/-versie, gebruikte referenties en hun rol, exact doelpad, werkelijk formaat/afmetingen, alpha-status, bestandsgrootte, SHA-256, visuele bevindingen en open onzekerheden opgenomen in `previews/whaleboat-realtime-art/manifest.json`. V01 blijft `needs_correction`; v02 staat op `candidate_reviewed`, uitsluitend als losse conceptbeelden. Overschrijf nooit stilzwijgend; een nieuwe poging krijgt een nieuw versienummer of expliciete correctiestatus. Beelden blijven in `previews/.../candidates/`; niets gaat naar `assets/` of runtime totdat een kandidaat expliciet is goedgekeurd en de daaruit gebouwde rig/model afzonderlijk in Godot is gecontroleerd.

## Beslissing en volgende animatiepass

De gebruiker bevestigt: volg de bestaande game-artstijl en het boek; v02-personagebeelden mogen als voorbeelden/referenties worden gebruikt, maar blijven geen maatbewijs of productie-assets. Ik mag de gekozen stijl toepassen zonder tussentijdse goedkeuring per kleine technische stap. De gewenste eerstvolgende prioriteit is animatie.

Daarom is de rig-blockoutanimatie nu uitgebreid zonder nieuwe gameplayregels: de geslaagde-dart-stationswissel houdt de stuurriem zichtbaar en wijst hem van Starbuck naar Queequeg; de voorste riem wordt van Queequeg naar Starbuck herverdeeld. De roeicyclus leest nu de fase/rolstatus en beweegt armen, romp, bovenbenen, schenen, voeten en riemen; in rust hebben de vijf figuren subtiele adem-/kijkbeweging. Queequegs harpoenworp heeft een wind-up, releasebeat, follow-through en recovery, met de visuele harpoen pas bij het loslaatmoment. Dit blijft tijdelijke bone-attached mesh-blockout, geen skin-weighted productie-rig. De rolwijziging blijft gekoppeld aan de bestaande succesvolle hit/Tow-overgang; misser en retry geven geen plaatswissel.

## Geautomatiseerde QA-snapshot

De volledige suite is uitvoerbaar met `./tools/run-whaleboat-qa.sh`; de wrapper is zelf gecontroleerd en de run is geslaagd. De Godot-look-dev is ook opnieuw naar GLB geëxporteerd (`tools/export-whaleboat-art-preview.gd`) en de Three.js-viewer is met Vite gebouwd; browserplaytest draait als previewserver op poort 4190, toont al vóór de startknop een automatische roeicyclus, start ook via de eerste W/S/A/D- of schermknopinvoer en toont alleen 3D in deze speeltest (de statische 2D-keyframekeuze is verwijderd). Pointer Capture is verwijderd na de gemelde `InvalidStateError`; drag-look en knop-loslaten werken via window-events. Godot 4.8 headless-resultaten op de huidige werkboom:

| Test | Resultaat |
|---|---|
| Whaleboat AI/timing | Geslaagd; 1000 seeded timingtrajecten |
| Graybox/camera/collision-layers | Geslaagd |
| HuntFlow/gameplay | Geslaagd; inputs, hit/miss, Tow, outcomes en reset |
| Art-look-dev rigs | Geslaagd; vijf Skeleton3D-rigs, armen/benen/romp/riemen, worp-keyframes, stationwissel en visuele release-timing |
| Outcome/telegraphs | Geslaagd; zes uitkomsten en voorwaarschuwingen |
| Route-integratie | Geslaagd; handoff, return en retry |
| SVGA 2D staging-prototype | Geslaagd; vijf figuren en station-/hitregels |
| 1000-case stress | Geslaagd |
| Browser-playtest `node --check` | Geslaagd |
| `node --test tests/*.test.js` | 15/15 geslaagd, inclusief browserbedieningstest |
| Vite `npm run build` | Geslaagd |
| `git diff --check` | Schoon |

Dit bevestigt code-/regelcontracten en headless-sceneconstructie, niet de visuele kwaliteit, echte toetsenbord-/muis-playtest, modelanatomie, rig-deformatie of productiegeschiktheid.

## Beslissing voor deze stap

De brief en manifest bevatten twee vijf-personen-batches. V01 is bewaard als `needs_correction`; de v02-afbeeldingen zijn als conceptueel `candidate_reviewed` geregistreerd, niet als productie-art. Daarnaast is een aparte, voorlopige `Skeleton3D`-look-devimplementatie gemaakt en headless getest; de PNG’s zijn niet in runtime gebruikt. De adventure-route/gameplay bleef onaangeroerd.

## Besluit na diagnose: realtime jacht omgezet naar native 2D

Na akkoord op de diagnostische bevindingen is een afzonderlijke, rechtstreeks startbare native 2D-look-devproef toegevoegd in `godot/whaleboat-svga-2d-prototype.tscn`. De scene root is `Node2D`; runtime-opbouw gebruikt `Sprite2D`, `Area2D` en `CollisionShape2D`, zonder 3D-nodes. De blijvende routebeperking is gerespecteerd: `godot/whaleboat-route-bridge.gd` en de bestaande route-JSON wijzen nog steeds naar `godot/whaleboat-graybox.tscn`; adventure-scenes, exits en point-and-click-flow zijn niet gewijzigd.

De scene gebruikt de bestaande geverfde sloep/oceaancompositie als `Sprite2D`-plaat, bestaande fase-keyframes, de bestaande Queequeg-spritesheet en losse Starbuck-/roeier-/walvisbeeldkandidaten. De vijf crewbeelden zijn afzonderlijke `Sprite2D`-nodes. Het geschilderde beeld en de sprites bewegen op het 2D-canvas bij W/S en A/D; de walvis volgt de bestaande afstandssimulatie. De whale-collider is een expliciete screen-space `RectangleShape2D`, los van de spritepixels en de aim guide. De bestaande `HuntFlow`-tick levert de scene-update; er is geen aparte `_process()` in de 2D-presentatiescript.

De nieuwe AI-gegenereerde sprites zijn als conceptkandidaten bewaard en in `previews/whaleboat-realtime-art/manifest.json` geregistreerd; alpha-derivaten zijn uitsluitend voor deze look-devruntime gebruikt. Ze zijn geen expliciet goedgekeurde productie-assets, geen bewijs van historische juistheid of maatvoering en leveren geen collisionmetingen. De browserpreview is een visuele/bedieningsproxy, geen Godot-runtime-review.

Naar aanleiding van reviewfeedback is een meetbare 2D-presentatiebenchmark ingevoerd. De vijf sprites worden genormaliseerd op 260 schermpixels bij referentiediepte, met de perspectieffactor gekalibreerd op de zichtbare bootstations (y=550 voor de voorste doft tot y=690 achterin). De Godot-smoke meet de werkelijke `Sprite2D`-bounds tegen de 368 px hoge screen-space span van de geschilderde bootreferentie (boegkam rond y=400 tot onderrand y=768): Starbuck 301,6 px/82,0%, Queequeg 150,8 px/41,0%, roeier 1 188,5 px/51,2%, roeier 2 220,8 px/60,0% en roeier 3 253,1 px/68,8%. De test faalt buiten 40–83% van die referentiespan en houdt ook de vijf ankers synchroon tussen Godot en browser. De posities zijn nu gespreid over de zichtbare bootvloer, met Queequeg aan de voorste doft, de drie roeiers in verspringende bakboord/stuurboord-plaatsen en Starbuck achterin. Dit is uitsluitend een beeldcompositie-/schermpixelmeting; er wordt geen pixel-naar-wereldmaat of fysieke maatvoering afgeleid. De browserpreview gebruikt dezelfde 260 px-normalisatie, ankers en dieptefactor.

Validatie: `tests/godot-whaleboat-svga-2d-prototype-smoke.gd`, de route-integratiesmoketest (die verifieert dat de route op de bestaande 3D-graybox blijft), en de volledige `tools/run-whaleboat-qa.sh` inclusief Godot- en Node-tests zijn geslaagd. De native 2D-proef is headless gevalideerd; handmatige visuele Godot-runtime-review blijft open.
