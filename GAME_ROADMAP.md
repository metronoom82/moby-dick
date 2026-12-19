# The Pequod — ontwikkelplan

**Status:** de speelbare route loopt van New Bedford via Nantucket en het Pequod-dek tot aan een eerste walvismelding. Die compacte zeebrug bevat Elijah, vertrek op kerstdag, Ahabs eerste verschijning en de Quarter-Deck-toespraak; de sloepgameplay wacht op het gameplayvoorstel van de gebruiker. `pequod-first-morning` en de masttopwacht blijven losse drafts buiten de route. Loopvlakken en hotspots van de bestaande route blijven browser-QA-onderwerpen. Een klein logboek met entries (zonder hints in v1) is geïmplementeerd; Ishmael blijft voorlopig de enige speelbare persoon en Queequeg een belangrijke NPC.
**Richting:** volwassen 2D/2.5D adventure naar Melville, met vaste geschilderde schermen en Ishmael als hoofdpersonage.
**Belangrijk:** aantal/voorwaarden van vertakkingen en eindes zijn nog open. Bouw nieuwe scènes/systemen pas na akkoord op de betreffende fase.

## 1. Wat voor game maken we?

Een verhaalgedreven adventure waarin de speler de wereld verkent, mensen leert kennen, details onderzoekt en keuzes maakt onder toenemende spanning. De besturing mag direct en actiegericht voelen, maar het spel wordt geen arcade-walvisschieter of loot-RPG.

### Voorgestelde kern-loop

1. **Oriënteer:** bekijk de scène en het directe doel.
2. **Onderzoek:** loop naar relevante plekken, inspecteer objecten en praat met aanwezige personages.
3. **Verbind:** gebruik informatie, een passend voorwerp of een keuze om de situatie te begrijpen.
4. **Handel:** voer een taak uit of kies een houding.
5. **Gevolg:** tekst, relatie, scène of gevaar verandert; de logboeknotities bewaren belangrijke aanwijzingen.

Niet elke scène hoeft alle vijf stappen te gebruiken. Korte overgangen blijven kort; puzzels mogen niet kunstmatig worden toegevoegd.

## 2. Verhaalboog van begin tot einde — voorstel

De eerste-act-scènekaarten staan in [`ACT_I_FLOW.md`](ACT_I_FLOW.md); het voorstel voor vertakkingen en logboek staat in [`BRANCHES_AND_LOGBOOK.md`](BRANCHES_AND_LOGBOOK.md). De drie Spouter Inn-schermen zijn een speelbare draft; logboek v1 is nu geïmplementeerd en latere scheepsscènes zijn nog niet gebouwd.

De roman blijft de herkenbare hoofdlijn. Goed zoeken en gemaakte keuzes mogen optionele scènes en mogelijk alternatieve eindes openen. De hoofdroute blijft speelbaar als de speler zulke ontdekkingen mist. Ishmael is voorlopig de enige speelbare persoon; Queequeg en andere romanpersonages kunnen belangrijke NPC’s en scènepartners zijn.

### Deel I — Aan land: verlangen naar zee

1. **New Bedford, havenstraat** — huidige speelbare scène: Ishmael loopt naar de Spouter Inn.
2. **Spouter Inn** — aankomst, eerste ontmoeting met Queequeg en het ontstaan van hun vertrouwen.
3. **Regenstraat en Whaleman’s Chapel** — Ishmael en Queequeg lopen naar de Chapel; Father Mapple’s preek over Jona is de thematische waarschuwing vóór de reis.
4. **Packet naar Nantucket en de Pequod** — de maandagse overtocht vormt een korte tussenscène; op de Nantucket-kade kiest Ishmael tussen drie walvisvaarders.

### Deel II — Het schip en de kapitein

5. **Aan boord vóór vertrek** — verkenning van dek, bemanning, vertrekken en dagelijkse taken.
6. **Ahab verschijnt** — de kapitein onthult zijn obsessie met Moby Dick; de doubloon wordt een zichtbaar teken van die jacht.
7. **Eerste wacht** — de speler leert uitkijk, dekwerk en de rolverdeling zonder uitgebreide tutorialmenu’s.

### Deel III — De lange overtocht

