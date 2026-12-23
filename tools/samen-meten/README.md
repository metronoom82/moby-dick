# Samen Meten

Meetprogramma voor de sloepjacht. De speler en de agent werken tegelijk in hetzelfde beeld. Het verandert niets aan de game.

```bash
python3 tools/samen-meten/server.py --host 0.0.0.0 --port 8130   # openen in de browser
python3 tools/samen-meten/agent.py lijst                          # kant van de agent
python3 -m unittest discover -s tools/samen-meten/tests
```

## Afspraken die het programma bewaakt

- Verschillende onderdelen tegelijk verplaatsen gaat vanzelf samen.
- Hetzelfde onderdeel allebei verplaatst: de speler kiest.
- De agent schrijft nooit over iets heen wat de speler heeft neergezet.
- De agent mag goedkeuren, behalve als er een vraag of opmerking van de speler openstaat of een keuze op hem wacht.
- Wie iets goedkeurde, wordt bewaard. Goedkeuren is geen opdracht om art te maken en geen toestemming voor de game.

## Beelden

Beeld 1 tot en met 7 zijn gemeten. Beeld 3 tot en met 7 hebben nog alleen het storyboardbeeld als achtergrond.
Beeld 5, de klap, is opnieuw gebouwd: `omslag.png` als kenterende romp en vier mannen die zich vasthouden.

Draaien en bewegen tussen twee houdingen is nog niet gemacht. De boot staat nu overal recht.

## Eerst meten, dan tekenen

Een stuk art dat nog niet bestond, gaat eerst als leeg vak in het programma: de maat, de plek en de reden.
Daarna komt er met de actie `plaatje` een tekening aan vast, en met de actie `extra` een aangepaste maat
(`hand`, `heup`, `breed`, `doft`, `man`, `dol`, `bij`, `leeg_boven`) — alleen door de agent, en beide zetten
het onderdeel terug op `open`. Het log houdt beide stappen apart, dus is te zien
dat er gemeten is vóórdat er getekend is. `begin_beelden.py 4` zet de maten, `begin_beelden.py 4 --teken` hangt
de tekeningen eraan. De nieuwe lagen staan in `art/` en zijn allemaal gemaakt uit art die al in git stond:

| Laag | Maat | Gemaakt van |
|---|---|---|
| `queequeg-staat.png` | 65 × 177 | Cel 1-0 uit `assets/queequeg-sprite-sheet.png`, op de maat 1,56 × zijn zittende hoogte |
| `harpoen.png` | 26 × 303 | Getekend: steel in de houtkleur van `riem.png`, ijzer in de donkerste kleur van `harpoon-iron-albedo.png`. **Staand**, kop naar +y, want `app.js` tekent een riem-achtig stuk in een doos `breed × lengte` langs de as; liggend (303 × 26) werd het een bruine lap van 25 bij 290 px dwars over het dek |
| `queequeg-werp.png` | 118 × 186 (lichaam 177) | `previews/whaleboat-werp-arm-v01/queequeg-werp-v01.png`, door de speler gekozen: dezelfde man, van achteren, rechterarm opgeheven. Kroon tot zool op zijn 177 px, broek overgezet naar `queequeg-staat.png`, 2 px blokken |
| `walvis-dicht.png` | 1729 × 286 | `whale-sperm-side-alpha-candidate.png`, afgesneden op de waterlijn, schuim eronder |
| `spuit.png` | 110 × 147 | Dezelfden walvis, alleen de blaas |
| `lantaarn.png` | 56 × 90 | `spouter-inn-common-room.png` |
| `groen-water.png` | 396 × 56 | Pixels van beeld 3 waar het water groen wordt |
| `golf-achter.png` | 1365 × 450 | Zee-2, alles boven de rand van de boot |
| `golf-voor.png` | 1365 × 301 | Zee-2, alles onder de rand van de boot |
| `regen.png` | 1365 × 768 | Verschil tussen beeld 4 met en zonder regen |
| `omslag.png` | 1375 × 264 | **getekend**, niet geknipt: bocht van de kiel op de maten van `boot.png` (162 px/m, romp 1,63 m = 264 px), hout uit `weathered-oak-albedo.png`, seewering gemengd met de kleur van `zee-5.png` |
| `boot-om.png` | 1376 × 521 | `capsized.png`, het oude stuk: een **volle** sloep met drie geschilderde mannen. Vervangen door `omslag.png`; het bestand blijft staan als bewijs van waarom die laag niet kon werken |
| `*-water.png` | 66 × 100 tot 212 × 306 | Zijn eigen romp, armen en vuisten uit de rijfiguur, geknipt op 62% (`water_bouw` in `maten.json`), 2 px blokken zoals de bemanning, roze contour uit de kandidaten weggehaald |
| `riem.png` | 49 × 1143 | **nieuw getekend**, op echte maten: 4,9 m lang, greep 1,35 m binnenboord, blad 0,85 × 0,20 m, schacht 0,05 m, 238 px op de meter. De as ligt in het midden van de breedte, want `app.js` tekent de riem gecentreerd op de lijn greep→blad. De onderste helft van het blad zit in het water: daar loopt de alpha terug en staat schuim. De vorige `riem.png` was een uitvergroot detail uit het storyboard; als hele riem uitgerekt maakte dat van elk blad een plat roeispaan van 300 px |

