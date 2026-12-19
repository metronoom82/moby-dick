# THE PEQUOD — Game Bible

**Versie:** 0.1 · New Bedford-opening
**Bijgewerkt:** 19 december 2026
**Status:** route-draft is speelbaar van New Bedford via de Spouter Inn, de regenstraat naar de Chapel en de packet-overtocht naar Nantucket tot de Pequod; browser-QA voor scènegeometrie blijft open

Dit document is de vaste inhoudelijke en visuele richtlijn voor volgende iteraties. Het voorkomt dat een nieuwe art-pass, prompt of codewijziging ongemerkt de gekozen richting verandert. Het voorgestelde verhaal- en productiestappenplan staat in [`GAME_ROADMAP.md`](GAME_ROADMAP.md); de eerste-act-flow en het ontwerp voor vertakkingen/logboek staan in [`ACT_I_FLOW.md`](ACT_I_FLOW.md) en [`BRANCHES_AND_LOGBOOK.md`](BRANCHES_AND_LOGBOOK.md).

## 1. Kern van de game

Een volwassen, literaire 2D-avontuur over Ishmael, onderweg naar de Pequod. De speler **loopt door afgebakende vaste werelden** die als geschilderde achtergronden zijn opgebouwd. Ishmael heeft eigen wereldcoördinaten, diepte, botsingen, animatie en interacties; scèneovergangen en hotspots staan in JSON.

De stijl mag aan klassieke adventuregames doen denken, maar kopieert geen specifieke franchise. De presentatie gebruikt een vaste camera per scherm: geen 3D-wereld en geen scrollcamera. Ishmael blijft voorlopig de enige speelbare persoon. Peter Coffin en Queequeg zijn NPC’s in de Spouter Inn en in de korte reisroutes; Father Mapple verschijnt in de Chapel-scène.

### Kern-loop van de huidige opening

1. De proloog introduceert Ishmael en zijn bestemming.
2. De speler loopt door de New Bedford-straat en betreedt de Spouter Inn.
3. Ishmael vraagt Peter Coffin om een bed.
4. Ishmael ontmoet Queequeg in de slaapkamer; de band wordt in de ontbijtruimte gevestigd.

De nieuwe scènes zijn nog draft: controleer posities, schaal, collisions en hotspotbereik visueel voordat je ze als afgewerkt beschouwt.

## 2. Scope en vaste grenzen

### In scope

- De New Bedford-havenstraat.
- Ishmael als afzonderlijk bestuurbaar personage.
- Loopbare grond, botsingen en diepte-/occlusiesortering.
- De herbergdeur en de bestaande tekstinteractie.
- Een JSON-sidecar per achtergrond met pixelmetingen en speldata.
- De roman als herkenbare hoofdlijn met optionele, ontdekbare vertakkingen en mogelijke alternatieve eindes; exacte omvang en voorwaarden zijn nog open.
- Ishmael is voorlopig de enige speelbare persoon. Queequeg wordt een belangrijke canonieke NPC/companion; overige personages kunnen verhaal-/dialoogscènes hebben.
- Een klein Ishmael-logboek met entries is gekozen als eerste ondersteunende functie om te ontwerpen; v1 heeft nog geen hintsysteem en is niet geïmplementeerd.

### Niet toevoegen zonder expliciet overleg

- Nieuwe locaties buiten de nu afgesproken Act I-volgorde, zoals extra kamers, scènes of systemen die niet voor deze route nodig zijn.
- Nieuwe niet-canonieke personages, quests, inventaris, puzzels of vertakkingen buiten de goedgekeurde verhaalopzet.
- Een nieuwe engine of omschakeling naar 3D, point-and-click of scrollcamera.
- Inhoud in objecten (zoals de ton) die niet samen is afgesproken.
- Achtergrondanimaties die gebouwen, schepen of andere vaste delen mee laten bewegen.

De ton is in de straat-scène-data geregistreerd, maar heeft bewust nog geen actieve interactie of verzonnen inhoud. Voor Queequeg is een front-idle crop uit de aangeleverde sheet zichtbaar in de Inn-draft; de volledige sheet vraagt nog frame- en richting-QA.

## 3. Art direction — vaste stijlbrief

### Algemene indruk

