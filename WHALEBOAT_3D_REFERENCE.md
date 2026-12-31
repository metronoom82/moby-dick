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

### Wat de proef wél opleverde: een meetfout die wij zelf niet zagen

`boot.png` is 1376 × 768 en de boot staat in alle zes roeiende beelden in een doos van **1376 × 476**:
`drawImage(img, x0, y0, x1 - x0, y1 - y0)` perst de héle tekening, dus **0,62 × zo hoog**, 1,42 × te
vlak. Verklaard door hun maten — projecteer ik hun 11 m-romp door drie lenzen op ons doek:

| Camera | Romp op het doek | Aspect |
|---|---|---|
| helm uit de demo: 6,4 m achter het rompmidde, 3,2 m hoog, 63° | 2144 × 1916 px | 1,12 |
| zittend op de achterbank, 1,15 m hoog, 63° | 7771 × 2853 px | 2,72 |
| oog van Ishmael, 0,95 m hoog, 63° | 4400 × 1423 px | **3,09** |
| hetzelfde, 90° | 4762 × 1748 px | 2,72 |

Onze **doos (2,89) klopt** voor het kijkpunt dat wij kozen: laag, van binnenuit, over de mannen heen.
Onze **tekening (2,03) niet**: die is geschilderd vanaf een hoger, ver af liggend standpunt — meer op
hun 3,2 m helm dan op onze 0,95 m oog. De knijp is dus geen slordigheid maar een lapmiddel: een
verkeerd standpunt wordt weggeknepen, en dáárom lijken de banken in beeld 1 op planken en de boeg op een
punt. De keus die hij moet maken — de boot opnieuw laten schilderen vanuit 0,95 m, of de doos naar 2,03
zetten en het kijkpunt verlaten — is een beeldbesluit, geen meetfout. Ik verzet niets zolang hij niet
koos; de getallen staan hier, en `.cache/s/boot-vervorming.png` toont boven de vervormde boot, in het
midden de tekening in eigen verhouding, onder het storyboardframe.

## Omgekeerde richting: onze art door hun pipeline

Getest met de cijfers van onzes eigen tekenweg (`art/boot.png`, 1376 × 768):

| wat | detailverlies (RMSE) |
|---|---|
| nu: geperst in 1376 × 476, bilinear (zoals `imageSmoothingQuality 'high'`) | **3,0** |
| dezelfde doos met nearest in plaats van bilinear | 6,2 |
| geen knijp: 1376 × 768 in eigen verhouding | 0,0 |
| integer ÷2: 688 × 384 | 4,9 |
| palet van 24 SVGA-kleuren op de art | 5,8 (12 kleuren: 8,9 · 48: 4,1 · 96: 3,1) |

Twee conclusies. **Een gladder filter is geen bug:** op een niet-integer verticale schaal (0,620) is
bilinear billijker dan nearest (3,0 tegen 6,2). En onze **geschilderde lagen dragen hun eigen kijkpunt**:
`boot.png` is geschilderd met aspect 2,03, terwijl een 11 m-romp vanuit het oog van Ishmael (0,95 m, 63°)
een aspect van 3,09 vraagt. Dat verschil kun je niet rechtprullen door er een 3D-camera onder te leggen —
dan moet de tekening zelf opnieuw. 3D als **lens en maat**: ja. 3D als **drager van onze art**: nee, want
onze art ís al een projectie.