## Riemen en bemanning in de ongeschonden boot

`sloep.py` zet bank, man, dol en riem uit `art/maten.json`. De regels:

- De fase van de slag staat per beeld (`ANKER` in `zet_riemen.py`). De maten van de man komen uit zijn
  eigen tekening: `vuisten()` in `make_art.py` meet waar zijn handen in de cel zitten (huid tussen
  schouder en heup, het laagste deel daarvan) en schrijft dat als `handpunt` in `maten.json`. Zitting,
  dol en riem rekenen vanaf dat punt, dus de schoft gaat door zijn vuisten en niet onder zijn ellebogen.
- Een roeier zit in het midden van zijn eigen bank en leunt 0,55 × zijn breedte naar de kant waar hij trekt.
  Precies op de aslijn schuift hij in dit perspectief volledig achter zijn voorman.
- De dol ligt op zijn zij, op de verschansing boven zijn bank (`rand_lijn` in `maten.json`; twee van de
  vier staan ook echt in de tekening en wijken 17 px af).
- De dol is de snijding van zijn riem met de verschansing, niet een punt erboven. De riem ligt op
  8,8 graden — gemeten in de oude storyboardtekening aan de bladen buitenboords, beide kanten, 8,0 en
  9,7 graden — en `raak()` zoekt waar die lijn de getraceerde rand snijdt. Zo gaat de riem per
  constructie door zijn dol en liggen alle vier evenwijdig, zoals in de tekening. Twee dollen staan ook
  echt in de tekening: die snijden op 6 tot 8 px na. De hoek die hij op het scherm maakt is 4 tot 7 graden;
  de oude storyboardtekening doet 8 graden, gemeten buiten de boot aan beide bladen.
- De riem is 4,9 m, maar wordt niet langer getekend dan het beeld toelaat: `breed` volgt de brede/lange
  verhouding van `riem.png`, dus het blad rekkt niet mee.

**Een sleep van de speler is een plek, geen keuze.** Zet hij een stuk neer waar de agent een andere plek
voor bood, dan blijft dat aanbod staan — anders verdwijnt de keuze uit het beeld op het moment dat hij zijn
molen laat draaien, en is er later niets meer te klikken. Alleen `kies` beslist, en een aanbod dat hij zélf
deed vervalt uiteraard wanneer hij hem opnieuw verzet. Het log zegt het erbij: *"Queequeg: verplaatst
(aanbod van de agent staat nog)"*.

Een dol van de speler die buiten het beeld valt, kan niet: de riem heeft geen steun. Daar biedt de agent
een plek, en die gaat als strijd naar de speler — de tool beslist niet over zijn hand heen.

**Elk stuk staat in de verhouding van zijn eigen tekening.** Het programma meet `breed/hoog` van de doos
tegen `breed/hoog` van de art zelf (`art/maten.json`: `bemanning`, `benodigd`, `riem`), 3 % toegepast, en
3 % toegepast (`grens` in `knijpt()`, dezelfde grens in de tool). Dat is geen smaak maar rekenwerk: een
figuur die in een andere verhouding staat dan hij tekent, is uitgerekt
of ingeknepen. Voor `riem`-achtige stukken (riem, harpoen) geldt dezelfde regel, met `breed` uit `extra`
tegen de getekende lengte van greep→punt — de handmaat 13 halveerde het ijzer. 52 van de 53 controles die
deze regel toevoegt staan op groen; de ene rode is Queequeg in beeld 4, nog op 0,58 ×, want zijn doos is
van de speler en wacht op een klik.