Een ingetogen, geschilderde adventurewereld met zichtbare pixelstructuur. De sfeer is maritiem, historisch, melancholiek en literair; niet kinderlijk, arcadeachtig of komisch.

### Kleur en licht

- Gedempte leisteenblauwe, blauwgroene, houtbruine en grijze tonen.
- Warm amber licht alleen als gericht verhaalaccent: ramen, lantaarn en herbergdeur.
- Avondlicht blijft logisch en leesbaar; donkere delen mogen detail houden.
- Geen neonpalet, glanzende moderne effecten of willekeurige digitale ruis.

### Vorm en detail

- Leesbare silhouetten en bewuste detailclusters; kasseien, hout, touw en gevels hebben herkenbare materiaalstructuur.
- Pixeltextuur ondersteunt de schildering; geen generieke 8-bit- of arcade-esthetiek.
- Geen primitieve 3D-geometry als vervanging voor de geschilderde look.
- Behoud de brede establishing-shot-compositie: zicht op haven, schepen, straat en warme herberg als bestemming.

### Personage in de scène

- Ishmael is een aparte RGBA-sprite, niet in de achtergrond geschilderd.
- Zijn beeldschaal volgt de gemeten loopdiepte; zijn voeten zijn het grondanker.
- Hij wordt vóór of achter foreground props gerenderd via de occlusiepolygonen.
- Sprite en achtergrond moeten dezelfde gedempte, getextureerde pixeltaal delen. Vermijd een te gladde vectorlook of een sprite die eruitziet alsof hij uit een andere game komt.

## 4. Wereld- en achtergronddataconventie

De achtergrond-PNG bepaalt de compositie; het bijbehorende JSON-bestand is de bron van waarheid voor die scène.

### Coördinaten

- Oorsprong linksboven; `x` loopt naar rechts, `y` naar beneden.
- Coördinaten zijn pixels op de originele achtergrond, niet CSS- of schermpixels.
- Achtergrond en canvas van deze scène zijn **1365 × 768**.
- Als de achtergrond verandert, moeten hotspots, loopgebied, collisionvormen, occlusies en dieptemetingen opnieuw worden gecontroleerd.

### JSON bevat

- Achtergrondpad, afmetingen en cameratype.
- Loopbare polygonen.
- Spelerstart, snelheid, collisionmaat en diepteschaal.
- Object-ID’s, types, labels, ankers en interactietekst.
- Solide polygonen en foreground-occlusiepolygonen.
- Meetreferenties voor deur, ton en sprite.
- Toekomstige animatiedoelen met status; uitgeschakelde doelen zijn geen werkende effecten.

### Verplichte scene-layout- en schaaldata

Scene-JSON is de meetbare bron van waarheid, niet een gok op basis van hoe een plaatje eruitziet. Voor elke nieuwe vaste scène:

- Leg in `measurementReferences` de deuropening en andere schaalreferenties vast met beeldpixel-bounds.
- Definieer voor Ishmael en iedere NPC een scene-lokale voetankerpositie, zichtbare doelhoogte (`heightPx`) en renderlaag. Als een deur zichtbaar is, maak personages als uitgangspunt een stukje kleiner dan de deuropening; schaal per scène op basis van die gemeten verhouding, niet met één globale waarde.
- Beschrijf bruikbare of verhaalrelevante objecten met vaste pixelbounds, anker/hotspot, interactie en waar nodig een statusvoorwaarde. Vermeld ook items die alleen decor zijn zodat ze niet per ongeluk interactief worden.
- Beschrijf collision en occlusie per prop als polygonen op de definitieve achtergrond. Voor een personage achter een bar: teken het personage op de achterste actorlaag en laat de JSON de bar-voorgrondmasker/occlusiepolygon bepalen die het onderlichaam afdekt maar het bovenlichaam zichtbaar laat. Alleen de personagepositie verplaatsen is niet genoeg.
- Meet dit opnieuw zodra de achtergrond verandert en controleer het in de browserpreview. Gebruik geen afmetingen of posities die alleen uit een gegenereerde afbeelding zijn geraden.

Deze afspraak geldt voor de huidige Spouter Inn-correctie én voor de schaal, bruikbare items en lagen van alle volgende scènes.

### Huidige scène-maten

In `assets/new-bedford-street.json` staan de actuele waarden. De belangrijkste ijkpunten zijn:

