# Sloepjacht opnieuw — ontwerp v1

**Status:** speelverloop van jacht 1 akkoord. Art-richting gekozen; het storyboard wacht op akkoord. Er is nog niets gebouwd en geen definitieve art gemaakt.
**Datum:** 22 december 2026

## Het idee in één zin

Je zit achterin een kleine sloep, roeit op het ritme van Starbucks gefluister door steeds hogere golven op een walvis af, en hebt één goed moment om te gooien.

## Wat je hebt gekozen

| Onderwerp | Keuze |
|---|---|
| Stijl | Live actie zoals op de SNES, in 2D |
| Kijkpunt | Vanuit de boot, achterin, over de bemanning heen, met een heel breed beeld |
| Besturing | Eén taak per moment: roeien, dan gooien, later de lijn |
| Roeien | Op ritme |
| Voorraad | Twee harpoenen en één reservelijn |
| Verhaal | Het boek volgen |
| Opbouw | Twee jachten met hetzelfde spelsysteem |
| Einde jacht 1 | Staat vast, zoals in het boek |
| Starbuck | Staat achter je; je hoort hem fluisteren |
| Tekst in beeld | Alleen Starbucks korte kreten ("Pull!", "Stand up!"). Dit vervangt voor dit level de oude regel *geen ondertiteling* |
| Art | SVGA-stijl, gelijk aan de rest van de game (zie *Art-ontwerp*) |

## Twee jachten

| | Jacht 1: de storm | Jacht 2: de lijn |
|---|---|---|
| Hoofdstuk | *The First Lowering* | *The Pequod Meets the Virgin*, met details uit *The Line* en *Stubb Kills a Whale* |
| Plek in het spel | Direct na de eerste walvismelding | Later op de reis |
| Je leert | Roeien, sturen, kijken, gooien | De lijn beheren en een aanval overleven |
| Einde | De boot slaat om en de walvis ontsnapt | Open: vangen of verliezen |

*The First Lowering* ontbreekt in het boekbestand in deze repository. Het is online nagelezen (hoofdstuk 48 in de gangbare telling).

---

# Jacht 1 — de storm

## Wat je ziet

Van dichtbij naar veraf:

1. **De bootrand en je eigen riem**, onderin beeld. Ze bewegen mee met elke golf.
2. **Drie roeiers** met hun gezicht naar jou toe. Zij zien de walvis niet. Jij wel.
3. **Queequeg** voorin, op de voorste bank, het verst van jou af. Eerst roeit hij met zijn rug naar de walvis, later staat hij met de harpoen. Dit volgt *The Dart*.
4. **Golven** die groter worden en je zicht soms helemaal wegnemen.
5. **De walvis**, eerst alleen als damp en lichtgroen water, aan het eind enorm dichtbij.
6. **Lucht en horizon**, van helder naar donker en mistig.

**Starbuck staat achter je.** Je ziet hem niet, maar hoort hem fluisteren. Zo houd je vrij zicht en voelt hij als de stem in je nek.

**Het brede beeld** maken we met een zee die veel breder is dan het scherm. Kijk je opzij of stuur je, dan schuift alles mee: verre lagen langzaam, dichte golven snel. Dat geeft diepte zonder 3D.

## Besturing

| Actie | Toets | Wanneer |
|---|---|---|
| Roeislag | `Spatie`, op het ritme | Roeien |
| Sprint | `Shift` ingedrukt houden | Roeien |
| Sturen | `A` / `D` | Altijd |
| Kijken en richten | Muis | Altijd |
| Gooien | Linkermuisknop ingedrukt houden en loslaten | Alleen als Queequeg staat |

Pauze en hulp blijven `Esc` en `H`.

## Het verloop

De tijden zijn startwaarden om te testen. Samen duurt een geslaagde poging ongeveer vijf minuten.

### 1. Te water — 30 seconden
- **Boek:** de boten vallen in zee en verspreiden zich. Ahab verschijnt met een geheime bemanning.
- **Je doet:** de slag leren. Starbuck geeft de maat aan.
- **Mis kan niet:** dit is de oefening.

### 2. De achtervolging — 60 seconden
- **Boek:** hoge golven, de boot balanceert op de top en glijdt als een slee naar beneden.
- **Je doet:** op ritme roeien en de boeg recht op elke golf houden.
- **Keuze:** sprinten gaat sneller, maar put Queequeg uit. Een moeie Queequeg gooit slechter.
- **Mis:** neem je een golf van opzij, dan komt er water in de boot en word je trager. Te veel water betekent opnieuw vanaf het begin van dit deel.

### 3. Stilte — 30 seconden
- **Boek:** de walvissen zijn plotseling gedoken. Alle boten liggen stil. Queequeg staat op en tuurt over zee.
- **Je doet:** niet roeien, alleen kijken. Zoek het lichtgroene water en de dunne dampwolkjes.
- **Beloning:** rust geeft Queequeg zijn kracht terug. Wie ze snel vindt, begint met voorsprong.
- **Mis:** zoek je te lang, dan wijst Queequeg ze aan, maar ben je je voorsprong kwijt.

### 4. De storm in — 90 seconden
- **Boek:** drie walvissen vluchten met de wind mee. Het zeil gaat op, de mist sluit zich, de andere boten verdwijnen.
- **Je doet:** harder roeien, zwaarder sturen, minder zien. Je volgt het witte water en Starbucks stem.
- **Spanning:** achter je komt de bui dichterbij. Je kunt nog net op tijd zijn.
- **Mis:** haalt de bui je in voordat je bij de walvis bent, dan ontsnapt hij.

### 5. "Stand up!" — 20 seconden
- **Boek:** Starbuck fluistert, Queequeg springt op. Een geluid alsof vijftig olifanten zich omdraaien.
- **Je doet:** richten en gooien terwijl de boot danst. De beste kans is op de top van een golf.
- **Voorraad:** twee harpoenen. Te vroeg of te ver gegooid is er één kwijt.
- **Mis:** beide weg betekent dat de walvis duikt. Opnieuw vanaf het begin van deel 4.

