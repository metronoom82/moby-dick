# Act I — van de havenstraat naar de Pequod

**Status:** De speelbare Act I-route loopt van New Bedford via de Spouter Inn, Whaleman’s Chapel, de Monday-packet en Nantucket naar het Pequod-dek. Vanaf de kade volgen nu Elijahs waarschuwing, de eerste scheepsdagen, Ahabs onthulling en een eerste walvismelding als compact verhaalpad. De sloepgameplay stopt bij de melding en wacht op het gameplayvoorstel van de gebruiker. `pequod-first-morning` en de masttopwacht blijven losse drafts; de eerste-ochtend-scène blijft ongekoppeld.
**Doel:** de speler begrijpt waarom Ishmael naar zee wil, waarom hij Queequeg vertrouwt en hoe hij aan boord van de Pequod komt. De gebruiker heeft de scènevolgorde bevestigd, een logboek met entries (zonder hints in v1) gekozen en aangegeven dat de roman-hoofdlijn optionele vertakkingen en eventueel andere eindes mag bevatten. Ishmael blijft voorlopig de enige speelbare figuur; Queequeg wordt een belangrijke NPC.

## De korte verhaalroute

`New Bedford-straat → Spouter Inn → natte straat naar de Chapel → Whaleman’s Chapel → packet-overtocht → Nantucket-kade → Elijah → Pequod-dek → vertrek/eerste dagen → Ahab/Quarter-Deck → eerste walvismelding`.

`pequod-first-morning` blijft een losse, niet-gekoppelde conceptscène. De losse masttopwacht blijft eveneens buiten de verhaalroute; in de brug wordt de routine van de wacht alleen kort verteld.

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

- **Exit:** na het ontbijt gaan Ishmael en Queequeg terug de natte New Bedford-straat op, richting de Whaleman’s Chapel.

### 3. New Bedford — straatroute naar de Chapel *(nieuwe tussenscène)*

- **Verhaalbeat:** zondagse regen; Ishmael en Queequeg volgen de kade en naderen de Chapel.
- **Speldoel:** loop over het vrije straatpad naar de zichtbare kerkingang.
- **Acties:** één bereikbare ingangshotspot; geen verplichte zijpuzzels.
- **Exit:** de Chapel is pas bereikbaar na het ontbijt (`readyForChapel`) en opent bij de kerkdeur.
- **Geometrie:** zichtbare buitentrap is bewust buiten het loopvlak gehouden; Queequeg blijft een losse NPC-sprite.

### 4. Whaleman’s Chapel *(eerste speelbare draft)*

- **Verhaalbeat:** Ishmael en Queequeg zien de gedenkplaten voor verdronken walvisvaarders; Father Mapple vertelt het verhaal van Jona.
- **Speldoel:** luister naar de preek en neem de waarschuwing over de gevaren van de zee mee naar Nantucket.
- **Acties:** gesprek met Father Mapple en uitgang aan het einde van het gangpad.
- **Adventure-aanwijzing:** de kapelervaring helpt Ishmael later een geharde walvisvaarder te herkennen.
- **Exit:** na Mapples preek gaat Ishmael met Queequeg naar de packet-overtocht; pas beschikbaar nadat de preek is gehoord.

### 5. Packet-overtocht naar Nantucket *(nieuwe tussenscène)*

- **Verhaalbeat:** de kleine packet vertrekt op maandag; Nantucket verschijnt aan de horizon.
- **Speldoel:** loop over het vrije dek naar voren wanneer de kust in zicht komt.
- **Acties:** één bereikbare aankomsthotspot; geen timingtaak of nieuw systeem.
- **Exit:** aan land gaan in de bestaande Nantucket-haven. Nantucket blijft een eigen adventure-keuzescherm.
- **Historische volgorde:** Ishmael miste zaterdagpacket; na de zondagse Chapel-dienst vaart de maandagpacket.

### 6. Nantucket-kade en de Pequod *(eerste speelbare draft)*

- **Verhaalbeat:** Ishmael en Queequeg staan aan de kade tussen de walvisvaarders.
- **Speldoel:** gebruik de herinnering aan de kapel om uit de Devil-Dam, Tit-bit en Pequod de juiste walvisvaarder te kiezen.
- **Acties:** onderzoek de scheepskeuze bij de loopplank; verkeerde keuzes geven een verhaalreactie, de Pequod brengt je aan boord.
- **Adventure-aanwijzing:** Mapples waarschuwing en de gedenkplaten laten Ishmael kiezen voor een oude, door zee beproefde walvisvaarder.
- **Volgende scène:** keuze voor de Pequod tekent de scheepsartikelen en opent Elijahs waarschuwing op de kade; na Ishmaels reactie gaat de route naar het eerste dekscherm.