Daarbij hoort de regel dat **de tekening de fase volgt**, niet andersom: `zet_riemen.py` hangt per beeld
met `plaatje` de art van de gekozen slag (`{id}-{fase}`) aan elke man, en de maten (`handpunt`,
`bemanning`) komen uit dezelfden art. Doe je dat niet, dan tekende de man in een andere slag dan zijn
handen en zijn riem meetten — hij stond op 0,829 tot 1,204 × zijn eigen verhouding. Een tekening wisselen
mag van de agent, een plek niet.

De boot van het beeld is de `boot`-item zelf: verplaatst of schaalt de speler die, dan loopt de bemanning
mee. Een dol die de speler gezet heeft, blijft staan en de riem krijgt zijn hoek; een dol die buiten beeld
valt, krijgt de hoek van de tekening (8 graden) en laat zijn riem bij de rand.

Waar deze maten achteraf veranderden: `python3 tools/samen-meten/zet_riemen.py 1 2 3 4 6 7 --doen --akkoord`.
Beeld 4 slaat Queequeg over, want daar staat hij op en werpt. Beeld 5 slaat over: daar ligt de boot om.

In beeld 4 hangt het ijzer aan zijn **werparm** (`queequeg-werp.png`), niet aan zijn hangende vuist:

- `kroon` in `maten.json` zegt hoeveel van zijn doos boven de schedel uitsteekt — bij de werparm 5,4 %.
  `werp_riem()` haalt zijn lichaam uit `doos × (1 − kroon)`, anders werd zijn riem 5 % langer omdat hij
  zijn arm opsteekt.
- `heuppunt` verplaatst die doos: hij gaat breder, niet lager. Voetgrond blijft dek.
## Een aanbod overnemen uit de chat

`kies` is alleen van de speler — de agent mag zijn eigen aanbod niet met een muisknop vergulden. Zegt de
speler in de chat *"neem je aanbod over"*, dan bestaat er voor die opdracht één eerlijke actie:
`delegeer`. Ze doet precies wat een klik op "de agent" doet (punten overnemen, akkoord, aanbod weg),
maar het stuk wordt `voorstel` zodat het gereedschap in dezelfde bouwronde verder mag, en de logregel
zegt letterlijk *"aanbod van de agent aanvaard, op verzoek van de speler in de chat"*. De speler kan een
`delegeer` niet doen (die is van de agent) en de agent kan een aanbod van de speler nooit overnemen.

- `--url http://127.0.0.1:8199` praat tegen een kopie in plaats van tegen het echte programma; zo wordt
  een hele klik-reeks nagespeeld zonder dat er één byte in `werk/` verandert. Eén schrijver per map:
  of de server, of `Werk()` in een script — nooit allebei, want beide cachen hun eigen geheugen.
- `_werp_vorm()` rechtzet alleen de **vorm**: zelfde hoogte, zelfde heup, breedte uit de art. Maat is van
  de speler — hij zette Queequeg onlangs op 98 × 268 (0,58 × knijp, dezelfde als voorheen maar hoger);
  de corretie geeft 170 × 268. Een figuur groter maken is zijn besluit, een tekening scheef tekenen niet.
- `harpoen()` schuift de lijn van de speler (richting en lengte blijven de zijne) zodat hij door de vuist
  gaat op `GREEP = 0,35` van de kont, en zet `breed` uit de art zelf: 26/303 × de getekende lengte.
- De doos en de tekening gaan allebei naar de speler als strijd — `plaatje` is van de agent, `zet` op een
  stuk van `jij` niet. Tot die klik staat de werparm in de smalle doos en is hij geknepen.

## Proefspelen van de slag over de deining

Stilstaan beantwort de vraag niet. Roeien over golven is beweging: blijft in elke houding de greep in
zijn handen, gaat het blad onder de waterspiegel, en houdt de dol het uit als de boot op een swell
stut? Daarom is er `/roeicyclus.html` — bereikbaar via de knop rechtsboven in het meetprogramma.

- `GET /api/roeicyclus?n=N` geeft de drie houdingen van één slag (`vooruit`, `trek`, `einde`), gebouwd
  door dezelfde `bouw()` die de beelden schrijft. **De route leest alleen**: het revisienummer van het
  werk verandert niet (`test_http` bewaakt het), dus wat hier te zien is, is wat de tool zou zetten als
  hij mocht — de klik blijft van de speler.
- De deining is een kunstmatige swell met drie knoppen (hoogte, lengte, snelheid). De gemeten
  golflijnen van een beeld zijn de *muur* van een brekende golf, niet het water waar de sloep op stut;
  die twee lopen niet door elkaar. De hoogte staat daarom altijd op een proefwaarde van 40 px.