### 6. De klap — 15 seconden
- **Boek:** een duw van achteren, het zeil knalt, hete damp, iets rolt als een aardbeving onder de boot door. Iedereen ligt in zee.
- **Je doet:** niets meer. Je harpoen raakt, maar schampt. Dan komt alles tegelijk.
- **Belangrijk:** het moet voelen als *de zee wint*, niet als *jij deed het fout*. Daarom gebeurt dit alleen na een rake worp.

### 7. De lantaarn en de Pequod — 45 seconden
- **Boek:** de nacht in een volgelopen boot, Queequeg houdt de lantaarn omhoog. In de ochtend doemt de Pequod op uit de mist en vaart over de sloep.
- **Je doet:** alleen kijken, en op het laatste moment in zee springen.
- **Daarna:** terug aan dek. Ishmael vraagt Queequeg of dit vaker gebeurt. Ja, dus.

## Zo zie je gevaar zonder metertjes

| Wat er speelt | Wat je ziet of hoort |
|---|---|
| Queequeg raakt moe | Hij hangt voorover, ademt zwaar en zijn slag wordt slordig |
| Je bent uit het ritme | Riemen tikken tegen elkaar |
| Water in de boot | Het water klotst zichtbaar rond ieders voeten |
| De bui komt dichterbij | Donkerder licht, harder geluid, regen van achteren |
| De walvis is dichtbij | Wit water, damp over de boot, diep gerommel |
| Goed moment om te gooien | Starbuck valt stil en de boot hangt even op de golftop |

---

# Jacht 2 — de lijn (schets)

Dit werken we pas uit als jacht 1 goed speelt. Zo zie je alvast waar het heen gaat.

1. **De race:** een Duitse boot jaagt op dezelfde walvis. Wie is er het eerst?
2. **De worp:** nu blijft de harpoen vastzitten.
3. **Meegesleurd:** de lijn raast door de boot. Jij kiest tussen **vieren**, **vasthouden** en **inhalen**. De lijn gaat roken: **natmaken**, anders brandt hij door.
4. **De duik:** de walvis gaat recht naar beneden en trekt de boeg bijna onder. Te strak houden is zinken, te veel vieren is door je lijn heen zijn.
5. **De aanval:** hij komt boven en stormt op je af. Wegsturen of omslaan.
6. **De genadestoot:** dichtbij komen met de lans.

| Wat kan er stuk | Waardoor | Gevolg |
|---|---|---|
| Harpoen | Schiet los of breekt bij te veel rukken | Je gebruikt de tweede |
| Lijn | Te strak, of te heet | Je gebruikt de reservelijn |
| Boot | Omgetrokken bij de duik, of geramd | Opnieuw vanaf het begin van dat deel |
| Alles op | | De walvis ontsnapt |

In het boek is deze walvis oud, blind en gewond, en na alle moeite zinkt hij. De overwinning voelt dus niet als winst. Dat is een sterk einde, maar ook een keuze voor later.

---

# Art-ontwerp

**Uitgangspunt:** SVGA-pixelstijl, dezelfde als de rest van de game. Geen 3D-look en geen gladde verlopen.

**Storyboard:** `previews/whaleboat-redesign-v2/storyboard-v2.png`. Samengesteld uit bestaande art, zonder nieuwe tekeningen. Alleen om beeldindeling en sfeer te kiezen; geen productie-art. De eerste schets met simpele vormen is afgekeurd.

## Bestaande art die het voorbeeld is

| Onderdeel | Bron | Bruikbaar | Wat ontbreekt |
|---|---|---|---|
| Boot en bemanning | `previews/whaleboat-svga-boat-cycle/` | Beste basis; laat zich netjes losmaken | Armen bewegen nauwelijks. Jas wisselt vanaf beeld 4, extra man in 5 tot 8, donkere figuur in 8 |
| Zee | `previews/whaleboat-concept-wide.png` | Kleur en penseelstreek voor alle zeeën | Losse golflagen |
| Lucht | Zelfde beelden, gelijk aan het Pequod-dek | Ja | Storm, nacht en mist |
| Omslaan | `previews/whaleboat-svga-states/capsized.png` | Sterk voorbeeld voor de klap | Andere bemanning dan in de roeicyclus |
| Walvis ver weg en duikend | `previews/whaleboat-svga-states/` | Ja | |
| Walvis dichtbij | `assets/whaleboat/whale-sperm-side-alpha-candidate.png` | Ja, na correctie van de blauwe kleur en roze randen | Natte huid, schuim en beweging |
| Pequod uit de mist | `assets/nantucket-harbor.png` | Romp en boeg | Boeg recht van voren |
| Lantaarn | `assets/spouter-inn-common-room.png` | Ja | Queequeg die hem omhoog houdt |
| Queequeg met harpoen | `previews/whaleboat-werp-arm-v01/queequeg-werp-v01.png` | Ja — door de speler gekozen uit twee kandidaten (22-12-2026) | Opstaan, richten, werpen; in `art/` als `queequeg-werp.png` |

## Gekozen

| Onderwerp | Keuze |
|---|---|
| Beeldvulling | Vooral zee; de boot vult ongeveer het onderste derde deel |
| Storm | Grijsgroen tot bijna zwart, met helder wit schuim |
| Walvis | Steeds een stukje: damp, rug, staart, oog |
| Grote momenten | Alles vanuit de boot, zonder tussenbeelden |

## Vaste stijlregels