8. **Leven op zee** — terugkerende, compacte dek- en kajuitscènes; relaties met Queequeg, Starbuck, Stubb, Flask en Pip.
9. **Andere schepen** — kies enkele betekenisvolle ontmoetingen uit het boek; elke ontmoeting moet informatie, thematiek of spanning toevoegen.
10. **De jacht wordt persoonlijk** — Fedallahs voorspellingen en Ahabs keuzes veranderen de sfeer en de risico’s aan boord.
11. **Breuklijnen in de bemanning** — Starbuck verzet zich tegen Ahabs koers; Pip en Queequeg krijgen hun dramatische momenten.

### Deel IV — De achtervolging

12. **Voorbereiding op de jacht** — koers, uitkijk, bemanningsrollen en materieel moeten op elkaar aansluiten.
13. **De drie dagen** — drie duidelijk verschillende achtervolgingsscènes. Spanning komt uit keuzes, timing en samenwerking; geen repetitieve gezondheidsbalk-baasgevechten.
14. **De Pequod gaat ten onder** — de uitkomst van de jacht en de vernietiging van het schip.

### Deel V — Overleven en getuigen

15. **De kist op zee** — Ishmael overleeft op Queequegs kist; stilte na de ramp.
16. **De Rachel** — het schip redt Ishmael; de roman sluit met de overlevende verteller.

**Omvang is nog open.** Bovenstaande is een scènekaart, geen verplicht aantal levels. Sommige scènes kunnen korte varianten van dezelfde locatie zijn; andere kunnen samengevoegd worden als playtests het tempo te traag vinden.

## 3. Gamification die bij het verhaal past

De mechanics voor de volgende zeereisfase staan als voorstel in [`ACT_II_GAMEPLAY_MECHANICS.md`](ACT_II_GAMEPLAY_MECHANICS.md). Ze vragen geen art in deze stap.

### Eerste gameplay-ondersteuning — logboek v1 geïmplementeerd

- **Klein Ishmael-logboek:** open met J of de Logboek-knop; hoofdgebeurtenissen en optionele observaties worden als korte entries vastgelegd. Entries en routeflags blijven in de browser bewaard. V1 bevat geen hintsysteem en is geen questtracker.

### Overige voorstellen — pas uitwerken na de kern-loop

- **Lichte, contextuele inventaris:** alleen voorwerpen die logisch in de scène thuishoren; geen lange lootlijst.
- **Relatie-/vertrouwensvlaggen:** een klein aantal verborgen of tekstueel zichtbare gevolgen voor gesprekken en samenwerking; geen puntenwinkel.
- **Wacht- en bemanningstaken:** op zee kan één scène een heldere taak geven, bijvoorbeeld uitkijk houden of een voorbereidingskeuze maken.
- **Tijd/druk alleen waar dramatisch zinvol:** geen constante honger-, dorst- of stamina-meter.
- **Vertakkingen met karaktergevolg:** keuzes veranderen relaties, informatie en soms een scène-uitkomst; vertakkingen mogen terugkomen op de hoofdlijn. Of er alternatieve eindes zijn blijft een aparte beslissing.
- **Andere personages:** Queequeg wordt een canonieke NPC/companion die voor Act I ontwikkeld moet worden. Andere bestaande personages kunnen eigen scènes krijgen; Ishmael blijft voorlopig de enige bestuurbare figuur.

### Bewust vermijden

- XP, levels, willekeurige buit en algemene “kill zoveel walvissen”-doelen.
- Dead-end puzzels, pixel-hunting en combinaties zonder aanwijzing.
- Een meter voor elke emotie of scheepsfunctie.
- Walvisjacht als gewone shooter-loop.
- Nieuwe, niet-canonieke personages of niet-goedgekeurde vertakkingen.

## 4. Balansrichtlijnen — eerste hypotheses

Deze waarden moeten met spelers getest worden; het zijn startpunten, geen harde beloftes.

