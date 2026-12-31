# Onderzoek: `3d-moby-dick-hunting-game` uit de Drive — en wat wij eraan hebben

**Bron:** Google Drive-map *Moby Dick — Handoff* (`1cGukWp6vPGnwfg2Z5qjun-oWmo3oztUO`).
Twee archives, allebei vandaag (30-12) geüpload: `3d-moby-dick-hunting-game.zip`
(`1-sQkzs9etRpiFcDuSuBsbOZTaAXHN9c3`, 215.039 B, 22:03 UTC) en `3d-moby-dick-hunting-game (1).zip`
(`1NUHj4WdTg9Q2hMNg1bYpO_lWXd_eypNW`, 317.393 B, 22:57 UTC). **Beide versies staan in deze repo niet
getrackt** — de unzip-kopies leven in het genegeerde `.cache/m3/A` en `.cache/m3/B`.

**Wat het is:** een 3D-walvisjacht in React 19 + Vite 7 + Tailwind 4 + **three.js 0.188**, volledig
**procedurueel**: geen PNG's, geen modellen — de romp, de walvis, het zeil, het hout, het schuim en het
geluid worden allemaal in code opgebouwd. Titel in de verso: *Moby Dick — De Witte Walvisjacht*,
interface in het Nederlands, `vite-plugin-singlefile` bouwt één los HTML-bestand.

| Bestand | Regels | Wat het doet |
|---|---|---|
| `src/game/WhalingGame.ts` | 2232 | hele spel-lus: invoer, boot, walvis, lijn, camera, weer, deining, HUD |
| `src/game/models.ts` | 1500 | lofting van de sloep, de Pequod, de walvis, zee, see stacks, meeuwen, regen, bliksem |
| `src/App.tsx` | 1280 | menu, HUD, banners, knoppen, touch-toetsen |
| `src/game/audio.ts` | 533 | alles WebAudio, synthesised |
| `src/game/textures.ts` | 199 | canvas-textures: hout, zeil, walvishuid, schuim |
| `src/game/types.ts` | 65 | de interfaces: fases, camera's, HUD-staat, touch-invoer |

## Wat erin zit, en waar het precies staat

- **Een enkele golffunctie voor alles.** `getOceanHeight(x, z, t, scale)` (`models.ts:56`) is een som van
  vier sinussen (frequenties 0,082/0,135/0,23/0,34, amplitudes 0,56/0,32/0,18/0,09, eigen tijdssnelheid
  per golf). De boot, de walvis, het schuim en de camera samples dezelfde functie: de boot drijft er
  dus werkelijk op, en de camera volgt hem voor 0,55 × van die hoogte (`WhalingGame.ts:1935`).
- **De sloep is een gefreesde romp uit stations** (`models.ts:275-470`): 7 dwarsdoorsneden op
  z = −5,5…+5,5 m (romp 11 m), halve breedte 0,08…1,54 m (boord 3,08 m), boordhoogte 0,84…0,98 m,
  kielzaking 0,88 m. Riemen op **vier** stations: z = −2,8 / −1,0 / +0,9 / +2,7 m, om en om van zijde,
  bijbehorende boordbreedte 1,30 / 1,48 / 1,48 / 1,30 m. Schoot op **0,84 m** hoogte, riemschaft
  **3,85 m** (cylinder 0,036→0,046), blad 0,24 × 1,05 m, 0,96 rad schuin. Zittende man: zitvlak op
  0,48 m, kruin met pet op **≈1,50 m**.
- **Walvis-ASM met zes staten:** `swim · flee · breach · tail · submerge · ram`
  (`WhalingGame.ts:141`, uitwerking op regels 1281-1420). Hij vlucht in een boog om de boot, duikt pas na 14 s
  afkoeling en op >26 m afstand, en zijn kop-open-beweging en staartslag zijn eigen animatietakken.
- **Lijnbeheer** (`WhalingGame.ts:1070-1108`): spanning is een functie van afstand
  (`(dist/46)*62`, +22 als hij vlucht, plafond 92); vooruit roeien **verhoogt** spanning met 13-16/s,
  achteruit **laten vieren** doet −32/s; bij **96%** knapt het touw (−20 romp, schok, lijn los).
  Lanceer met `E`, snijd door met `Q`.
- **Escalatie op gezondheid, niet op tijd** (`updateDayStage`, `WhalingGame.ts:964`): dag 2 bij ≤68, dag
  3 bij ≤34, met scheepsbel, banner en een citaat uit het boek. Weer: `sunset · storm · fog`.
