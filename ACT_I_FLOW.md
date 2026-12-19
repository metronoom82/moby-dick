# Act I — van de havenstraat naar de Pequod

**Status:** New Bedford-straat, drie Spouter Inn-schermen en een korte Whaleman’s Chapel-beat zijn geïmplementeerd als speelbare draft. De gebruiker heeft bevestigd dat volgende locaties de romanvolgorde volgen. De nieuwe scènes en JSON-geometry vragen nog volledige visuele browser-QA.
**Doel:** de speler begrijpt waarom Ishmael naar zee wil, waarom hij Queequeg vertrouwt en hoe hij aan boord van de Pequod komt. De gebruiker heeft de scènevolgorde bevestigd, een logboek met entries (zonder hints in v1) gekozen en aangegeven dat de roman-hoofdlijn optionele vertakkingen en eventueel andere eindes mag bevatten. Ishmael blijft voorlopig de enige speelbare figuur; Queequeg wordt een belangrijke NPC.

## De korte verhaalroute

`New Bedford-straat → Spouter Inn → Whaleman’s Chapel → Nantucket-kade → vertrek van de Pequod`

De huidige straat-scène blijft het eerste scherm en eindigt buiten bij de herbergdeur. Daarna volgt de Spouter Inn in de volgorde van het boek. We werken één vaste scène tegelijk uit; ontbrekende personages en assets worden pas gemaakt wanneer hun scène aan de beurt is. De personages zijn geen reden om scènes of nieuwe systemen vooruit te bouwen.

## Scènekaarten

### 1. New Bedford — havenstraat *(bestaat al)*

- **Verhaalbeat:** Ishmael is aan land, maar zoekt een bed en een schip.
- **Speldoel:** loop naar de verlichte Spouter Inn.
- **Acties:** rondlopen, straat en haven bekijken, deur onderzoeken.
- **Exit:** de deurinteractie markeert dat Ishmael zijn nachtverblijf heeft gevonden.
- **Huidige systemen:** loopvlak, botsingen, sprite-diepte en één deur-hotspot.

### 2. Spouter Inn *(speelbare draft; visuele QA open)*

De groep is uitgewerkt in drie korte, vaste schermen, zonder extra subplot of nieuwe NPC’s:

1. **Gemeenschappelijke ruimte, avond:** Ishmael komt binnen en vraagt Peter Coffin om een bed. Peter legt uit dat er nog maar één bed beschikbaar is en dat hij het moet delen met een harpooneer. Laat Ishmaels aarzeling uit het gesprek en zijn reactie komen; geen verzonnen zoekopdracht.
2. **Slaapkamer, later die avond:** Ishmael verkent kort de sobere, koude kamer en wacht op zijn kamergenoot. Queequeg komt terug; de eerste schrik slaat om in wederzijds begrip. Behoud Queequegs canonieke rol en vermijd karikatuur of een willekeurige vriendschapspuzzel.
3. **Ontbijtruimte, de volgende ochtend:** Ishmael en Queequeg zitten samen aan het ontbijt en vertrekken als vrienden. Dit vestigt hun band voordat de route verdergaat.

Peter Coffin is nodig in scherm 1; Queequeg in scherm 2 en 3. Andere gasten of zeelieden hoeven niet zichtbaar te zijn. Houd iedere plek een functionele wereld met 2–4 betekenisvolle hotspots en een duidelijke uitgang. Logboeknotities kunnen de ontmoeting samenvatten; er is geen hintsysteem.

De scenes en sidecar-JSON’s zijn `assets/spouter-inn-common-room.png` / `.json`, `assets/spouter-inn-bedroom.png` / `.json` en `assets/spouter-inn-breakfast-room.png` / `.json`. Alle drie gebruiken het vaste 1365 × 768-canvas; hun loopvlakken, hotspots, transities, props en botsings-/occlusiepolygonen staan per scherm in JSON. In de gemeenschappelijke ruimte gebruikt Ishmael een scènegebonden schaal uit de gemeten deurhoogte; Peter kijkt westwaarts achter de bar, met zijn voetenanker en expliciete bar-/tafelmaskers in dezelfde JSON. Peter en Queequeg gebruiken de aangeleverde sheets als bron; Peter gebruikt een westwaarts gerichte idle-crop achter de bar en Queequeg voorlopig een front-idle crop. Dit zijn tijdelijke scene-draft assets.

- **Exit:** Ishmael en Queequeg verlaten de Inn en gaan verder naar de Whaleman’s Chapel.

