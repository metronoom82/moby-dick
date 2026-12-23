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
Beeld 5, de klap, houdt het storyboardbeeld: daar is geen losse art voor de omslaande boot.

Draaien en bewegen tussen twee houdingen is nog niet gemacht. De boot staat nu overal recht.

## Eerst meten, dan tekenen

Een stuk art dat nog niet bestond, gaat eerst als leeg vak in het programma: de maat, de plek en de reden.
Daarna komt er met de actie `plaatje` een tekening aan vast. Het log houdt beide stappen apart, dus is te zien
dat er gemeten is vóórdat er getekend is. `begin_beelden.py 4` zet de maten, `begin_beelden.py 4 --teken` hangt
de tekeningen eraan. De nieuwe lagen staan in `art/` en zijn allemaal gemaakt uit art die al in git stond:

| Laag | Maat | Gemaakt van |
|---|---|---|
| `queequeg-staat.png` | 65 × 177 | Cel 1-0 uit `assets/queequeg-sprite-sheet.png`, op de maat 1,56 × zijn zittende hoogte |
| `harpoen.png` | 303 × 26 | Getekend: steel in de houtkleur van `riem.png`, ijzer in de donkerste kleur van `harpoon-iron-albedo.png` |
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

## Bestanden

| Pad | Wat |
|---|---|
| `werk/beeld-N.json` | De metingen, één bestand per beeld |
| `art/` | Losse lagen uit bestaande art, gemaakt door `make_art.py`. Meetmateriaal, geen productie-art |
| `art/maten.json` | Wat uit de pixels is gelezen |
| `sloep.py` | Boot, banken, dolken, mannen en riemen. Elke beeld bouwt hierop, dus alles past bij elkaar |
| `begin_beeld_1.py` | Beeld 1, de achtervolging |
| `begin_beeld_2.py` | Beeld 2, de golf boven je. Ligging van de boot en de golflijnen uit de pixels |
| `art/zee-N.png` | Achtergrond van beeld N zonder boot, man en tekst. Bestaat die, dan gebruikt het programma die in plaats van het storyboardbeeld |

`make_art.py` heeft pillow, numpy en scipy nodig; de rest alleen Python. De sleutel van de agent staat in `.cache/` en gaat niet mee in git.

## Herkomst van de getallen

- **Gemeten:** horizon, boven- en onderrand van de banken, twee dollen, de randen van alle figuren.
- **Overgetrokken op het oog:** buitenrand van de sloep, uiteinden van de banken, heup en handen van de figuren.
- **Berekend:** plek van de bemanning op de bank, lengte van de riemen.
- **Aanname:** hoogte van de sloep in beeld, raakvlak van de walvis, hoogste en laagste golf, plek van de harpoenvork en de lijn.