| Kenmerk | Regel | Basis |
|---|---|---|
| Doek | 1365 × 768, net als de andere scènes | Gemeten |
| Pixelblok achtergrond | Ongeveer 3 schermpixels | Gemeten: circa 2,9 op het Pequod-dek; andere scènes 2 tot 2,9 |
| Horizon in rust | Op dezelfde hoogte als bij het Pequod-dek, rond y = 295 | Gemeten |
| Personages | Fijner getekend dan de achtergrond | Zo is het in de hele game |
| Randen en schaduw | Donkere omlijning, schaduw in vlakke stappen | Bestaande scènes |
| Kleur | Gedempt grijsblauw en verweerd bruin; warm licht alleen uit een lamp | Bestaande scènes |
| Bemanning | Zelfde gezichten en kleren, Queequeg met tatoeages | Bestaande personages |

Plaatsing van boot en walvis in het storyboard is een **aanname**. Ze worden pas vastgelegd na akkoord op de beeldindeling.

## Het licht vertelt het verhaal

| Deel | Lucht | Zee | Accent |
|---|---|---|---|
| 1. Te water | Lichtgrijs met warme horizon | Grijsblauw | |
| 2. Achtervolging | Horizon verliest zijn warmte | Blauwgroen, eerste schuim | |
| 3. Stilte | Vlak grijsgroen | Bijna glad | Lichtgroen water bij de walvissen |
| 4. De storm in | Donkergrijs, mist sluit zich | Donkergroen | Wit schuim |
| 5. "Stand up!" | Bijna zwart | Bijna zwart | Wit schuim en damp |
| 6. De klap | Weg | Alles wit schuim, dan zwart | |
| 7. Lantaarn | Nacht | Zwartblauw | Eén warm lampje |
| 7. Ochtend | Bleke mist | Grijs | Donkere romp van de Pequod |

## Zo blijft doorspelen vanuit de boot haalbaar

Alles bestaat uit losse lagen die we steeds hergebruiken. Zo zijn er geen losse filmpjes nodig.

| Moment | Hoe het werkt |
|---|---|
| Golven | De boot kantelt en zakt, terwijl een golflaag voor de horizon omhoog komt |
| De klap | Je ziet de boot omhoog komen en omvallen, schuim vult het scherm, zwart |
| Lantaarn | Dezelfde boot, vol water en in nachtkleuren. Alleen Queequeg met lantaarn is nieuw |
| De Pequod | De romp groeit in een paar stappen uit de mist. Je springt, schuim, zwart |

## Wat er getekend moet worden

1. **Boot:** droog, met een laag water en volgelopen.
2. **Drie roeiers:** roeislag, moe, bukken, verkleumd.
3. **Queequeg:** roeien, moe, turen, gooien, lantaarn vasthouden.
4. **Riemen, harpoen en zeil:** los van de personages.
5. **Zee:** golflagen in drie sterktes, schuim en spatwater.
6. **Lucht:** één extra brede lucht in vier stemmingen.
7. **Walvis:** damp, rug, staart, oog en flank van dichtbij.
8. **Pequod:** de boeg van voren, uit de mist.

---

## Vergelijking met wat er nu is

Lezen op 22-12-2026. Wat er staat is de code in deze repo, niet de bedoeling.
HOUDEN = werkt en past. AANPASSEN = idee blijft, waarden of vorm veranderen. VERVANGEN = kan niet zo blijven.

## Beelden en maten

| Onderdeel | Nu | Nieuw | Advies |
|---|---|---|---|
| Beeldmaat | `whaleboat-svga-2d-prototype.gd`: `REFERENCE_SIZE 1376 × 768` | zelfde 1376 × 768, boot is precies die breedte | HOUDEN |
| Achtergrond | één schilderij `previews/whaleboat-concept-close.png`, horizon y ≈ 295 | losse lagen, horizon y = 279 in `zee-1.png` | VERVANGEN: de kale achtergrond is nu `art/zee-N.png` |
| Boot | boot staat in het schilderij; `boat-foreground-*-v02` maskers passen niet op de geschilderde boot | `boot.png` als losse laag op de pak, banken en dolken uit pixels gemeten | VERVANGEN, maskers zijn waardeloos geworden |
| Bemanninghoogtes | vergrendeld op 90 / 127 / 184 / 260 px | gemeten in deze boot: 134 / 195 / 277 / 404 px (Queequeg tot roeier 3) | AANPASSEN: verhouding blijft, schaal follows de boot |
| Plaatsen | `CrewStation AFT_STEERING / FOREMOST_OAR / BOW`, harpoeneer aan de voorste riem | zelfde, plus drie roeiers om en om tegenover hun dol | HOUDEN, en de zijden (stuur/bakboord) kloppen met het boek |
| Wisselfase | `harpooneer_station = AFT_STEERING` na een treffer | nog niet gemeten in beeld 6 en 7 | AANPASSEN: hoort bij jacht 2 |

## Walvis en lijn

| Onderdeel | Nu | Nieuw | Advies |
|---|---|---|---|
|fasen| `OBSERVING APPROACH SOUNDING HARPOON_WINDOW TOW EXHAUSTED RESOLUTION` | storyboard 1-7 is dezelfde boog | HOUDEN, beeldnummers erop leggen |
| Roepen | SPOUT, SOUND, TOW, EXHAUSTED; TURN is gedrag | boekbeelden doen precies dit | HOUDEN |
| Afloop | CATCH, CUT, SNAPPED, TOWED, CAPSIZED, ESCAPED | jacht 1 eindigt vast op "raak, dan slag die je omlaat" | HOUDEN, per jacht een deel van de lijst |
| Raakvlak | `WHALE_COLLISION_SIZE_PX 284 × 82`, `TEST_HARPOON_ORIGIN (686,442)`, `TARGET (575,346)` | eigen laag: verre walvis 359 × 89, dichte walvis 1729 × 286, raakvlak nog een voorstel | AANPASSEN: nieuw anker op de eigen laag, pas vast na proefspelen |
| Afstanden | start 24 m, ontsnapping 42 m, lijn 40 m | nog niet gemeten; tempo is voorstel tot het spelbaar feels | AANPASSEN |
| Kenteren | `CAPSIZE_TENSION_THRESHOLD 0.82`, alleen uit de lijn | in het boek ook: de squal Laat je omslaan zonder lijn | AANPASSEN: twee oorzaken, één afloop |
| Timers | 6 / 2 / 5 / 1,25 / 7 / 1,25 / 24 / 4 / 2 s, "graybox tuning defaults" | zelfde spanning, maar nu met golven ertussen | AANPASSEN: tijden zijn startwaarden, proefspelen wijst het |

