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

## Bestanden

| Pad | Wat |
|---|---|
| `werk/beeld-N.json` | De metingen, één bestand per beeld |
| `art/` | Losse lagen uit bestaande art, gemaakt door `make_art.py`. Meetmateriaal, geen productie-art |
| `art/maten.json` | Wat uit de pixels is gelezen |
| `begin_beeld_1.py` | De eerste voorstellen, uitgerekend vanaf de plek van de boot |

`make_art.py` heeft pillow, numpy en scipy nodig; de rest alleen Python. De sleutel van de agent staat in `.cache/` en gaat niet mee in git.

## Herkomst van de getallen

- **Gemeten:** horizon, boven- en onderrand van de banken, twee dollen, de randen van alle figuren.
- **Overgetrokken op het oog:** buitenrand van de sloep, uiteinden van de banken, heup en handen van de figuren.
- **Berekend:** plek van de bemanning op de bank, lengte van de riemen.
- **Aanname:** hoogte van de sloep in beeld, raakvlak van de walvis, hoogste en laagste golf, plek van de harpoenvork en de lijn.