- **Vier camera's** (`updateCamera`, 1841-1949): `chase`, `helm`, `prow`, `crowsnest`, plus `V` om tussen
  sloep en Pequod te springen en `C` om rond te kijken. Helm = **6,4 m achter het rompcenter, 3,2 m hoog,
  fov 63°**. De camera-code kent een apart Portrait-vs-landscape-tak (`aspect < 0,84`) met eigen
  afstand en fov — mobiel-denken.
- **Gevoels-laag:** `waterOnLens` bij snelheid >14 knoop, bliksem, `cameraShake`, `hitstopTimer`,
  `damageFlash`, Foam-sprites, plonsdeeltjes, meeuwen, zee-zuil, regen. Banners en citaten in het
  Nederlands, met een geel/rood/gouden toon.

## Versie A → versie B: wat de maker toevoegde

A (1096 regels) is één jacht: `chase/helm/crowsnest`, romp + walvis-gezondheid, geen toon. B (2232 regels)
voegde toe: **touw/tether en spanning**, de **lans**, **dagfases**, **weer**, **radar**, **water op de lens**,
**bliksem**, de **prow**-camera, **schip-wissel**, **moeilijkheid** (easy/normal/hard = 0,72/1,0/1,35 schade)
en **touch-invoer**. Dat is precies de volgorde waarin wij ons eigen plan ook opbouwen: eerst roeien en
gooien, daarna de lijn.

## De getallen die we kunnen lenen

| Maat | 3D-referentie | Wij ( pixels, `werk/beeld-1.json`) |
|---|---|---|
| romplengte | 11,00 m | 1376 px (het hele doek, boeg en spiegel net binnen de rand) |
| boordbreedte | 3,08 m (1:3,57) | niet gemeten — ons zijaanzicht verbergt de breedte |
| bank-stations | 24,5 / 40,9 / 58,2 / 74,5 % van de romp | 53,7 / 46,8 / 56,1 / 42,8 % van het rompvak (kruislings, want ons rompvak is geen kiellijn) |
| schoot-hoogte | 0,84 m boven de kiel | dol op 618…671 px (210…255 px boven de bodem van het rompvak) |
| riem | 3,85 m, blad 0,24 × 1,05 m | 1143 px (riem.png 49 × 1143) |
| zittende man | kruin 1,50 m | dozen 134 / 195 / 277 / 404 px |
| diepte-verloop | 1 : 1,24 : 1,67 : 2,49 (1/afstand, camera 6,4 m achter rompmiddepunt) | 1 : 1,46 : 2,07 : 3,02 |
| riemslag | `sin(oarCycle)·0,42` (0,52 in sprint), lijf-leun `·0,24` rad ≈ 13,7° | drie poses, schermhoek 8°, heupanker 0,56 |

Twee dingen vallen op, en beide zijn een besluit en geen fout:

1. **Twee ankers, 2,15 × verschil.** Veranker je op de romp (1376 px = 11 m → 125 px/m), dan is hun riem
   482 px en hun zittende man 188 px. Veranker je op de man (404 px = 1,50 m → 269 px/m), dan is hun riem
   **1037 px** — binnen 10% gelijk aan onze 1143 px — en hun romp 2963 px, twee keer zo breed als ons
   doek. Onze riemen kloppen dus met de *mensen*, en onze *boot* is 2,2 × ingekort. Dat ís de SVGA-truc
   (persoon groot, boot als kozijn), maar de 3D-referentie maakt hem zichtbaar als getal: tot nu toe
   voelden we alleen dat de verhoudingen ruzieden.
2. **Ons diepte-verloop is 1,21 × sterker dan hun helm-lens** (3,01 × van verst naar naakt tegen 2,49 ×).
   Wil je het meten in plaats van voelen: projecteer hun vier banken door hun camera en vergelijk met
   134 / 195 / 277 / 404. Het verschil is klein genoeg om te kloppen als stijl, groot genoeg om één
   bank-positie te verklaren.

## Hoe we dit kunnen gebruiken

1. **Golvewiskunde lenen voor onze deining.** Ons `golflijn()`/`opdeining()` in `roeicyclus.js`
   gebruikt één sinus met hoogte- en lengteknop. Hun `getOceanHeight` is hetzelfde idee met vier sinussen,
   elk met eigen frequentie en eigen tempo, en één schaal die de boot, de walvis én de camera delen. Dat is
   precies wat wij kwijt zijn: *het water ademt maar de boot kantelt te eenvoudig*. Overnemen als een
   som van golven, met dezelfde schaal voor boot, riem en spatten, en de knop wordt één factor `scale`
   in plaats van een amplitude. **Geen 3D voor nodig, geen stijlverandering.**