### 3. Whaleman’s Chapel *(voorstel)*

- **Verhaalbeat:** Father Mapple vertelt het verhaal van Jona; de preek zet de morele en dreigende toon van de reis.
- **Speldoel:** de preek bijwonen en het vertrek begrijpen als meer dan een gewone zeereis.
- **Acties:** kijken, luisteren en hoogstens één optionele observatie.
- **Gamification:** belangrijke gedachten komen in Ishmaels logboek; de speler hoeft geen verborgen voorwerp te vinden om de scène te verlaten.
- **Exit:** vertrek naar Nantucket.

### 4. Nantucket-kade en de Pequod *(voorstel)*

- **Verhaalbeat:** Ishmael en Queequeg tekenen aan; de wal wordt achtergelaten.
- **Speldoel:** het schip en de bemanning leren kennen en aan boord gaan.
- **Acties:** een korte kadeverkenning, gesprek/aanmonstering en de loopplank oversteken.
- **Gamification:** kleine keuze in hoe Ishmael zich aanmeldt; die mag dialogen/vertrouwen of latere opties veranderen, maar mag Queequeg niet zomaar uit de hoofdroute verwijderen.
- **Exit:** de Pequod vertrekt.

### 5. Eerste ochtend aan boord *(voorstel; opening Act II)*

- **Verhaalbeat:** het schip wordt een vaste leefwereld; Ahab blijft in eerste instantie afwezig.
- **Speldoel:** dekken en belangrijkste plekken leren kennen.
- **Acties:** eerste eenvoudige wacht-/uitkijktaak, daarna een aanwijzing dat de kapitein nog niet op dek verschijnt.
- **Gamification:** leer de scheepsruimte aan via interactie, niet via een groot tutorialmenu.
- **Exit:** overgang naar de latere onthulling van Ahab.

## Voorlopige adventure-loop per scène

- Eén hoofddoel dat in gewone taal zichtbaar is.
- Meestal 2–4 betekenisvolle hotspots; decoratieve inspecties blijven optioneel.
- Hoogstens één verplichte puzzel, alleen als die uit het verhaal voortkomt.
- Aanwijzingen leiden naar elkaar; geen pixel-hunting en geen onmogelijke combinaties.
- Terugkerende personages en objecten krijgen dezelfde visuele/JSON-ID’s in elke scène.
- De roman blijft de herkenbare hoofdlijn, maar keuzes mogen echte vertakkingen veroorzaken in gesprekken, relaties, routes en scène-uitkomsten.
- Vertakkingen keren waar passend terug naar de hoofdroute; of sommige keuzes tot afwijkende eindes mogen leiden is nog open.
- Ishmael is voorlopig de enige speelbare persoon. Queequeg wordt voor Act I ontwikkeld als canonieke NPC/companion; andere personages kunnen eigen scènes hebben zonder bestuurbaar te worden.
- Het **kleine Ishmael-logboek** is gekozen als eerste ondersteunende functie. V1 bewaart personen, plaatsen, gebeurtenissen en gevonden waarnemingen; nog geen hintsysteem.

## Besluiten en open punten

### Bevestigd

- Act I-volgorde: New Bedford-straat → Spouter Inn → Whaleman’s Chapel → Nantucket-kade → vertrek van de Pequod.
- Een klein Ishmael-logboek is de eerste ondersteunende gameplayfunctie om te ontwerpen.
- De game behoudt de roman als herkenbare hoofdlijn, mét vertakkingen.
- Ishmael is voorlopig de enige speelbare persoon; Queequeg wordt een canonieke NPC/companion.

### Nog te bepalen vóór die onderdelen gebouwd worden

- Welke ontdekkingen kunnen optionele scènes en mogelijk alternatieve eindes openen, en hoeveel eindes willen we?
- Welke informatie schrijft het logboek automatisch op? (De eerste versie bevat geen hints.)
- Of later andere personages speelbaar worden, heroverwegen we pas nadat de Ishmael-kernloop staat.

De Spouter Inn-groep is nu als draft gebouwd. Controleer eerst de drie schermen in de browserpreview en verfijn pixelposities waar nodig. Daarna volgt de Whaleman’s Chapel in romanvolgorde. Logboek-UI, vertakkingen en mogelijke eindes blijven afzonderlijke ontwerpvoorstellen totdat ze per onderdeel zijn uitgewerkt en goedgekeurd.
