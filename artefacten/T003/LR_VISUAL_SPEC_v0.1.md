# Cloud Courier — visuele richting en assetinventaris

| Veld | Waarde |
|---|---|
| Document | LR_VISUAL_SPEC_v0.1.md |
| Versie | v0.1 |
| Eigenaar | U3 |
| Datum | 2026-12-19 |
| Status | ter beoordeling door coördinator / game director |
| Taak | T003 — visuele richting en assetinventaris |
| Bron | PROJECTBRIEF_v0.1 (Drive-ID 1e9xFdMEup1U5j5Cr5blrKqnyR1L1iN-x6QUqP3NeFnk) |
| Oplevering | 01_Planning (Drive-ID 1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo) |
| Scope | Alleen tekstspecificatie. Geen beelden, renders, assets, code, generator, referenties, downloads of installatie. |

---

## 1. Doel en niet-doel

**Doel:** één compacte, uitvoerbare visuele richting plus een complete assetinventaris, zodat latere assetproductie en implementatie zonder nieuwe ontwerpdiscussie kunnen starten.

**Niet-doel:** dit document maakt niets. Er zijn geen afbeeldingen, sprites, textures, modellen of renders geproduceerd, geen generator gebruikt en geen enkel bestaand projectasset (BEACON9 of anders) geraadpleegd. Bedoelde engine-instellingen zijn een *voorstel* aan U4, geen implementatie.

---

## 2. Uitgangspunten: leesbaarheid boven detail

Cloud Courier is een kleine arcadegame met één spanningsbron: koers en snelheid beheersen in zichtbare wind. De speler moet binnen ongeveer 0,2 seconde kunnen zien:

1. waar hij is en welke kant hij op beweegt;
2. welke kant de wind op duwt en hoe sterk;
3. waar de pakketjes liggen en welke al opgepikt zijn;
4. waar het dock is en of afleveren nu kan;
5. waar een botsing dreigt.

Daaruit volgen vijf vaste regels:

- **Silhouet eerst.** Elk gameplay-object is als effen zwart silhouet herkenbaar. Vorm alleen moet al onderscheiden: glider, pakket, eiland, dock, wind.
- **Drie waarden per object.** Basis, schaduw, hooglicht. Geen vierde detailwaarde die op 32 px toch verdwijnt.
- **Contrast hiërarchie.** Achtergrond laag contrast en koel; gameplay-objecten hoog contrast en warmer. De speler mag nooit wegvallen tegen de lucht.
- **Kleur is nooit de enige informatiedrager.** Wind heeft pijlen én beweging, pakketten hebben vrachtvorm, het dock heeft dubbele ring, gevaar heeft een X-vorm.
- **Alles nieuw.** Geen hergebruik van oude projecten, geen bestaande merk- of referentiebeelden.

---

## 3. Stijlrichting

**Werknaam: "geschilderde papieren lucht".**

Een platte, ambachtelijke 2D-illustratiestijl met pixel-scherpe randen: alsof de wereld uit gekleurd papier is geknipt en boven een geschilderde lucht hangt. Geen 3D, geen realistische belichting, geen generieke "clean vector"-look.