- Deurkozijn: circa **48 px** hoog.
- Voorgrondton: circa **161 px** hoog.
- Zichtbare hoogte van het idle-frame van Ishmael in de sheet: **236 px**.
- Achterste sprite-doel: circa **40 px**.
- Voorste sprite-doel: circa **366 px**, ongeveer **2,27×** de tonhoogte; dit is één stap kleiner dan de eerdere proef.
- De dieptecurve behoudt een meetpunt op 70% diepte en laat Ishmael over de rest van de route geleidelijker krimpen.

Deze zijn de huidige proefwaarden, geen onaantastbare natuurwetten. Pas ze aan op basis van visuele controle, maar wijzig ze bewust en houd JSON, README en deze bible in overeenstemming.

## 5. Sprite-sheet conventie

De speelbare sheet en meetgegevens staan in:

- `assets/ishmael-source-sheet.png` — origineel aangeleverd bronbeeld.
- `assets/ishmael-sprite-sheet.png` — genormaliseerde transparante sheet.
- `assets/ishmael-spritesheet.json` — raster, frames, richtingen, frametiming en voetankers.

Huidige opbouw: 7 kolommen × 4 rijen, cellen 160 × 260; richtingen up, right, down, left; kolom 0 idle, kolommen 1–6 loop. Per frame is de alpha-bounding en voetlijn vastgelegd. Gebruik nearest-neighbour-rendering en houd de grondpositie vast tijdens animatie. Shift versnelt voorlopig dezelfde loopcyclus; er is nog geen aparte renanimatie.

Queequeg-draft staat in `assets/queequeg-sprite-sheet.png` met meet-/QA-data in `assets/queequeg-spritesheet.json`; de aangeleverde generatiebron is `assets/queequeg-sprite-sheet-candidate.png`. `tools/prepare_queequeg_sheet.py` maakt de genormaliseerde 576 × 512-sheet. De bron voldeed niet aan de 9 × 4- en richtingsspecificatie, dus het resultaat is expliciet een **draft met hergebruikte poses**, niet een afgetekende production animation. Ishmael blijft voorlopig de enige speelbare persoon; Queequeg wordt later als NPC gebruikt.

## 6. Besturing en interactie

- `WASD` of pijltjes: lopen.
- `Shift`: rennen.
- `E` of spatie: nabije objectinteractie.
- `Enter` of `Esc`: dialoog sluiten.

Alleen objecten met actieve interactiedata in de scène-JSON reageren. De straatdeur, Peter Coffin, trap, slaapkamer-hotspots en ontbijtinteracties hebben JSON-gedrag; scenery zonder actieve data blijft decoratief.

## 7. Productiewerkwijze voor Arena AI

1. **Begin met de kern-loop.** Vraag eerst of lopen, aankomen en de deurinteractie goed werken; stel extra polish uit.
2. **Zet losse feedback om in meetbare criteria.** Bijvoorbeeld: “bij de deur net kleiner dan het kozijn; vooraan ongeveer 2,3 tonhoogtes; behoud het huidige middelpunt van de dieptecurve.” Als een verhouding onverwacht grote gevolgen heeft, toon de berekening vóór je de hele scène verandert.
3. **Werk in kleine wijzigingen.** Verander per iteratie één hoofdvariabele: spritegrootte, curve, collider, achtergrondmeting of interactie.
4. **Laat de app zichzelf controleren.** Controleer syntax en JSON, laad de preview, loop de route, bots tegen randen, probeer de hotspot en controleer richting, voeten en diepte in alle relevante poses.
5. **Gebruik beeldfeedback.** Een screenshot, gemarkeerde bounding box of sprite-sheet is vaak duidelijker dan een lange beschrijving. Bewaar de resulterende pixelmetingen in JSON.
6. **Houd een korte overdracht bij.** Noteer wat gewijzigd is, wat getest is en wat bewust nog niet gebouwd is. Herhaal geen bekende mislukte aanpak.
7. **Gebruik parallelle agents alleen voor onafhankelijke taken.** Voor deze kleine scène delen art, meetdata en code dezelfde coördinaten; parallelle edits aan die bestanden vergroten eerder conflicten dan snelheid.

### Git-, test- en pushmomenten