2. **Romp-stations als maat voor wat er nog getekend moet worden.** De twee dol-lijnen van Queequeg en
   roeier 3, en "de boot zelf" per beeld, zijn nu plekken die we uit het schilderij rolden. Hun lofting
   (11 m, stations op 1,8 m afstand, schoot op 0,84 m, boord 1:3,57) is een *onafhankelijke* beschrijving
   van hetzelfde vaartuig: een tweede mening over waar een dol hoort en hoe hoog een boord is. Geen
   3D-asset, wel een controle.
3. **Jacht 2 is daar al half gebouwd.** Ons plan voor *de lijn* — vieren, vasthouden, inhalen, de duik,
   de aanval, de genadestoot — staat bij hen als code: spanning als functie van afstand, roeien verhoogt,
   vieren verlaagt, 96% = knappen, `E` lans, `Q` doorsnijden, escalatie op gezondheid. Dat zijn geen
   mystieke waarden, het is een *speelbaar begin* om tegenover te zetten; en het laat zien dat de
   spannings-as (afstand, niet tijd) de juiste as is.
4. **Een lens om naar te kijken, niet naartoe te werken.** Hun helm-camera (6,4 m achter het midde van de
   romp, 3,2 m hoog, fov 63°) is meetbaar hetzelfde standpunt als onze "achterin, over de bemanning heen".
   Wil ooit twijfel zijn over een beeldindeling, dan kun je dat standpunt namaken en meten wat er in 1365
   × 768 had moeten passen — de uitslag vertalen we terug naar pixels, niet naar 3D.
5. **Gevoels-lijst om af te werken.** Hittestop bij een rake worp, camera-shake bij de klap, schuim-
   sprites op de inslag, witte flare bij bliksem, spantoon die hoger wordt met de spanning, citaten uit
   het boek als banner. Dit zijn 2D-beslissingen, geen 3D-beslissingen, en ze passen bij het "de zee wint"
   moment van ons beeld 6.
6. **Wat we er níet aan hebben:** de artstijl. Hun beelden zijn gladde `MeshStandardMaterial` met
   sun-specular, lens-effecten en 3D-diepte — precies hetgene onzes stijlbief afwijst. En hun
   doel botst: daar win je door de walvis te doden (gezondheid naar 0), terwijl jacht 1 bij ons juist verliest
   om te winnen: de harpoen schampt, de boot slaat om, de walvis ontsnapt. Hun HUD (romp%, uithouding,
   touwspanning, radar, combo) is de tegenpool van onze regel "gevaar zonder meetertjes" — nuttig als
   tegen-voorbeeld, niet als voorbeeld.

## Zelf bekeken

De demo draait in deze sandbox op haven **8140** (vite dev, `0.0.0.0`, `allowedHosts`), en staat in de
levende voorvertoning. `npm ci` duurde 7 seconden, 104 pakketten. Ik heb hem **niet gespeeld** — er is
in deze sandbox geen chromium meer, dus alles hierboven staat uit het *lezen* van de code, met
regelverwijzing. Een visueel oordeel (hoe leest hun licht, hoe leest hun meeuwen) moet nog.

## Bron en behoud

De zips staan alleen in de Drive; de uithaalkopies in `.cache/m3/` zijn genegeerd en verdwijnen met de
sandbox. Wil je ze bewaren, zet ze dan in de repo of in de handoff-map — anders is dit onderzoek bij een
nieuwe sandbox opnieuw te doen. De regels en getallen hierboven staan wél in dit bestand, zodat het
antwoord blijft staan.

## Onze artstijl over hun 3D-romp — de proef

`tools/samen-meten/stijlproef_3d.py` haalt hun gefreesde romp door de vier stijlwetten van onzes eigen
stijlbrief, op ons doek, zonder GPU:

| Wet | Hoe hij hier is toegepast |
|---|---|
| blokken van ±3 schermpixels | berekend op 455 × 256, nearest opgeschaald ×3 naar 1365 × 768 |
| schaduw in vlakke stappen | Lambert helderheid in 4 stappen, geen verloop |
| donkere omlijning | Randen die maar bij één vlak horen (silhouet) in `(38, 27, 22)` |
| gedempt palet | 24 kleuren, afgelezen uit `art/boot.png` + `art/zee-1.png`, zonder dithering |
| personen fijner dan de achtergrond | Bemanning en riemen op native pixelmaat, als losse laag eroverheen |