## Besturing en toetsen

| Nu | Nieuw | Advies |
|---|---|---|
| W/S roeien en remmen, na de stoot inhalen/vieren | zelfde, maar op een ritme in plaats van op duwen | AANPASSEN |
| A/D draait de koers, muis kijkt vrij | zelfde, met de muis op de pc | HOUDEN |
| RMB spannen, LMB stoten | zelfde | HOUDEN |
| Q kapt de lijn, E doorzetten | zelfde | HOUDEN |
| 1/2 bemanning kiezen, MMB verrekijker, H hulp, ESC pauze | jacht 1 heeft één taak per moment | VERVANGEN: uit jacht 1, later terug indien nodig |
| geen HUD, geen ondertiteling | korte kreten op het scherm ("Pull!", "Stand up!") | AANPASSEN: kreten zijn geen meters |
| camera-FOV 95°, yaw ±75°, pitch ±30°, oog 1,4 m boven de doften | zelfde, maar nu 2D: ooghoogte volgt de pak in beeld | AANPASSEN: maten uit de tool, geen 3D-hypothenusa |

## Tests

- `tests/godot-whaleboat-graybox-smoke.gd` en de negen Godot-controles: **VERVANGEN** zodra 2D de run is. Godot 4.8 staat nu niet in deze omgeving, dus liep geen van die controles.
- `node --test tests/*.test.js`: 21 proeven, allen geslaagd. De browser-avontuur-laag blijft onaangeroerd.
- Nieuw hier: `python3 -m unittest discover -s tools/samen-meten/tests` (9 proeven) en een Chromium-loop door de knoppen en de muis.

## Wat er ontbreekt om te bouwen

1. Keus: deze sloep of die van het storyboard. **Door de speler bepaald: deze sloep.**
2. Nieuwe productie-art op de gemeten maten: omslaande boot met grijpende armen, mannelijke armen die riemen vastzetten, de staande worp, de mist, de stormlucht.
3. De vergelijking hierboven doorlopen en akkoord: wat blijft, wat verandert er.
4. Proefspelen van roeien over golven met eenvoudige vormen, dan pas de definitieve art in de game.
   **Er staat een proef: `tools/samen-meten/web/roeicyclus.html`** — de slag in drie houdingen over een
   deining, met de meting ernaast. Bewegen, kijken, en dan beslissen wat er verandert.

# Nieuwe lagen, eerst gemeten, toen getekend

Alle zeven beelden staan nu in `tools/samen-meten/werk/`. Wat er ontbrak, is gemaakt uit art die al in git stond,
op de maten die eerst in het programma gemeten zijn. Lijst met maten en bron: `tools/samen-meten/README.md`.

- Beeld 3: `groen-water.png` en drie `spuit.png`. De walvis zelf is er niet, alleen het verkleurde water.
- Beeld 4: `walvis-dicht.png` (1729 bij 286 px, bodem op de waterlijn), `queequeg-werp.png` (doos 118 × 186,
  lichaam 177 px — hij werpt, dus staat hij niet meer met hangende armen), `harpoen.png` (26 × 303) en
  `regen.png`. Zijn riem ligt nu vast in de dol, blad uit het water, zoals in het boek.
- Beeld 5 is opnieuw gebouwd. De oude `boot-om.png` was een uitsnede uit `capsized.png`: een **volle**
  sloep met daarin drie geschilderde mannen. Daarmee dreven er in dit beeld zeven mensen rond, en geen
  enkele hield iets vast. Dat is de redenen waarom het beeld nergens op sloeg. Nu:
  - `omslag.png`: de kenterende romp, **getekend** op de maten van beeld 1. Boot 1376 px is 8,5 m,
    dus 162 px op de meter. Een sloep die om is geslagen steekt zo hoog boven het water als hij breed
    is: 1,63 m = 264 px. Beide einden in het water, de kiel als hoogste lijn, houtkleur uit
    `weathered-oak-albedo.png`, seewering gemengd met de kleur van `zee-5.png`. Waterlijn op y = 520.
  - vier nieuwe mannen in het water: romp, armen en vuisten uit hun eigen rijfiguur, geknipt op 62%
    (`water_bouw` in `maten.json`), blokken van 2 px zoals de bemanning van beeld 1, de roze contour
    uit de kandidaten weg, een foamkraag waar het water langs loopt en een donker lichaam dat eronder
    verdwijnt. Zij zijn 145 tot 222 px hoog, niet 100 tot 430: een drijvende man steekt 0,73 m uit,
    en 1,15 stap per plaats naar voren. De oude maten kwamen uit de *boot*, waar de man die achterin
    zit dicht bij de camera is en die vooraan ver weg. In dit beeld staan ze allemaal naast de romp.
  - `water-voor` zakt naar y = 470: we kijken hier over de golf heen op de romp, niet ertegenaan.
  - `drijf-plek` volgt die waterlijn en blijft `later` tot het proefspelen.
- Beeld 6: `lantaarn.png` bij de boeg, lichtcirkel van 520 px gemeten in het beeld.
- Beeld 7: de Pequod als vlak uit de pixels, boot en bemanning als in beeld 1.
- Overal open: de boot zelf. Dat is jouw keuze uit het programma.

