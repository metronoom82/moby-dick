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
| Queequeg met harpoen | Niets gevonden | | Opstaan, richten, werpen |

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

## Nieuwe lagen, eerst gemeten, toen getekend

Alle zeven beelden staan nu in `tools/samen-meten/werk/`. Wat er ontbrak, is gemaakt uit art die al in git stond,
op de maten die eerst in het programma gemeten zijn. Lijst met maten en bron: `tools/samen-meten/README.md`.

- Beeld 3: `groen-water.png` en drie `spuit.png`. De walvis zelf is er niet, alleen het verkleurde water.
- Beeld 4: `walvis-dicht.png` (1729 bij 286 px, bodem op de waterlijn), `queequeg-staat.png` (177 px hoog,
  1,56 × zijn zittende maat, van achteren), `harpoen.png` (303 px, punt in zijn hand) en `regen.png`.
  Zijn riem ligt nu vast in de dol, blad uit het water, zoals in het boek.
- Beeld 5: `boot-om.png` op een onrustige zee, vier mannen als `*-water.png` (bovenste 58% van hun figuur)
  en `golf-voor.png` als water dat over je heen komt. **Tijdelijke art**: de omslaande boot wordt nieuw
  getekend op deze maten, en de mannen in het water hebben dan armen die iets vasthouden.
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

## Maten van beeld 1

De plek van sloep, bemanning, riemen, walvis, golven, harpoen en lijn staat in `tools/samen-meten/werk/beeld-1.json` en `werk/beeld-2.json`. Bekijken en verschuiven kan met `tools/samen-meten/`. Bij verschil met het storyboard gelden deze maten.

- Zichtbaar zijn vier mannen: Queequeg en drie roeiers. Jij bent Ishmael en ziet jezelf niet.
- De mannen zitten om en om, elk tegenover zijn eigen dol.
- De sloep is nu `previews/whaleboat-staging-redesign/v01-empty-boat.png` met de losse bemanning uit `previews/whaleboat-svga-rebuild/`. **Wacht op jouw keuze.**
- Twee dollen moeten er nog bij getekend worden: die van Queequeg en van roeier 3.

---

# Voor later

- **Gamecontroller:** pas nadat het met toetsenbord en muis goed speelt.
- **Bloed en de dood van de walvis:** beslissen we bij jacht 2.

# Wat hierna komt

1. Jij keurt de beeldindeling in het storyboard goed of past hem aan.
2. Vergelijken met wat we al hebben: per onderdeel houden, aanpassen of vervangen.
3. Een ruwe speelbare versie van deel 2 (roeien op de golven) met simpele vormen. Als dát niet leuk is, heeft tekenwerk geen zin.
4. Maten vastleggen en daarna de echte art maken, per onderdeel ter goedkeuring.