- Elke scène heeft **één duidelijk hoofddoel** en bij voorkeur hoogstens één verplichte puzzel.
- Een korte overgangsscène duurt ongeveer **2–5 minuten**; een onderzoeksscène ongeveer **5–12 minuten**.
- Per scène zijn er doorgaans **2–4 betekenisvolle hotspots**; decor mag extra beschrijfbaar zijn, maar hoeft niet allemaal verplicht.
- Optionele details verrijken het verhaal, maar blokkeren de uitgang niet.
- In v1 moet scène-inrichting verwarring voorkomen; optionele hints kunnen later getest worden, maar zitten nog niet in het logboek.
- Geen actie- of timingmoment mag de speler onherstelbaar vastzetten zonder duidelijke waarschuwing of checkpoint.
- De moeilijkheid komt vooral uit interpretatie en keuzes, niet uit onzichtbare hitboxes.

**Open productievraag:** totale speelduur (bijvoorbeeld 4–6 uur) pas vastleggen nadat een eerste complete act is getest.

## 5. Fases en beslismomenten

### Fase 0 — Ontwerp vastzetten

- De vaste 2D/2.5D-vorm, Act I-volgorde, logboek-entries als eerste ondersteunende functie en ontdekbare vertakkingen rond een herkenbare hoofdlijn zijn bevestigd.
- Mogelijke alternatieve eindes staan open; Ishmael is voorlopig de enige speelbare persoon en Queequeg wordt een canonieke NPC.
- Kies een voorlopig doel voor speelduur en doelgroep.
- Werk de scènekaart uit tot een eenvoudige flowchart: scène, doel, interacties, voorwaarden, exit.
- **Poort:** pas na akkoord worden nieuwe scènes gebouwd.

### Fase 1 — Vertical slice New Bedford afronden

- De bestaande straat, Ishmael, loopvlak, botsingen en herbergdeur soepel laten werken.
- Visuele diepte, grootte, voetankers en deurpositie in de preview kalibreren.
- Eén korte speeltest van begin tot einde van deze slice uitvoeren.
- **Klaar wanneer:** speler kan de herberg vinden en onderzoeken zonder uitleg buiten de game; geen blokkade of onbereikbare hotspot.

### Fase 2 — Scènesjabloon en verhaaldata

- Maak een herbruikbaar scene-JSON-schema voor bounds, walkable polygon, hotspots, prop-collision, occlusie en eventuele animatielagen.
- Leg per scène de hoofdtaak, verplichte aanwijzing, optionele tekst en exitvoorwaarde vast.
- Logboek v1 legt hoofdgebeurtenissen en optionele waarnemingen automatisch vast; speel het door de route om tekst, timing en persistentie te verfijnen. Hints blijven buiten v1.
- Breng daarna de vertakkingen in kaart als overzichtelijke verhaalvlaggen; voeg geen omvangrijke inventaris toe tenzij een scène die nodig heeft.
- **Poort:** kies alleen systemen die een concreet verhaalprobleem oplossen en laat de gebruiker het ontwerp zien vóór implementatie.

### Fase 3 — Act I: van New Bedford tot vertrek

- De Spouter Inn is nu een draft met drie vaste schermen: avondruimte met Peter Coffin, slaapkamer met Queequeg en ontbijt.
- De route is nu uitgebreid tot de eerste walvismelding; gerichte runtime-, bereikbaarheid- en layoutvalidatie slagen. Visuele browser-QA van de nieuwe NPC-staging blijft nuttig. De eerste-ochtend-op-zee-scène blijft ongekoppeld.
- Introduceer Queequeg via gedrag en dialoog, niet via een lange verklarende tekst.
- Speeltest of de speler begrijpt waarom Ishmael meegaat en wie de Pequod bestuurt.

### Fase 4 — Act II: de Pequod en bemanning

- Bouw een kleine set herbruikbare vaste scheepsschermen (dek, kajuit, mast/uitkijk).
- Introduceer alleen kernpersonages wanneer hun rol in de scène nodig is.
- Onderzoek pas na de Ishmael-kernloop of korte speelbare passages met canonieke personages (zoals Queequeg) iets toevoegen; bouw geen personagewisselsysteem vooraf.
- Test het ritme van verkenning, dialoog en taakjes; vermijd repetitieve dagcycli.

### Fase 5 — Act III: zee, ontmoetingen en toenemende obsessie