Resultaat (`.cache/s/stijlproef-3d-in-svga.png`): de *wetten* werken, de *uitkomst* is nog niet onze stijl.
Het leest als een vlakke vector-uitknipping: geen penseelclusters, geen waterlijn, geen schuim, en mijn
camera stond buiten de boot terwijl ons kijkpunt erin is. Conclusie: 3D deugt als **onderleg en maat**,
niet als eindbeeld. De stijlbrief zegt dat ook letterlijk — "geen primitieve 3D-geometry als vervanging
voor de geschilderde look".

### Terugneming: de "aspect 2,03"-redenering was onjuist

In commits `a592c3c`–`d92ce32` stond dat `boot.png` "aspect 2,03 heeft tegen de doos 2,89, want de
tekening is een zijaanzicht vanaf een te hoog standpunt". **Dat klopt niet.** `boot.png` is geen
zijaanzicht maar een kijkpunt *vanuit het schip*: een een-puntsperspectief-binnenboord, boorden die
naar voren samenkomen, vier banken in verkorting, vloerplanken, kroling en klos op de vloer. De 678 px
hoge alpha-bbox was geen bootmaat — de onderste 183 rijen zijn over de volle breedte ondoorzichtig en
vallen in elk beeld buiten de doos (doos-onderkant y 928 op een canvas van 768). Zet die alinea uit
hoofde; wat hieronder staat is wél gemeten.

### De plaat draagt een eigen camera, en die is consistent

| meetpunt | waarde |
|---|---|
| boordlijnen gefit (rijen 100–584), links helling −1,407, rechts +1,404, resten ±15 en ±12 px | snijden in **x 684, y 83** — 49,7 % van de breedte, 10,9 % van de hoogte |
| vier banken gedetecteerd op plaat-r 234 / 291 / 372 / 494, breedtes 376 / 529 / 749 / 1078 px | verhouding breedte : hoogte-t-o-v.-de-horizon = 2,489 / 2,547 / 2,590 / 2,623 → spreiding **2,2 %** |
| die banken opgelost op hun rompdata (`modellen.ts`: z −2,8 / −1,0 / +0,9 / +2,7 m, 2×halfboord 2,60 / 2,96 / 2,96 / 2,60 m), vier vrije parameters | **brandpunt 1220 px = verticale fov 34,9° · knik naar beneden 0,0° · oog 1,05 m boven de banklijn · kijker op z = 5,7 m (op het achterschip)** |
| rest over 8 meetpunten | 8 % gemiddeld; bankposities tot 17 px ernaast, breedtes binnen 3 % |

Drie dingen vallen hierin. **(1)** De plaat is geen stijlingreep zonder lens: hij is naaldgatconsistent,
met een rechte (ongeknikte) ooglijn. **(2)** Het brandpunt dat onze tekening vraagt is **35°, niet hun
63°** — elke projectietabel die hierboven met 63° is gerekend, dus ook de rij "oog van Ishmael → 3,09",
moet voor onze plaat door een 35°-lens. **(3)** De absolute maten (oog 1,05 m, kijker op z 5,7 m) gelden
alleen zódanig dat hun 11 m-romp de onzes is; fov en knik zijn maatloos en gelden altijd. Merk op dat de
plaat de vier banken behandelt alsof het schip overal dezelfde boordbreedte heeft, terwijl hun romp 14 %
varieert — vandaar de 17 px rest.

### De echte fout zit in de plaatsing, niet in de schaal

Voor een rechtstreekse blik moet de horizon van een binnenboord-plaat samenvallen met de `Horizon` van
het frame. Die staat in alle zeven beelden op **y 279** (groen gemeten meetpunt). De plaat-horizon landt
op `y0 + 83 × schaal`:

| beeld | doos-top | y-schaal | plaat-horizon | te laag |
|---|---|---|---|---|
| 1 | 452 | 0,620 | 503,5 | **224,5 px** |
| 2 | 440 | 0,620 | 491,5 | 212,5 px |
| 3 | 420 | 0,620 | 471,5 | 192,5 px |
| 4 | 470 | 0,620 | 521,5 | 242,5 px |
| 6 | 430 | 0,620 | 481,5 | 202,5 px |
| 7 | 440 | 0,620 | 491,5 | 212,5 px |