### 7. Pequod — eerste scherm aan dek *(eerste speelbare draft)*

- **Verhaalbeat:** Ishmael en Queequeg staan aan boord; de Atlantische Oceaan opent zich voor hen.
- **Speldoel:** kijk vanaf het dek uit over zee.
- **Acties:** vrij rondlopen over de open dekstrook en één optionele reling-hotspot gebruiken.
- **Beperking:** geen bemannings-NPC’s, tutorial, quest of inventarissysteem toegevoegd.
- **Exit:** na het aankomstbeeld start `Volg de reis`, een lineaire overgang naar de compacte zee-/verhaalbrug. De reling-hotspot blijft optioneel.

### 8. Pequod — vertrek, Ahab en eerste walvismelding *(speelbare verhaalbrug)*

- **Verhaalbeat:** de route vat kerstdag, de eerste dagen op zee, Ahabs eerste verschijning en de Quarter-Deck-toespraak samen.
- **Vorm:** vier opeenvolgende, co-located interacties op het bestaande dekbeeld; Ahab en Starbuck verschijnen als vaste NPC-cutouts zodra hun verhaalbeat begint.
- **Canonieke kern:** Ahab blijft verborgen vóór zijn eerste scène; zijn gouden-muntbeloning en Moby Dick-doel staan naast Starbucks bezwaar tegen persoonlijke wraak.
- **Eindpunt:** een uitkijkmelding registreert `firstWhaleSightingReady` en een logboekentry. Er is nog geen walvisbeeld, sloeptransitie of actiegameplay; dit is het overdrachtspunt voor het gameplayvoorstel van de gebruiker.
- **Artgrens:** gebruikt het bestaande Pequod-dek en de bestaande loop-/collisiongeometrie; Elijah, Ahab en Starbuck zijn nieuwe statische NPC-cutouts. De twee sloepconcepten zijn geen productieachtergrond.

### 9. Pequod — eerste ochtend op zee *(eerste art-/scene-draft; nog niet gekoppeld)*

- **Verhaalbeat:** een stille, koele eerste ochtend aan boord; Ishmael en Queequeg kijken uit over de oceaan. Ahab en de bemanning verschijnen niet.
- **Speldoel:** de ochtend en het schip observeren; geen tutorial of taak.
- **Acties:** vrij rondlopen over hetzelfde open dekplan en één optionele observatie bij de stuurboordreling.
- **Beperking:** bestaande loop-, botsings-, sprite- en dialoogsystemen; geen nieuw systeem, prop of interactable toegevoegd.
- **Exit:** nog niet gekoppeld aan de nieuwe routebrug; blijft een los concept totdat de gebruiker een aparte rol voor deze ochtend goedkeurt.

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

- Act I-hoofdlijn: New Bedford-straat → Spouter Inn → natte straatroute naar de Chapel → Whaleman’s Chapel → maandagse packet-overtocht → Nantucket-kade → Elijah → Pequod-dek → compacte zeebrug tot aan de eerste walvismelding. De eerste ochtend op zee en masttopwacht blijven ongekoppeld.
- Een klein Ishmael-logboek is de eerste ondersteunende gameplayfunctie om te ontwerpen.
- De game behoudt de roman als herkenbare hoofdlijn, mét vertakkingen.
- Ishmael is voorlopig de enige speelbare persoon; Queequeg wordt een canonieke NPC/companion.

### Nog te bepalen vóór die onderdelen gebouwd worden

- Welke ontdekkingen kunnen optionele scènes en mogelijk alternatieve eindes openen, en hoeveel eindes willen we?
- Welke informatie schrijft het logboek automatisch op? (De eerste versie bevat geen hints.)
- Of later andere personages speelbaar worden, heroverwegen we pas nadat de Ishmael-kernloop staat.

De scènebestanden voor de bestaande Act I-route en de nieuwe Nantucket-/Pequod-verhaalbrug staan in `assets/`. `pequod-first-morning` en de masttopwacht zijn nog steeds ongekoppelde drafts. De routebrug eindigt bij `firstWhaleSightingReady`; logboek-UI, vertakkingen en mogelijke eindes blijven afzonderlijke ontwerpvoorstellen totdat ze per onderdeel zijn uitgewerkt en goedgekeurd.

## Verhaalvoortzetting

`ACT_I_CONTINUATION.md` documenteert de romanbeats vanaf *His Mark* (XVI) en de geïmplementeerde compacte routebrug. De vollediger ochtend-/vertrekbeats zijn samengevat; het gameplayontwerp voor de walvissloep blijft open voor het voorstel van de gebruiker.
