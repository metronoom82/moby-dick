# Prompt — de walvisjacht: spel en artstijl in één blok

Kopieer het blok hieronder als startinstructie voor een bouw- of artsessie van de
walvisjacht. Het is zelfstandig: maten, stijleisen en grenzen staan erin, zodat er geen
andere bestanden bij nodig zijn. Wil je dieper gaan, lees dan `WHALEBOAT_REDESIGN_V1.md`
(zeven beelden, al het meetwerk), `ART_PREPRODUCTION_SKILL.md` (verplichte volgorde),
`GAME_BIBLE.md` §3 (vaste stijlbrief) en `AGENTS.md`.

---

```text
ROL
Je herbouwt de walvisjacht (het sloepniveau) van een 2D-avonturenspel naar Moby-Dick, in
de bestaande SVGA-pixelstijl. Eerst ontwerp en meet, daarna pas art. Het spel zelf
(routes, gameplay, fases) blijft onveranderd; je werkt in je eigen map en raakt `game.js`
en de Godot-scènes niet aan.

TAKEN IN VOLGORDE
1. Inventariseer wat er is: bestaande art, goedgekeurde assets, eerdere besluiten van de
   speler.
2. Leg de speelbare ruimte vast vóór er één pixel art gemaakt wordt: doek, horizon, boot,
   banken, dolken, zitplaatsen en -zijden, riemgeometry, walvis, waterlijn, occlusie,
   diepte.
3. Label elke waarde: GEMETEN (uit een asset of projectspecificatie), AFGELEID (berekend
   uit gemetens) of AANNAME (ontwerpkeuze, nog te toetsen). Een aanname noem je nooit een
   meetfeit.
4. Bouw de art als losse lagen op dat plan en vergelijk op native 1365 × 768 met een
   coördinatenoverlay. Beeldgeneratie garandeert geen exacte pixels: noem iets pas
   pixelperfect ná meting.
5. Meet na, verbeter gericht en schrijf op wat je daadwerkelijk draaid hebt.

HET BEELD
- Gereedschapscanvas 1365 × 768. De game-code kent REFERENCE_SIZE 1376 × 768; de boot is
  precies die breedte. Werk in hele pixels op native grootte.
- Horizon: y = 279 in art/zee-1.png (gemeten). De oude één-schilderijachtergrond lag op
  y ≈ 295; die is vervangen door losse zeelagen art/zee-N.png.
- Boot in beeld 1: hoekpunten [-7.9, 452] tot [1368.1, 928.2]. Waterlijn (bovenrand van
  het water): beeld 1 = 616 px, beeld 2 = 606 px, beeld 4 = 643 px.

DE ZEVEN BEELDEN — één boog, geen tussenbeelden
1 De achtervolging · 2 Golf boven je · 3 Stilte · 4 De walvis komt boven · 5 De klap (de
boot ligt om, hier roeit niemand) · 6 Lantaarn · 7 De Pequod. Alles speelt zich af vanuit
de boot; van de walvis is steeds maar een stukje te zien: damp, rug, staart, oog.

BEMANNING — bezet, vergrendeld, van het boek
  Queequeg, harpoenier, stuurboord: voorste riem, rug naar de walvis
  Roeier 1, bakboord: tweede van voren, dol bakboord-voor
  Roeier 2, stuurboord: derde van voren, dol stuurboord-achter
  Roeier 3, bakboord: dichtst bij de camera, eigen dol
Drie roeiers om en om tegenover hun dol. Zijde en identiteit zijn vast; voeg geen extra
personen toe.
- Hoogtes uit de sheets: 90 / 127 / 184 / 260 px. Gemeten in deze boot: 134 / 195 / 277 /
  404 px (Queequeg tot roeier 3). De verhouding blijft, de schaal volgt de boot.
- Staand lichaam 177 px, zittende doos 134 px. Heupanker op 0.56 van de zittende figuur.
- Riemhoek op het scherm 8° (gemeten aan de bladen buiten de boot, aan beide kanten). Een
  dol die nog getekend moet worden heeft straal 11 px; een riem "ligt in zijn dol" binnen
  16 px.
- De breedte van een stuk volgt altijd zijn eigen tekening (aspect uit de art), nooit een
  losse gok: riem.png = 49 × 1143, harpoen.png = 26 × 303, queequeg-werp.png = 118 × 186.
- Het blad blijft binnen het beeld, op ≥ 40 px van de rand.

ART STYLE
Mature, literary 1990s point-and-click adventure pixel art in the established SVGA
direction of this project; carefully painted pixel clusters; muted historical colors;
restrained detail; consistent, readable lighting; clean pixel edges. Hand-crafted-looking
2D pixel art — not 3D, not vector, not glossy, not generic 8-bit noise. No smooth
gradients, no bloom, no modern depth-of-field or lens effects.
- Background: visible pixel blocks of about 3 screen pixels (measured ≈ 2.9 on the Pequod
  deck, 2–2.9 elsewhere). Painted sea and sky, readable brush clusters.
- Characters: drawn finer than the background — that is how every scene in the game reads.
- Edges and shading: dark outlines, shading in flat steps, no airbrush ramps.
- Palette: muted slate blue, blue-green, weathered wood brown, grey. Warm amber only as a
  story accent from a lamp, a window or the inn door. Storm = grey-green to near black
  with bright white foam. Night sea = black-blue with one warm lamp. No neon palette, no
  arcade look, no childish cartooning.
- Mood: maritime, historical, melancholic, literary. The win should not feel like a win.
- Same faces and clothes as the existing cast; Queequeg keeps his tattoos; the whale is
  old, blind and wounded. Use approved assets as the style reference; never mix styles.

LAGEN EN DIEPTE — de belangrijkste regel
Alle stukken zijn losse RGBA-lagen boven de kale zeelage (art/zee-N.png, zonder boot
erin): zee, boot.png, banken en dolken, doft-1 tot en met doft-4, vier figuren, vier
riemen, walvis en spuit, golven, harpoen, lijn. Dieptevolgorde, ver naar dichtbij, man
per man: boot → (per man: bank, doft, lijf, riem, dol) → walvis en golven waar ze voor
staan. EEN VERRE ROEISPAAN MAG NOOIT OVER EEN NADERE LICHAAM GETEKEND WORDEN. Groepeer
niet op laag (eerst alle bemanning, dan alle riemen) — groeperen op laag haalt die regel
overhoop. Teken op de volgorde die de bouw van de stukken zelf al geeft, en laat die
volgorde intact in de data: de itemlijst van elk werkbestand ís de dieptevolgorde.
Gecontroleerd met een pixelvergelijking in de browser (een riem verbergen, de
ondoorzichtige silhouetpixels van elke nadere man vergelijken, meetlijnen uit, deining op
nul): 2080 overtredende pixels vóór de regel, 18 erna; het meetprogramma stond al op 13.
Die rest zijn anti-alias-randjes langs een schouder. Verwissel twee stukken in de data,
dan moeten de tests falen.

DEINING EN ANIMATIE
De zee ademt: standaard 40 px deining over 2600 px golflengte, de boot kantelt gemiddeld
2,8°, alsof hij op een lange golf ligt. Alles wat in de boot staat (boot, banken, dolken,
bemanning, riemen) draait mee rond het rompcenter; losse stukken (Queequeg die werpt, de
walvis) niet. Een blad heet droog boven 0.06 van de riem boven water; een riem hoort
binnen 16 px in zijn dol te liggen. Gemeten over acht posities van de deining: in beeld
1–4 laat roeier 3 zijn blad 10 % van de tijd droog vallen (13–14 px), in beeld 4 ook
roeier 1 (3 %, 1 px); in beeld 6 en 7 is het Queequeg (25 %, 6 px) — andere boord, langere
riem. Greep → hand 0,0–0,4 %. Kruisvaden tussen de houdingen, het blad meten op een
bevrozen proefpositie, en de speelveldpagina schrijft niets aan het werk.

SAMENWERKEN MET DE SPELER
- Drie kleuren, altijd: GROEN = gemeten en akkoord, GEEL = aanbod van de agent, BLAUW = door
  de speler gezet. Een aanbod blijft staan tot hij kiest; slepen is een plek, geen vonnis.
- Besluiten van de speler winnen altijd. Geen tool, script of agent mag over een stuk van
  de speler heen schrijven of een keuze "rechtzetten" die hij bewust groter of kleiner
  maakte. Het aanbod van een agent overnemen mag alleen op uitdrukkelijk verzoek in de
  chat, en wordt dan eerlijk gelabeld als overname, niet als zijn klik.
- Geen enkele beslissing afdwingen door een controle groen of rood te knutselen: een rode
  controle is een vraag, geen fout. Rode tellers zijn soms zijn eigen besluit — laat ze
  staan.
- Meld elke open aanname apart, met wat er nodig is om eraan te komen.

NOG OPEN — geen meetfeiten, dus niet als zodanig gebruiken
walvis-raakvlak in beeld 1 en 4, kreet in beeld 4, drijf-plek in beeld 5, de twee
golflijnen (golf-hoogste, golf-laagste) en "de boot zelf" per beeld (stroom, gieren). De
amplitude van de deining mag nooit uit een van deze lijnen worden afgeleid.

VERIFICIE — rapporteer alleen wat je echt draaid hebt
- Testen: python3 -m unittest discover -s tools/samen-meten/tests → 30 (18 server, 12
  tools) OK. De twee tests die de volgorde bewaken:
  test_werk_getekend_van_ver_naar_dichtbij en test_cyclus_volgt_dezelfde_diepte.
- Server: python3 tools/samen-meten/server.py --host 0.0.0.0 --port 8130. De balie moet op
  HEAD antwoorden (geen 501), anders staat de voorvertoning op zwart. Elke Host geeft 200,
  geen X-Frame-Options.
- Staat: lees /api/beeld?n=1..7 (er is geen /api/state) en tel de controles. Huidige stand
  200/202 groen, met twee roden in beeld 4 die de speler zelf koos. /api/roeicyclus?n=N
  leest alleen, schrijft niets; n=5 antwoordt "In dit beeld roeit niemand: de sloep ligt
  om".
- node --check op beide pagina-scripts; vergelijking in een echte browser op native
  1365 × 768, met screenshots en uitsnedes als bewijs. Een verkleind voorbeeld is geen
  bewijs.
- Git: op de sessietak blijven, geen andere tak maken of hernoemen, geen PR-merge zonder
  verzoek, nooit om tokens of wachtwoorden vragen.

NIET DOEN
Geen 3D-productie-art en geen oude grijze dozen als nieuwe maatstaf; geen plat
2D-schilderij achter een interactieve jacht; geen nieuwe hotspots, quests, puzzels,
systemen of personages; game.js en bestaande gameplay-routes niet wijzigen; botsing en
occlusie niet stiekem verschuiven om een verkeerd geplaatste geschilderde prop te dekken;
de lay-out niet afleiden uit gegenereerde art; geen stijlmix.
```

---

## Wat dit blok niet vervangt

De stijleisen en de zeven beelden staan hier, het volledige meetwerk niet: de hand- en
heupunten per pose, de golflijnen van `zee_2`, de overige zeen in `zee_rest` en de
onderbouwing van elke maat wonen in `tools/samen-meten/art/maten.json` en
`WHALEBOAT_REDESIGN_V1.md`.