# Maten van beeld 2, de golf boven je

Gemeten in `tools/samen-meten/art/zee-2.png`, de zee van dit beeld zonder boot:

- De top van de golf komt tot y = 63. De horizon staat op y = 279, de rand van de boot op y = 496.
- De golfmuur loopt van x = 360 tot x = 1350 en is 216 px hoger dan de horizon, 433 px hoger dan de boot.
- De boot staat hier lager dan in beeld 1: bovenkant van de pak op y = 440, 35% van de hoogte.
- De mannen staan in de rekker, niet in de trek. In dit beeld gaan de bladen net het water in.
- De walvis is hier niet te zien. Er staat een punt op zijn plek, achter de golfmuur.
- De donkerste band in de voorkant van de golf ligt 120 tot 330 px onder de rand. Dat is waar het water omhoog krult.

Het programma rekent na: "De golf steekt 433 px boven de rand van de boot uit (grens 300 px)."

## De roeiers in de ongeschonden boot, opnieuw gezet

De speler vond de roeiers in de boot knullig. Dat was terecht, en het zat op vier plekken:

1. **Het blad was opgerekt.** `riem.png` was een detail uit het storyboard: blad plus een stuk schacht.
   Die als riem van 4,9 m over de hele lijn uitrekken gaf een plat roeispaan van 300 px, en een schoft
   van 4 px breed. `riem.png` is nu getekend op echte maten (4,9 m, blad 0,85 × 0,20 m, schacht 0,05 m,
   238 px op de meter), met de as in het midden en de onderste helft van het blad in het water.
2. **De maten van de riem werden los van de tekening gezet.** `breed` was `.13 × hoogte`, een gok. Nu volgt
   de breedte de verhouding van de tekening zelf, dus niets rekkt meer: schoft 13 tot 15 px, blad 49 px
   op de tekening, en in beeld 10 en 36 px bij een man van 404 px hoog.
3. **De mannen stonden verspreid en hun handen raakten de schoft niet.** Ze kregen plaatsen uit het oude
   storyboard (x 560 tot 935), terwijl dolken aan de overkant stonden: de schoft liep dwars door de boot
   en 850 px buiten beeld. Nu: bank, man, dol en riem uit dezelfden meting. De man zit in het midden van
   zijn bank, leunt 0,55 × zijn breedte naar zijn eigen kant, en de riem loopt door zijn vuisten door zijn
   dol, 4 tot 7 graden naar beneden — de oude tekening doet 8 graden, gemeten aan beide bladen buiten de boot.
4. **De handmaat was niet gemeten, maar geraden.** `hand` was met het oog geschat (`.36` tot `.45` van de
   doos) en ging mee bij een wijziging van de fase, terwijl elke fase zijn eigen handen heeft.
   `make_art.py` meet nu per fase waar de vuisten in de cel zitten: huid tussen schouder en heup, de
   donkerste helft daarvan weg (dat zijn broek en laars), en van de rest het laagste deel. Dat staat in
   `handpunt` in `maten.json`, en zitting, dol en riem rekenen ervan af. Daarmee is ook de fase per beeld
   vrij te kiezen: `art/roeier-N-{vooruit,trek,einde}.png` zijn dezelfde kandidaten uit de review-batch,
   nu in drie fases in plaats van twee. De greep eindigt bovendien 5 % vóór zijn handen in plaats van
   10 %: de vorige greep liep door en zette een dwarslat over de boot, dat leest als een leuning.

Een riem van 4,9 m past bij de dichtstbijzijnde man niet in beeld (2780 px). Dan wordt hij tot de rand
getekend; het blad blijft zo zichtbaar, zoals in de oude tekening.

5. **De hoek van de riem hing af van de handmaat in plaats van van de tekening.** Eerst lag de dol op de
   rand boven het uiteinde van zijn bank en ging de riem van handen naar die dol — 0,4 tot 9,2 graden,
   per man anders, dus vier riemen in een waaier. Nu is de hoek het uitgangspunt en de dol het gevolg:
   `raak()` snijdt de riemlijn door de getraceerde rand en zet de dol op dat kruisingspunt. De hoek is
   gemeten in de oude storyboardtekening, op het hout buitenboords aan beide kanten: 8,0 en 9,7 graden.
   De twee dollen die ook echt in die tekening staan, liggen er 6 tot 8 px naast, dus de regel doet wat
   de tekening doet. Nu lopen alle vier evenwijdig en zakken de bladen naar het water, in plaats van er
   boven te zweven.

6. **De werpspiegel zat los van zijn hand.** In beeld 4 begint `harpoen` op (623, 505) terwijl de staande
   Queequeg daar niet is: de spelende hand had hem verplaatst. `harpoen()` zet het ijzer nu op zijn
   rechtervuist, gemeten met dezelfde `vuisten()`-regel — bij een staande figuur hangen de armen, dus is
   zijn band .40-.66 in plaats van .26-.52, en de meting landt op de knokkels van beide handen (0,165 en
   0,763 van de breedte), in de zoom nagekeken.