| Element | Behandeling |
|---|---|
| Achtergrond | Geschilderde lucht in twee of drie brede banden, zachte wolkenlagen met lage frequentie, weinig detail, lage verzadiging. |
| Eilanden | Organische blobs, harde bovenvlakte, twee schaduwbanden onder de rand, warme aardetinten. Losse rots- en graskartels alleen aan de bovenrand. |
| Speler (glider) | Industrieel en warm: crème romp met koraalrode accenten, donkere contour, duidelijke neus. Moet het felste object van het scherm zijn. |
| Wind | Digitaal-licht: mint/cyaan chevrons met lage dekking en een zichtbare richting. Contrast tussen "natuurlijke" eilanden en "technische" wind is bewust. |
| Vracht en dock | Pakketten goudgeel met donkere band; dock groen met lichte ring. Beide uniek in het palet, zodat ze nooit met wind of gevaar te verwarren zijn. |
| Contour | 1 px donkere contour (#121722) op gameplay-objecten, 0 px op achtergrond en wolken. Nooit dikkere contouren op kleine objecten. |
| Textuur | Geen ruis of dithering in de lucht. Beperkte korrel alleen op eilandmassa, als één vaste textuurlaag, niet per sprite opnieuw. |

Per route mag de **kleurtemperatuur** verschuiven (zie §4.3) zodat de drie levels visueel uit elkaar lopen, terwijl vormtaal, lijnvoering en objectgroottes gelijk blijven.

---

## 4. Paletrollen

### 4.1 Rolpalet (voorstel)

| Rol | Hex | Gebruik | Regel |
|---|---|---|---|
| Lucht basis | `#1B2A44` | onderste luchthelft | nooit op speelobjecten |
| Lucht hoog | `#2E4A6B` | bovenste luchthelft | max. 2 banden |
| Wolk | `#E9F1F7` | wolkenlagen, 25–45% dekking | altijd achter alles |
| Eiland bovenvlak | `#C79A5A` | loopvlak / bovenkant | hoogste waarde van het eiland |
| Eiland massa | `#8C6239` | zijvlak, volume | middentoon |
| Eiland schaduw | `#4A3A2E` | onderrand, occlusie | laagste waarde |
| Eiland randlicht | `#F0C98A` | 1 px bovenrand | alleen bovenkant |
| Glider romp | `#F5EFE2` | basis | felste waarde op scherm |
| Glider accent | `#FF7A59` | neus, vleugeltip, remstand | max. 10% van het sprite-oppervlak |
| Glider schaduw | `#2A2F3A` | onderkant, cockpit | nooit als contour |
| Wind | `#6FE3D2` @ 40–55% | chevronveld | over alles heen, nooit als obstakel |
| Wind rand | `#B9FFF2` | zonegrens, pijlpunt | 1 px |
| Pakket | `#F2C14E` | vracht | uniek in het scherm |
| Pakket band | `#7A4E22` | diagonale band, schaduw | geeft vrachtvorm |
| Dock basis | `#57C785` | landingsplatform | uniek groen |
| Dock ring | `#CFFFE3` | landingsring, puls | 1–2 px |
| Gevaar / herstart | `#E4572E` | vignette, waarschuwingsmarkering | nooit voor decoratie |
| UI tekst | `#F4F7FB` | HUD, knoppen | op donkere scrim |
| UI scrim | `#0B1220` @ 65% | panelen, achtergrond tekst | nooit volledig dekkend |

### 4.2 Contrast- en kleurregels

- Gameplay-object tegen lucht: minimaal 3:1 luminantiecontrast; de glider minimaal 4:1.
- UI-tekst op scrim: minimaal 4,5:1.
- Maximaal drie verzadigde tinten per scherm (glideraccent, pakket, dock). Wind is een vierde, maar met lage dekking en als patroon.
- Kleurenblindheid: wind = chevronpatroon + beweging; pakket = vrachtvorm met band; dock = dubbele ring; gevaar = rode kleur **en** X-vorm. Alle informatie blijft zonder kleur leesbaar.
- Geen kleurverloop op gameplay-objecten; verlopen alleen in de lucht en op wolken.

### 4.3 Kleurtemperatuur per route (voorstel, afhankelijk van T002)

| Route | Werktitel | Lucht | Eilanden | Bedoeld effect |
|---|---|---|---|---|
| 1 | Ochtendpost | koel blauw → parelmoer | koelbruin, veel randlicht | rustig, veel leesruimte, eerste windzone |
| 2 | Middagwind | teal/groenblauw | groenbruin, donkerder | sterkere wind, meer contrast nodig |
| 3 | Avondronde | paars → oranje band | warmbruin, langere schaduwen | hoogste moeilijkheid, dock eerder zichtbaar |

Deze indeling is een voorstel; U2 en de coördinator bepalen de definitieve route-inhoud.

---

## 5. Schaal, resolutie en raster

| Onderdeel | Voorstel | Toelichting |
|---|---|---|
| Basisviewport | 1280 × 720 (16:9) | Integer-scaled naar 2560 × 1440 op 2×; minimum 960 × 540. |
| Veilige marge | 32 px links/rechts, 40 px boven/onder | HUD en scrim blijven binnen deze marge. |
| Speelveld | 1216 × 640 px | 38 × 20 tegels van 32 px, gecentreerd. |
| Tegel | 32 × 32 px | Alleen voor plaatsing en windcellen; geen zichtbare tegeltextuur. |
| Glider | 48 × 48 px sprite, botsingscirkel r = 14 px | Pivot in het midden; neus wijst naar rechts in het bronbestand. |
| Eilandmaten | klein 96 × 64, middel 160 × 96, groot 256 × 128 px | Vergrotingsstappen van 32 px; geen fractionele scaling. |
| Windcel | 32 × 32 px, chevron 16 × 24 px | Minimale zonebreedte 2 cellen, anders onleesbaar. |
| Pakket | 20 × 20 px sprite, pickup-ring 24 px | Ring alleen zichtbaar bij overlap. |
| Dock | 128 × 96 px platform, ring 96 × 64 px | Ellips, geen cirkel, om top-down diepte te suggereren. |
| Pixelschaal | assets op 1×, alleen integerschaal | Geen fractionele schaling, geen smoothing. |

**Camera:** één level past op één scherm, vaste camera, nooit zoomen. Reden: windrichting en routes moeten in één blik leesbaar zijn, en een vaste camera maakt botsings- en dockposities voorspelbaar. Als T002 of T004 een scrollend level nodig acht, moet deze keuze expliciet worden herzien (zie §9).

**Diepte en z-volgorde (voorstel aan U4):**

| Laag | z | Inhoud |
|---|---|---|
| 0 | lucht | vlakke banden |
| 10 | wolken | 1–2 parallaxlagen, zeer langzaam |
| 20 | eilanden | massa en bovenvlak |
| 21 | dock | platform vóór eiland |
| 30 | pakketten | met schaduwellips |
| 35 | gliderschaduw | 30% zwart, offset 0/6 px |
| 40 | glider | boven alles behalve wind |
| 50 | wind | chevronveld, 40–55% dekking, boven de glider |
| 60 | deeltjes | vonken, stof, strepen |
| 100 | HUD | scrim, pips, panelen |

Wind wordt bewust **boven** de speler getekend: het is een veld, geen obstakel, en moet ook over de glider heen leesbaar blijven.

---

## 6. Vormtaal

| Vorm | Betekenis | Toepassing |
|---|---|---|
| Cirkel / boog | veilig, landen, ontvangen | dockring, eilandranden, pickup-ring |
| Driehoek / pijl | richting, beweging, kracht | gliderneus, windchevrons, hintpijlen |
| Rechthoek | vracht, bezit, status | pakket, HUD-pips, panelen |
| Scherpe punt | gevaar | rotspunt onder een eiland, waarschuwingsmarkering |

Aanvullende regels:

- Eilanden hebben nooit een scherpe onderkant; gevaar zit in de rotsmassa, niet in de silhouetrand zelf.
- De glider heeft precies één scherpe punt (de neus). Twee punten zou hem als vracht of als pijltje laten lezen.
- Windchevrons wijzen altijd in de duwrichting, nooit in de tegenrichting.
- Bewegingslijnen kennen drie sterkten: stil (geen), drift (2 lijnen), volle wind (4 lijnen). Nooit meer dan vier.

---

## 7. UI en feedback

### 7.1 HUD-indeling

| Positie | Element | Inhoud |
|---|---|---|
| linksboven (32, 40) | pakket-pips | 3 pips: leeg = 1 px omtrek, gedragen = goud gevuld, afgeleverd = goud met vinkje |
| rechtsboven | windkompas | pijl in dominante windrichting + 1–3 streepjes voor sterkte |
| middenonder | hintregel | korte NL-tekst, alleen bij eerste keer per mechanic |
| middenmidden | levelkaart | alleen bij start, herstart en voltooiing |

Geen score, geen timer, geen minimap: die horen niet bij de kernlus van de brief en zouden de HUD onnodig belasten. Als U1 een timer voorstelt, is dat een aparte beslissing van de coördinator.

### 7.2 Feedback per gebeurtenis

| Gebeurtenis | Visueel | Duur |
|---|---|---|
| pakket opgepakt | 3-frame vonk + pip vult zich + korte witflits op het pakket | 0,15 s |
| pakket gedragen | klein vrachtblokje onder de glider, per pakket | permanent |
| wind duwt | chevrons versnellen, strepen achter de glider | zolang actief |
| bijna-botsing | 1 px rode rand langs het eiland, geen flits | 0,2 s |
| botsing / herstart | rood-wit vignette, dan 0,3 s fade naar levelstart | 0,4 s totaal |
| 3/3 pakketten | dockring gaat feller pulseren en krijgt een pijl naar het dock | permanent tot aflevering |
| aflevering | ringburst + 0,1 s freeze + levelkaart | 1,2 s |
| level voltooid | kaart met 3 gevulde pips en "Escape" hint | tot invoer |

### 7.3 Tekst en toegankelijkheid

- Pixelletter van 5 × 7 px, alleen hoofdletters en cijfers, minimaal 2× geschaald (cap-hoogte 16 px). Tekst wordt door de engine gerenderd, nooit in een afbeelding gebakken.
- UI-taal Nederlands in v0.1; als de coördinator Engels wil, verandert alleen de tekst, niet de layout.
- Flitsen nooit sneller dan 3 Hz. Een optionele rustige modus dempt vignette en flitsen tot een rustige fade — voorstel, geen eis.
- Alle feedback heeft naast kleur een vorm- of bewegingselement.

---

## 8. Assetinventaris

Prioriteit: **P0** = nodig voor de eerste speelbare versie, **P1** = nodig voor leesbaarheid en afwerking, **P2** = sfeer, kan vervallen.

### 8.1 Speler

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| PL-01 | glider romp | speler zichtbaar en richtbaar | neutraal + 3 bankstanden (links, midden, rechts) | 48 × 48, 4 frames | P0 |
| PL-02 | glider remstand | laat zien dat geremd wordt | 2 frames (remklep open/dicht) | 48 × 48 | P0 |
| PL-03 | glider schaduw | hoogte en positie boven de grond | 1 frame, mee te schalen met hoogte | 32 × 16 | P1 |
| PL-04 | vrachtblokjes | gedragen pakketten | 1, 2 en 3 blokjes | 12 × 12 per blokje | P0 |
| PL-05 | crashesprite | botsing duidelijk maken | 3 frames (deuk, vonk, rook) | 48 × 48 | P1 |
| PL-06 | windstrepen | windduw op de speler | 2 frames, drie intensiteiten | 24 × 8 per streep | P1 |

### 8.2 Wereld: eilanden

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| IS-01 | eiland klein | platform en obstakel | 1 staat (statisch) | 96 × 64 | P0 |
| IS-02 | eiland middel | hoofdplatform | 1 staat | 160 × 96 | P0 |
| IS-03 | eiland groot | route-anker | 1 staat | 256 × 128 | P0 |
| IS-04 | eiland randstukken | variatie zonder nieuwe maten | 3 varianten bovenrand | 32 × 32 | P1 |
| IS-05 | rotspunt | gevaar markeren | 1 staat | 16 × 24 | P1 |
| IS-06 | eiland-schaduw | diepte onder het eiland | 1 staat, 40% zwart | per maat | P2 |

Eilanden zijn statisch. Bewegende of vallende eilanden zijn nieuwe mechanics en vallen buiten scope.

### 8.3 Wind

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| WD-01 | chevronveld | windrichting en sterkte | 4 richtingen × 2 sterkten, 4-frame loop | 32 × 32 per cel | P0 |
| WD-02 | zonegrens | begin/eind van een windzone | 4 richtingen, 1 px rand | 32 × 32 | P0 |
| WD-03 | zonehoek | nette afsluiting van de zone | 4 hoeken | 32 × 32 | P1 |
| WD-04 | windkompas (HUD) | dominante richting tonen | 4 richtingen × 3 sterkten | 24 × 24 | P1 |

Windsterkten: **zwak** (chevrons 40% dekking, 2 strepen) en **sterk** (55%, 4 strepen). Een derde sterkte alleen als T001 daar regels voor geeft.

### 8.4 Vracht en dock

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| PK-01 | pakket | op te halen vracht | 4-frame bob + pickup-flits | 20 × 20 | P0 |
| PK-02 | pickup-ring | overlap / oppakbaar | 6-frame puls | 24 × 24 | P1 |
| PK-03 | aflever-flits | aflevering vieren | 4 frames | 32 × 32 | P1 |
| DK-01 | dock platform | landingsdoel | 1 staat | 128 × 96 | P0 |
| DK-02 | dockring | landingszone | 6-frame rustpuls + felle 6-frame variant bij 3/3 | 96 × 64 | P0 |
| DK-03 | dockpijl | wegwijzen bij 3/3 | 4-frame knipper, 4 richtingen | 24 × 24 | P1 |

### 8.5 UI

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| UI-01 | pakket-pip | voortgang tonen | leeg, gedragen, afgeleverd | 16 × 16 | P0 |
| UI-02 | levelkaart | start, herstart, voltooid | 3 varianten | 480 × 240 | P0 |
| UI-03 | tekstfont | alle UI-tekst | 5 × 7 px set, hoofdletters + cijfers + leestekens | fontsheet | P0 |
| UI-04 | hintbalk | eenmalige uitleg | 1 staat | 640 × 40 | P1 |
| UI-05 | pauzescherm | pauze en Escape | 1 variant | 480 × 240 | P1 |
| UI-06 | laadscherm | eerste laadmoment | 1 variant | 1280 × 720 | P2 |

### 8.6 Effecten en achtergrond

| ID | Asset | Functie | States | Formaat | Prio |
|---|---|---|---|---|---|
| FX-01 | vonk | pickup en aflevering | 4 frames | 16 × 16 | P1 |
| FX-02 | stofwolk | botsing en landing | 4 frames | 24 × 24 | P1 |
| FX-03 | vignette | herstart en gevaar | 1 staat, rood-wit | 1280 × 720 | P1 |
| BG-01 | luchthemel | achtergrond per route | 3 varianten | 1280 × 720 | P0 |
| BG-02 | wolkenlaag ver | parallax | 1 tegelbare laag | 1280 × 320 | P1 |
| BG-03 | wolkenlaag dichtbij | parallax | 1 tegelbare laag | 1280 × 240 | P2 |
| BG-04 | decoratieve vogels | sfeer, geen gameplay | 4-frame loop | 16 × 8 | P2 |

**Totaal:** 33 assets, waarvan 15 P0, 14 P1 en 4 P2. P0 is samen voldoende voor een complete, leesbare eerste versie van alle drie routes.

### 8.7 Namen en leveringsafspraken (voor latere productie)

- Naamgeving: `cc_<categorie>_<naam>_<variant>_<state>.<ext>`, bijvoorbeeld `cc_glider_hull_bank-l_01.png`.
- Eén sprite per bestand of één atlas per categorie; geen tekst in afbeeldingen.
- Leveren als PNG met alpha, 1× native maat, geen vooraf geschaalde kopieën.
- Elke asset krijgt een bronbestand en een export; alleen exports gaan naar de engine.

---

## 9. Aannames en open vragen

| # | Punt | Afhankelijk van | Gevolg als het anders is |
|---|---|---|---|
| 1 | Eén level past op één scherm (geen scroll, geen zoom) | T002 | Camera, tegelgrootte en BG-maten moeten opnieuw worden bepaald |
| 2 | Wind kent twee sterkten (zwak/sterk) | T001 | Derde sterkte vraagt één extra chevron- en kompasvariant |
| 3 | Glider stuurt in acht richtingen met vaste rotatie | T001 / T04 | Vrije rotatie vraagt een andere sprite-aanpak (rotatie i.p.v. bankstanden) |
| 4 | Maximaal drie pakketten tegelijk gedragen | T001 | HUD-pips en vrachtblokjes moeten stapelen of één-voor-één tonen |
| 5 | Afleveren kan alleen bij 3/3 pakketten | T001 | Dockring heeft dan ook een "te vroeg"-state nodig |
| 6 | UI in het Nederlands | coördinator | Alleen tekst, layout blijft gelijk |
| 7 | Drie eilandmaten zijn voldoende | T002 | Extra maten in stappen van 32 px toevoegen |
| 8 | Geluid valt buiten T003 | coördinator | Aparte opdracht, geen visuele impact |

Geen van deze punten is stilzwijgend ingevuld; bovenstaande inventaris gaat uit van de genoemde aannames en is bij een andere uitkomst aanpasbaar zonder het palet of de vormtaal te wijzigen.

---

## 10. Productiegrens

In deze opdracht is **niets gemaakt**: geen afbeeldingen, sprites, textures, modellen, renders of exports; geen beeldgenerator gebruikt; geen externe referenties opgezocht; geen downloads, installatie of code; geen bestaanden uit BEACON9 of andere projecten gebruikt of geopend. Dit document is de volledige oplevering van T003.

## 11. Voorgestelde volgende stap (alleen na expliciete GO)

1. Coördinator beoordeelt deze specificatie en beslist over de open punten in §9.
2. Bij GO: P0-set als eerste produceren, in de volgorde speler → eilanden → dock → pakket → wind → HUD, met per asset een korte review op silhouet en contrast.
3. Integratie door de gamebouwende AI, uitsluitend op basis van een concrete opdracht met expliciete GO.