- Selecteer ontmoetingen met andere schepen op verhaalwaarde, niet op volledigheid alleen.
- Laat informatie over de jacht, Fedallah, Starbuck en Pip de spanning geleidelijk opbouwen.
- Houd de toestand van schip/bemanning klein en leesbaar.

### Fase 6 — Act IV en V: jacht, ramp en epiloog

- Bouw de drie achtervolgingsdagen als gevarieerde climax met duidelijke acties en gevolgen.
- Test of de tragedie begrijpelijk en verdiend voelt, niet als willekeurig falen.
- Sluit af met Queequegs kist, Ishmaels overleving en de Rachel.

### Fase 7 — Volledige balans en afwerking

- Speeltest de hele route met nieuwe spelers; noteer verwarring, stilstand, te lange scènes en gemiste verhaalpunten.
- Rebalanceer eerst doelen, aanwijzingen en tempo; polish daarna animaties, licht, audio en overgangen.
- Controleer elke scene-JSON, hotspot, interactie en sprite-voetanker opnieuw na beeldwijzigingen.

## 6. Herhaalbare werkcyclus

Voor elke nieuwe scène:

1. Schrijf een scènekaart van één pagina: doel, verhaalbeat, hotspots, benodigdheden, exit.
2. Bevestig artbrief en camera; maak daarna pas de achtergrond.
3. Meet het beeld en schrijf coördinaten/maskers direct in de sidecar-JSON.
4. Bouw eerst loopvlak, één interactie en één exit; laat de scène speelbaar zijn.
5. Voeg pas dan noodzakelijke dialoog, animatie en polish toe.
6. Controleer de scène in de browser en leg de uitkomst vast.
7. Maak een lokaal Git-checkpoint vóór een risicovolle herstructurering; werk alleen op de actieve branch.
8. Na een geaccepteerde scène of feature: laat JavaScript-syntax, JSON, `git diff --check` en de browserplaytest slagen, toon het resultaat en maak dan pas een lokale commit.
9. Push is apart van commit; vraag expliciet akkoord vóór pushen en gebruik alleen de actieve branch.

De werkruimte bewaart bestanden automatisch, maar dat maakt geen Git-commit. Ik herinner je in de actieve chat aan checkpoints vóór risicovolle stappen en na werkende milestones; ik kan geen melding sturen buiten een actieve chat.

Alle ontwikkeling blijft binnen de Arena AI-werkomgeving. Geen betaalde externe AI-API’s, andere AI-abonnementen of extra MCP’s installeren zonder expliciete toestemming.

## 7. Eerstvolgende concrete stappen

De eerste ontwerpversie van de vertakkingskaart en het logboek staat in [`BRANCHES_AND_LOGBOOK.md`](BRANCHES_AND_LOGBOOK.md). De gebruiker heeft bepaald: optionele ontdekkingen mogen naar vertakkingen en mogelijk alternatieve eindes leiden; Ishmael blijft voorlopig de enige speelbare figuur; Queequeg wordt NPC; het logboek begint met entries en zonder hints.

Volgende concrete stappen:

1. De gebruiker beoordeelt de nieuwe routebrug en de plaatsing van Elijah, Ahab en Starbuck in de preview.
2. De gebruiker deelt daarna het volledige ontwerp voor sloep-/walvisjachtgameplay; bouw nog geen besturing, launch-animatie of failstates vóór die specificatie.
3. Implementeer het goedgekeurde gameplayvoorstel als zelfstandige scene/feature, met een kleine set gerichte route- en inputtests.
4. Teken later de voorwaarden en consequenties voor alternatieve eindes; nog geen eindes implementeren.
5. Houd `pequod-first-morning` en de masttopwacht buiten de canonieke route tot de gebruiker hun verhaalrol expliciet wijzigt.

## 8. Huidige uitgangspositie

De projectstijl, scope en scèneconventies staan in [`GAME_BIBLE.md`](GAME_BIBLE.md). De JSON-gestuurde route loopt nu van New Bedford via drie Inn-schermen, de regenstraat naar Whaleman’s Chapel, de maandagse packet, Nantucket/Elijah en het Pequod-dek tot de eerste walvismelding. De eerste-ochtend-scène en masttopwacht blijven ongekoppelde concepten.