In géén enkel beeld komt de tekening op de horizon van haar eigen frame te liggen; overal 190–240 px te
laag. Daarom lezen de banken als losse planken die boven het water hangen: de boot kijkt 224 px lager dan
de zee waar hij in drijft. Twee losse ingrepen, beide zuiver:

1. **Plaatsen** (raakt geen pixel van de art): `y0 = 279 − 83 × schaal` → bij de huidige 0,620 een
   doos-top op **228** in beeld 1, dus 224 px omhoog. De 18 onderdelen die aan de boot hangen (banken,
   bemanning, dollen, riemen) verplaatsen mee — dat kan de tool al, het logboek kent "Boot: verplaatst
   (en 18 onderdelen die erbij horen)".
2. **Gelijk schalen**: de huidige x 1,00 / y 0,620 is een anamorfische klem — die vermenigvuldigt het
   oog van de plaat (1,05 → 0,65 m) en zet de fov op 52° in de hoogte, terwijl de breedte op 35° blijft.
   Gelijk op 0,620 (853 px breed) of 1:1 op de plaat en dus doos 1376 × 768, dan top op **196**. De
   overdrachtsdocs in de Drive noemen 1376 × 768 het native canvas voor whaleboat-/SVGA-platen én zetten
   "herhaaldelijk schalen/trimmen zonder vaste canvas- en alpha-contracten" op de lijst van
   mislukkingen; de doos van 476 px gaat dus in tegen hun eigen geschreven conventie.

Bewijsbeeld: `previews/whaleboat-3d-stijlproef/plaat-camera.png` — boven de stand van zaken, onder het
1:1-voorstel met de horizons in één lijn en de banken van hun romp (gele balkjes) door de teruggewonnen
lens eroverheen gelegd. Ik verzet en skaal niets zonder zijn woord: boot-art en vergrendelde stations
staan in dezelfde docs als beschermd genoemd.

## Wat dit voor de vraag "kunnen wij onze artstijl hiermee gebruiken" betekent

De richting is omgekeerd aan wat ik eerst stelde. Niet onze art onder hun camera leggen, maar **hun
camera op onze lens zetten**: fov 34,9°, oog 1,05 m boven de banklijn, kijker op het achterschip, en de
horizon van de render op y 279 van het frame. Daarmee wordt de 3D-demo een maatlat die onze plaat
bevestigt in plaats van ontkracht: zijn romp past door onze fov, zijn bankstations (24,5 / 40,9 / 58,2 /
74,5 % van de lengte) vallen op de plekken die onze tekening al toont, en zijn golfveld
(`getOceanHeight`, vier sinussen, één schaal voor boot, riem, spatten en camera) kan eronder door zonder
dat we aan de streek hoeven te zitten.

Onze stijlwetten (vlakke schaduwtrappen, paletkwantisering, silhouetrand) werken op om het even welke
geometrie en zijn er zonder three.js en zonder GPU doorheen gegaan — maar de *streek* is niet te lenen:
de proef las als een vlakke vectoruitknipping zonder penseelclusters, waterlijn of schuim. Eindbeeld: onzes.
Meetinstrument en onderleg: hun 3D. En de boot-romp zelf: 35°, niet 63°.

### Resten die we nog niet gemeten hebben

| wat | staat |
|---|---|
| detailverlies door tekenwegen, RMSE op `art/boot.png` | knijp 1376→476 bilinear **3,0** ·nearest zelfde doos 6,2 · eigen verhouding 0,0 · integer ÷2 (688 × 384) 4,9 |
| paletkost van de art | 24 kleuren RMSE 5,8 · 12: 8,9 · 48: 4,1 · 96: 3,1 |
| hun riem 3,85 m verankerd op onze mens | 1037 px, onzes 1143 px (binnen 10 %) |
| diepte-verloop vier banken | hun lens 1 : 1,243 : 1,673 : 2,486, onze plaat 1 : 1,407 : 1,992 : 2,867 |
| `blokmaat()` in de stijlproef-tool | **deugt niet** — mediane blok 1,00 px in de art-zelf en in elke gerekte versie; "onze art hield niet in 3 px blokken" is nooit gemeten |
| browserfilter | `app.js:100` zet `imageSmoothingEnabled = schaal < 1`; bij 1:1 en opschalen blijft alles scherp, dus "smoothing staat nergens uit" was onjuist |