- De Arena-werkruimte bewaart bestandswijzigingen automatisch; dat is iets anders dan een Git-commit.
- Maak vóór een grotere wijziging of nieuwe scène een lokale commit als terugkeerpunt.
- Na een afgerond onderdeel: controleer JavaScript-syntax, JSON, `git diff --check`, laad de browserpreview en loop de relevante route/interactie zelf door. Commit pas als de controles slagen en de gebruiker de uitkomst heeft gezien.
- Push naar de remote is een aparte stap. Vraag daar expliciet toestemming voor en push alleen naar de actieve branch.
- De assistent noemt een checkpoint als een risicovolle wijziging begint en na een werkend milestone. Er is geen proactieve melding buiten een actieve chat.

Werk uitsluitend binnen de Arena AI-werkomgeving voor deze game. Er is geen Claude-, ChatGPT-, andere betaalde AI-API of extra MCP-installatie nodig. Gebruik geen externe service of sleutel zonder expliciete toestemming.

## 8. Kwaliteitscontrole per wijziging

Een wijziging is pas klaar als:

- De kern-loop en bestaande besturing niet onbedoeld stuk zijn.
- JSON parseert en de achtergrond-/sprite-afmetingen overeenkomen.
- De walkable zone, collisions en hotspots op de zichtbare objecten liggen.
- De sprite op haar voetanker staat en bij diepte passend schaalt.
- De speler de deur kan bereiken en de dialoog slechts binnen bereik opent.
- De browserpreview en HTTP-assets laden.
- Bekende scopegrenzen behouden blijven.

Testresultaten gelden alleen voor de uitgevoerde omgeving; er worden geen performanceclaims op doelhardware gedaan.

## 9. Huidige implementatiestatus

- Tien vaste schermen: New Bedford-straat, drie Spouter Inn-schermen, de regenstraatroute naar de Chapel, de Chapel, de packet-overtocht, de Nantucket-kade, het aankomstdek en de ongekoppelde eerste-ochtend-draft.
- WASD-beweging over per JSON gedefinieerde loopgrond met polygonale collision.
- Vier richtingen voor Ishmael, idle- en loopframes, scene-lokale diepteschaal en foreground-occlusie.
- JSON-gestuurde interacties, vlaggen en overgangen tussen de huidige scènes.
- Peter Coffin verschijnt westwaarts gericht achter de bar via een idle-crop; Queequeg gebruikt voorlopig een front-idle crop uit de aangeleverde sheets.
- Geen inventory, save/load of hintsysteem; de Chapel, de Nantucket-kade en de packet-/straatroute zijn in de huidige speelbare draft opgenomen.
- Achtergrondanimaties zijn uitgeschakeld; losse lagen/maskers zouden daarvoor nodig zijn.

## 10. Bestanden

- `index.html` — proloog, canvas en dialooginterface.
- `style.css` — vaste 16:9-presentatie en ingetogen interface.
- `game.js` — input, speler, botsingen, diepte, spriteframes en JSON-gestuurde interactie.
- `assets/new-bedford-street.png` + `assets/new-bedford-street.json` — straatachtergrond en scene-data.
- `assets/spouter-inn-common-room.png` + `.json`, `assets/spouter-inn-bedroom.png` + `.json`, `assets/spouter-inn-breakfast-room.png` + `.json` — drie Inn-schermen en hun sidecar-data.
- `assets/new-bedford-chapel-walk.png` + `.json` en `assets/nantucket-packet-passage.png` + `.json` — de twee route-tussenscènes.
- `assets/whalemans-chapel.png` + `.json`, `assets/nantucket-harbor.png` + `.json` en `assets/pequod-deck.png` + `.json` — Chapel, Nantucket en aankomstdek.
- `assets/ishmael-source-sheet.png`, `assets/ishmael-sprite-sheet.png` + `assets/ishmael-spritesheet.json` — personagebron, runtime-sheet en framematen.
- `assets/peter-coffin-source-sheet.png`, `assets/queequeg-source-sheet.png` en de twee `*-idle-front.png` crops — aangeleverde bron-sheets en tijdelijke NPC-renderassets.
- `previews/ishmael-in-new-bedford.png` — statische visuele schaalreferentie; geen vervanging voor de speelbare browserpreview.