7. **Het ijzer stond op zijn hangende vuist, want de werparm bestond niet.** De bemanning is expres zonder
   attributen geknipt — `PROMPTS-v04.md` zegt "no boat, bench, oar, rope, harpoon, props" — en
   `queequeg-staat.png` is een figuur van achteren met hangende armen: zijn handpunt valt op (0,805 ; 0,568),
   heuphoogte. Daar kon geen worp uit voortkomen. Er staat nu een eigen stuk:
   `previews/whaleboat-werp-arm-v01/queequeg-werp-v01.png`, twee kandidaten, de speler koos de tweede.
   Met de muis gemeten, niet geschat: magenta keying, grootste vloeiend vlak, donkerste haarcluster als
   kroon — kroon tot zool 1907 px in de kandidaat, terugschaalt op precies dezelfde 177 px als de staande
   figuur (hij verandert van houding, niet van lengte), 2 px blokken zoals de rest van de bemanning, en
   zijn broek naar de broek van `queequeg-staat.png` met dezelfden mask (178,163,147 was te witter dan
   128,89,60). In `art/` heet hij `queequeg-werp.png`: doos 118 × 186, vuist op (0,727 ; 0,025) — een
   kophoogte boven zijn kroon.

   - **`kroon` in `maten.json`**: hoe hoog zijn schedel in de doos zit. Bij hangende armen is de doos zelf
     zijn kroon (0,000), bij de werparm steekt de arm 5,4 % boven de kop uit. `werp_riem()` meet zijn
     lichaam ermee, anders groeide zijn riem met 5 % mee omdat de doos hoger werd — hij werpt, hij groeit niet.
   - **`heuppunt`**: de doos volgt zijn heup, niet zijn armen. Hij gaat 26 px breder, niet lager: voetgrond
     blijft dek (638 → 641), en hij leunt naar achteren, dus zijn kroon zakt 12 px.
   - **`GREEP = 0,35`**: `harpoen()` schuift de hele lijn van de speler zodat die door zijn vuist gaat op
     35 % van de kont. Daarvoor stond de kont zélf op de vuist, alsof hij het ijzer aan het uiteinde vasthield.
   - **`breed` van de harpoen volgt de art**: `maten.json` zegt 26 × 303, dus 24,9 px bij een staaf van
     290 px. De handmaat 13 halveerde het ijzer, precies de fout van de uitgerekte riemen.
   - **En nog een ouder gebrek, uit deze meting voortgekomen:** `art/harpoen.png` was 303 × 26 — liggend
     gebouwd — terwijl `app.js` een riem-achtig stuk in een doos `breed × lengte` langs de as tekent
     (`riem.png` is 49 × 1143, staand). Het ijzer werd daarmee een bruine lap van 25 bij 290 px dwars over
     het dek. De art staat nu, net als de riem, met de kop naar +y.

8. **De tekening stond in een andere slag dan de meting.** `ANKER` koos per beeld een fase en de maten
   (`handpunt`, `bemanning`) komen uit die fase — maar het veld `beeld` van een stuk is bij het *aanzetten*
   bepaald, en die fase is daarna drie keer gewijzigd. Het resultaat: in beeld 1, 2, 4 en 7 droegen alle
   vier mannen een art van de verkeerde slag: een doos die 0,829 (Queequeg, beeld 2) tot 1,204
   (Queequeg, beeld 1 en 7) × hun eigen verhouding was, en een armenstand die niet bij hun handen
   paste. `bouw()`-resultaten hangen nu met `plaatje` de art van de fase aan (beeld 3 en 6 zaten al goed,
   dus die deden niets). Daarmee is het "knullig" van de roeiers voor een deel verklaard: niet alleen de
   riem was verrekt, de man zelf stond in de verkeerde slag.

9. **Het programma meet het nu zelf.** Nieuwe controle in `controles()`: *X staat in de verhouding van
   zijn tekening*, `breed/hoog` van de doos tegen `breed/hoog` van de art uit `art/maten.json`, 3 %
   toegepast, voor de lagen Bemanning, Riemen en Harpoen; bij een riem-achtig stuk tegen `extra.breed`.
   Daarmee is een uitgerekte figuur geen smaakvraag meer maar een rode regel in het beeld. 53 controles
   erbij, 52 groen: de ene rode is Queequeg in beeld 4, die op 0,58 × staat omdat zijn doos nog het
   vierkant van de hangende armen is — één klik van de speler.


 1 vangen (de bladen
vangen net het water), 2 en 3 doorhalen (door de golf, de walvis vlakbij), 4 doorhalen terwijl Queequeg
werpt, 6 doorhalen als de lijn uitloopt, 7 uitlopen met de bladen plat.

Controles bijgezet: `zit tegenover zijn dol` is `zit binnenboord van zijn dol` (absolute afstand tot de
aslijn), want een roeier die in het midden van zijn bank zit, voldeed aan de oude teken niet. De regel
geldt alleen voor riemen, niet voor de werpspieg van Queequeg. `zet_riemen.py` volgt de boot en de dollen
van de speler: de maten komen uit de `boot`-item, een dol van `jij` blijft staan en de riem krijgt zijn
hoek; stukken van de speler worden niet overschreven, behalve een dol die buiten het beeld valt — daar
biedt de agent een plek voor en de speler kiest, als strijd. Plek en oordeel gaan in twee baten weg, want
een geweigerde goedkeuring mag geen verplaatsingen vernietigen. Nieuwe actie `extra` in het programma, om
maten na te zetten zonder het onderdeel opnieuw te maken.

Laatste meting: 14 unittests OK, 197 van 202 meetkundige controles groen. De vijf die over zijn: vier in
beeld 1 op stukken die de speler zelf verplaatst heeft (boot naar linksbeneden, bakboord verschansing
buiten beeld, twee dollen) en één in beeld 4 — `Queequeg heeft zijn riem in handen`, het ijzer, dat wacht
op dezelfde klik als zijn doos. Nagebootst (de twee strijd-aanbiedingen toegepast op een kopie van het
dok, niet weggeschreven) wordt beeld 4 dan 23 van 23 groen. Chromium-beeld 4 zonder console-fouten; de
werparm staat er in de smalle doos, dus geknepen, totdat de speler kiest. De hang zelf is nagebootst in
een PIL-composiet naar de regels van `app.js` (`.cache/s/werp-hang.png`): het ijzer gaat door de gemeten
vuist, de riem rust in de dol.

## Keuze van de sloep — door de speler

Beeld 1, onderdeel `boot`: **"Ja, deze sloep"** (22-12-2026). De speler gaf dit in de chat; ik heb het door zijn eigen kant van de API in het programma gezet, niet door de agent-sleutel. Daarmee is de vraag gesloten en staat zijn naam eronder.