- De waterlijn ankert op het hoogste blad van dit beeld, min 8 px. Zet de deining op nul en elk blad is
  nat; verhoog en het eerste blad dat loskomt is de zwakste plek van die tekening.
- De meting die op het scherm staat is dezelfde als die van het programma: greep binnen 6 % van de
  zittende figuur, blad binnen 16 px van zijn dol. `test_cyclus_draait_op_de_boot_van_de_speler`
  eist beide in elke houding, dus de animatie kan niet stilletjes anders rekenen dan het beeld.
- Beeld 4 roeit met drie man: Queequeg staat en werpt. `OVERSLAAN` haalt hem uit de poses en `meer`
  geeft zijn eigen doos en art terug, zodat hij mee over de golven gaat zonder terug de riem in te rollen.
- Beeld 5 heeft geen cyclus: daar ligt de sloep om. De pagina zegt dat, de knop staat uit.
- **Volgorde van tekenen: van ver naar dichtbij, per man.** Eerst de boot, dan bank, lijf en riem van de
  voorste man, en zo verder naar achteren — dus de twee bovenste roeispanen liggen *achter* de onderste
  roeiers, niet ervóór. Het meetprogramma doet dit al op de volgorde van de items in `werk/`; de
  proefspeelpagina volgde eerst de lagen (alle mannen, dan alle riemen) en zette daarmee een verre riem
  over een dichte schouder. De volgorde van `bouw()` is de dieptevolgorde: aanhouden, ook als er lagen
  bijkomen.
- **Naspeelbaar, niet beloofd:** `test_werk_getekend_van_ver_naar_dichtbij` leest de zeven werkbestanden
  en `test_cyclus_volgt_dezelfde_diepte` de opbouw van `cyclus` — verwissel twee stukken, dan faalt hij
  met `beeld 1: riem-roeier-1 wordt over roeier-2 heen getekend`. In de browser gemeten met een eigen
  diff (een riem verbergen, de ondoorzichtige silhouetpixels van elke nadere man vergelijken): vóór de
  fix 2080 px verre riem over een nadere man, erna 18 px; het meetprogramma zelf staat op 13 px. Die
  rest zijn anti-alias-randjes langs een schouder — zacht alpha-deksel dat de rierb erdoor laat schemeren,
  geen verkeerde laag.

Het eerste antwoord, bij 40 px deining over 2600 px golflengte (slag én golfplaats doorgetheren): het
blad van roeier 3 — de man die het dichtst bij jou zit, wiens riem tot de beeldrand doorloopt — ligt in
beeld 1, 2, 3 en 4 zo'n 10 % van de tijd boven water, tot 14 px diep. In beeld 6 en 7 is het Queequeg,
25 % van de tijd, 6 px. De boot kantelt overal 2,8°.
Of dat het gevoel van roeien draagt, is kijken en spelen, geen rekensom.

## Bestanden

| Pad | Wat |
|---|---|
| | `werk/beeld-N.json` | De metingen, één bestand per beeld |
| `art/` | Losse lagen uit bestaande art, gemaakt door `make_art.py`. Meetmateriaal, geen productie-art |
| `art/maten.json` | Wat uit de pixels is gelezen |
| `sloep.py` | Boot, banken, dolken, mannen en riemen. Elke beeld bouwt hierop, dus alles past bij elkaar |
| `begin_beeld_1.py` | Beeld 1, de achtervolging |
| `begin_beeld_2.py` | Beeld 2, de golf boven je. Ligging van de boot en de golflijnen uit de pixels |
| `art/zee-N.png` | Achtergrond van beeld N zonder boot, man en tekst. Bestaat die, dan gebruikt het programma die in plaats van het storyboardbeeld |
| `web/roeicyclus.html`, `web/roeicyclus.js` | Het proefspelen: de slag in beweging over een deining, met de meting ernaast |

`make_art.py` heeft pillow, numpy en scipy nodig; de rest alleen Python. De sleutel van de agent staat in `.cache/` en gaat niet mee in git.

## Herkomst van de getallen

- **Gemeten:** horizon, boven- en onderrand van de banken, twee dollen, de randen van alle figuren.
- **Overgetrokken op het oog:** buitenrand van de sloep, uiteinden van de banken, heup en handen van de figuren.
- **Berekend:** plek van de bemanning op de bank, lengte van de riemen.
- **Aanname:** hoogte van de sloep in beeld, raakvlak van de walvis, hoogste en laagste golf, plek van de harpoenvork en de lijn.