## Fase per beeld — goedgekeurd door de speler

Beeld 1 en 7 op `vooruit` (bij het uitvaren vangen de bladen net het water; aan het eind glijdt de boot uit,
bladen plat), beeld 2, 3, 4 en 6 op `trek` (volle slag: door de golf, de walvis vlakbij, werpen, lijn
uitlopend). De indeling is van de agent en staat in `ANKER` in `tools/samen-meten/zet_riemen.py`; de speler
schreef **"akoord"** (22-12-2026). Daarmee is de vraag gesloten en is de binding vast: `zet_riemen.py`
hangt de art van die fase aan elke man (`plaatje`) en meet hand, dol en riem in dezelfden art. Verandert de
fase, dan bewegen tekening én metingen samen — nooit een van beide alleen.

## Beeld 1: de boot is een verschoven kopie van beeld 7 — vijf aanbiedingen staan

De vier rode lijnen in beeld 1 leken losse gebreken; samen zijn het één oorzaak. De hele assemblage
(boot, banken, mannen, lijn, harpoenvork) staat op precies hetzelfde onderlinge verband als beeld 7,
met als verschil een zuivere verschuiving van **405,7 px naar links** (de `boot`-doos is in beide
beelden 1376 × 476 px). Maar de art is 1376 px breed op een beeld van 1365: *doorlopen tot de randen*
kan deze doos alleen midships, en die controle is in beeld 1 dus noodzakelijkerwijs rood. De twee
dollen links vielen daardoor helemaal buiten beeld (onbereikbaar om te klikken) en `sloep.bouwen()`
klemde het blad van roeier 1 op de beeldrand vóór zijn eigen dol — vandaar de 180°-knik die geen enkele
klik kon opruimen.

Het aanbod staat in vijf delen, want de boot en de vier dollen zijn stukken van de speler:

- `boot` → `[[-5, 452,9], [1371, 929,1]]`: zijn eigen maat en hoogte, alleen x terugschuifend naar het
  midden, net als beeld 7.
- `dol-queequeg`, `dol-stuurboord-achter`, `dol-bakboord-voor`, `dol-roeier-3` → **+405,7 px in x**, dezelfde
  vierkante dol op dezelfde plek op de rand; de twee linker dollen komen daarmee terug in beeld.

Bewezen op een verse wegwerpkopie van het werk (8199, één schrijver, echte art en gereedschap): vijf
kliks "de agent" → `zet_riemen.py 1 --doen --akkoord` → **33 / 33, rood [], banners []**. De herbouw
schrijft de vier dollen meteen op de getraceerde rand (`doft-4`, `roeier-3` en de riemen mee), de knik
van roeier 1 verdwijnt: 636,7 → 305,3 → 40,0 met breed 25,8 uit de art van 49 × 1143. Chromium-screenshot
van die eindstand: de boot vult de onderkant rand-tot-rand, beide gijpen stromen weg, alle vier de bladen
zijn te zien, de walvis spoot vrij rechts, `fouten []`.

Voor jou zijn het dus **vijf kliks**, niet meer: de vier dol-aanbiedingen die bij de herbouw opdoemen,
hoef je niet te kiezen, want de agent mag eigen stukken schrijven en de dollen zijn op dat moment geen
eigen stukken meer. De volgorde maakt niet uit — elk aanbod blijft staan tot je klikt.

Nieuw in `zet_riemen.py`: `--url` (het gereedschap kan tegen een wegwerpkopie praten) en de regel dat
een **in beeld staande dol van de speler** die door een bootverzet meer dan 60 px van de nieuwe rand
af komt te staan een aanbod krijgt in plaats van overgeslagen te worden. Test: `test_zet_riemen.py`
(9 stuks, oa `test_een_verzette_boot_biedt_zijn_dollen_aan`).

## De skaal van de werparm in beeld 4 — aanbod staat, wachten op één klik

De speler sjouwde Queequeg na die aanboden naar **98 × 268 px** — hij koos dus een veel groter lichaam dan
de vergrendelde maat van deze boot (staand 177 px; zijn zittende doos is 134 px, de naaste roeier 277 px).
De verhouding bleef tóch scheef: 98/268 = 0,366 tegen 118/186 = 0,634, dus **0,58 ×** — dezelfde knijp,
alleen hoger. Daarom biedt `werp_man()` nu twee dingen niet meer aan, maar één: `_werp_vorm()` houdt
**zijn hoogte en zijn heup** aan en rekent alleen de breedte uit de art (268 × 118/186 = **170 px**). Een
figuur van de speler groter of kleiner maken is zijn besluit; een tekening in de verkeerde verhouding
tekenen is een meetfout.

Op een wegwerpkopie van het werk (poort 8199, art en gereedschap van de echte set) zijn beide kliks
doorgespeeld: doos 170 × 268, ijzer 617,461 → 898,391 — **32 van 32 controles groen**, `banners: []`,
Chromium `fouten []`. Gekeken op native grootte: hij staat recht, de schoft gaat door zijn opgeheven vuist
en de kop van het ijzer wijst naar de walvis. Wat de kopie wél laat zien is dat hij op 268 px bijna net
zoo groot is als de voorste roeier (277 px), terwijl hij het verst weg staat — de dieptewerking van dit
beeld rust op 134 / 195 / 277 / 404. Beide keuzes staan open — zijn maat van 268 px, of de vergrendelde
177 px — en de tool biedt alleen de vorm aan, nooit zijn maat.

## Hoe de aanboden verdwenen — en nu blijven staan

Queequeg stond daar op **0,579 × de verhouding van zijn eigen tekening** (doos 65 × 177 bij een art van
118 × 186). Niet omdat hij die plek koos, maar omdat zijn sleepactie het aanbod van de agent *opruiemde*:
`zet` van `jij` popte `strijd` weg, dus de banner verdween zonder dat er iets gekozen was — drie keer om.
Het programma houdt dat aanbod nu vast tot `kies` komt; een sleep is een plek, geen vonnis (test
`test_slapen_van_de_speler_houdt_aanbod_van_de_agent`).

De hele handeling is doorgespeeld op een **kopie van het werk** (poort 8199, art en gereedschap van de
echte set), niet op jouw document: sleep `queequeg` → aanbod blijft staan, twee keer `kies: de agent` →
doos 118 × 186 rond dezelfde heup, ijzer 605,480 → 886,410, **32 van 32 controles groen**, Chromium zonder
console-fouten. Gekeken op 2 × zoom in het echte renderprogramma: hij staat recht, de schoft gaat door zijn
opgeheven vuist en de bladzijde van zijn broek rolt zoals in de staande figuur. De kopie is weggegooid; in
jouw document (beeld 4, rev 67) staan de twee aanbiedingen en is nog niets gekozen. Het ijzer hangt overigens
al goed (0,5 px van de gemeten vuist, breedte 24,9 uit de art) — het is alleen de vorm.

## Maten van beeld 1

De plek van sloep, bemanning, riemen, walvis, golven, harpoen en lijn staat in `tools/samen-meten/werk/beeld-1.json` en `werk/beeld-2.json`. Bekijken en verschuiven kan met `tools/samen-meten/`. Bij verschil met het storyboard gelden deze maten.

- Zichtbaar zijn vier mannen: Queequeg en drie roeiers. Jij bent Ishmael en ziet jezelf niet.
- De mannen zitten om en om, elk tegenover zijn eigen dol.
- De sloep is nu `previews/whaleboat-staging-redesign/v01-empty-boat.png` met de losse bemanning uit `previews/whaleboat-svga-rebuild/`. **Wacht op jouw keuze.**
- Twee dollen moeten er nog bij getekend worden: die van Queequeg en van roeier 3.

---

# Proefspelen: de slag gaat bewegen

Het vierde punt hierboven — proefspelen met eenvoudige vormen — vraagt beweging, en beweging kun je
niet meten door te staan. `tools/samen-meten/web/roeicyclus.html` (knop rechtsboven in het programma)
haalt de drie houdingen van één slag uit `zet_riemen.bouw()`, precies zoals die naar het werk zouden
gaan, en laat de boot erover stuiten. De route `GET /api/roeicyclus` **leest alleen**; het revisienummer
van het beeld blijft wat het is, en de test houdt dat tegen.

Wat de eerste ronde zegt, met 40 px deining over 2600 px golflengte:

Beeld 5 ontbreekt: daar ligt de sloep om, dus roeit niemand. Queequeg telt in beeld 4 niet mee — hij
staat en werpt, en zijn doos blijft zoals de speler hem gezet heeft.

| Beeld | Blad boven water | Diepst droog |
|---|---|---|
| 1, De achtervolging | roeier 3: 10 % van de tijd | 13 px |
| 2, Golf boven je | roeier 3: 10 % | 14 px |
| 3, Stilte | roeier 3: 10 % | 14 px |
| 4, De walvis komt boven | roeier 3: 10 %, roeier 1: 3 % | 14 px, 1 px |
| 6, Lantaarn | Queequeg: 25 % | 6 px |
| 7, De Pequod | Queequeg: 25 % | 6 px |

De boot kantelt overal 2,8° — die hangt alleen aan hoogte en lengte van de golf, niet aan het beeld.

Twee dingen vallen op. Roeier 3, de man die het dichtst bij jou zit, is in de vier roeiende beelden de
zwakste: zijn riem loopt door tot de beeldrand, dus zijn blad staat het verst van de as en de deining
tilt het eerst uit het water. En in beeld 6 en 7 is het Queequeg, want daar roeit hij aan de andere
kant en langer. De gemeten golflijnen van een beeld zijn overigens de muur van een brekende golf — geen
deining waar je op stut. Die twee lopen niet door elkaar: de hoogte op de knop is altijd een proefwaarde.

En nog een les uit het kijken: de twee bovenste roeispanen hoorden *achter* de onderste roeiers te
liggen, niet ervóór. Het meetprogramma deed dat al op de volgorde van de items, de proefspeelpagina
werkte per laag en zette een verre riem over een dichte schouder. Op de vraag van de speler heen tekent ook daar alles
van ver naar dichtbij, man per man — de dieptevolgorde van `bouw()` is de volgorde van het beeld. Gemeten,
niet beloofd: met een diff in de browser (riem verbergen, silhouetpixels van de nadere mannen vergelijken)
was dat 2080 px tekenende riem over een lijf, nu 18 px; het meetprogramma zelf stond al op 13 px. De
volgorde is vastgelegd in `test_werk_getekend_van_ver_naar_dichtbij` en `test_cyclus_volgt_dezelfde_diepte`.

Of 10 % droog speelt als knullig, of juist als het ademen van de boot, is kijken en spelen — geen
rekensom. Dat is jouw beurt: `roeicyclus.html`, beeld 1, en dan de hoogte optrekken tot het blad loslaat.

# Voor later

- **Gamecontroller:** pas nadat het met toetsenbord en muis goed speelt.
- **Bloed en de dood van de walvis:** beslissen we bij jacht 2.

# Wat hierna komt

1. Jij keurt de beeldindeling in het storyboard goed of past hem aan.
2. Vergelijken met wat we al hebben: per onderdeel houden, aanpassen of vervangen.
3. Een ruwe speelbare versie van deel 2 (roeien op de golven) met simpele vormen. Als dát niet leuk is, heeft tekenwerk geen zin.
4. Maten vastleggen en daarna de echte art maken, per onderdeel ter goedkeuring.
