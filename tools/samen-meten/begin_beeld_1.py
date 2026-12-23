#!/usr/bin/env python3
"""Zet de eerste metingen en voorstellen van de agent in beeld 1. Eenmalig, op een leeg beeld.

Rekent alles uit vanaf de plek van de boot, zodat boot, banken, bemanning en riemen bij elkaar passen.
"""
import json
import math
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
BX, BY, KY, KM = -5, 400, .62, .86      # boot: plek en hoogtemaat; KM: maat van de bemanning
HEUP = .56                              # heup op deel van de zittende figuur, met het oog bepaald


def P(x, y):
    return [round(BX + x, 1), round(BY + KY * y, 1)]


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


# naam, houding, midden x, hand (deel van breedte, hoogte), dol, reden
MANNEN = [
    ("queequeg", "Queequeg", 640, (.50, .37), "dol-queequeg",
     "Boek: de harpoenier trekt de voorste riem, vlak bij de boeg, met zijn rug naar de walvis."),
    ("roeier-1", "Roeier 1", 782, (.50, .45), "dol-bakboord-voor", "Tweede van voren. Riem aan bakboord."),
    ("roeier-2", "Roeier 2", 560, (.41, .36), "dol-stuurboord-achter", "Derde van voren. Riem aan stuurboord."),
    ("roeier-3", "Roeier 3", 935, (.48, .36), "dol-roeier-3", "Het dichtst bij jou. Riem aan bakboord."),
]


def dol(k):
    x0, y0, x1, y1 = M["dollen"][k]
    return [P(x0, y0), P(x1, y1 + 3)]


def rondje(x, y, r=11):
    return [[x - r, y - r], [x + r, y + r]]


def midden(p):
    return (p[0][0] + p[1][0]) / 2, (p[0][1] + p[1][1]) / 2


groepen = [[
    nieuw("horizon", "Horizon", "Golven", "lijn", [[0, M["horizon"]], [1365, M["horizon"]]],
          "Overgang van lucht naar zee, gemeten in de achtergrond.", "gemeten"),
    nieuw("walvis", "Walvis", "Walvis", "beeld", [M["walvis"][:2], M["walvis"][2:]],
          "Ver weg, rechts van de boeg, zodat niemand ervoor zit.", beeld="walvis"),
    nieuw("boot", "Boot", "Boot", "beeld", [P(0, 0), P(1376, 768)],
          "De lege sloep die we al hadden, lager gezet. Zo blijft er vooral zee in beeld.", beeld="boot", leeg_boven=round(M["dollen"][0][1] / 768, 3)),
]]
dollen = {"dol-bakboord-voor": dol(1), "dol-stuurboord-achter": dol(4),
          "dol-queequeg": rondje(*P(938, 252)), "dol-roeier-3": rondje(*P(122, 484))}
groep = [nieuw("doft-1", "Bank van Queequeg", "Boot", "beeld", [P(*M["doften"][0][:2]), P(*M["doften"][0][2:])],
               "Voorste bank, gemeten in de tekening.", "gemeten", "doft-1", bij="boot")]
riemen = {}
for k, (id_, naam, mx, hand, d, reden) in enumerate(MANNEN):
    x0, y0, x1, y1 = M["doften"][k]
    if k:
        groep.append(nieuw(f"doft-{k + 1}", f"Bank van {naam.lower()}", "Boot", "beeld", [P(x0, y0), P(x1, y1)],
                           "Gemeten in de tekening. Ligt voor de benen van de man erachter.", "gemeten", f"doft-{k + 1}", bij="boot"))
    w, h = (v * KM for v in M["bemanning"][f"{id_}-trek"])
    top = BY + KY * (y0 + (y1 - y0) * .45) - HEUP * h
    groep.append(nieuw(id_, naam, "Bemanning", "beeld", [[round(mx - w / 2, 1), round(top, 1)], [round(mx + w / 2, 1), round(top + h, 1)]],
                       reden, beeld=f"{id_}-trek", bij="boot", doft=f"doft-{k + 1}", heup=HEUP, hand=list(hand)))
    hx, hy = mx - w / 2 + hand[0] * w, top + hand[1] * h
    px, py = midden(dollen[d])
    lengte = 4.9 / 1.35 * h             # riem van 4,9 m naast een zittende man van 1,35 m
    ux, uy = (px - hx) / math.hypot(px - hx, py - hy), (py - hy) / math.hypot(px - hx, py - hy)
    gx, gy = hx - ux * .10 * h, hy - uy * .10 * h
    riemen[id_] = [[round(gx, 1), round(gy, 1)], [round(px, 1), round(py, 1)], [round(gx + ux * lengte, 1), round(gy + uy * lengte, 1)]]
    groep.append(nieuw(f"riem-{id_}", f"Riem van {naam.replace('Roeier', 'roeier')}", "Riemen", "riem", riemen[id_],
                       "Lengte berekend: 4,9 meter naast een zittende man van 1,35 meter.", beeld="riem", bij="boot",
                       man=id_, dol=d, breed=round(.13 * h, 1)))
    groepen.append(groep)
    groep = []
groepen.append([
    nieuw("dol-bakboord-voor", "Dol van roeier 1", "Riemen", "beeld", dollen["dol-bakboord-voor"], "Staat al in de tekening.", "gemeten", bij="boot"),
    nieuw("dol-stuurboord-achter", "Dol van roeier 2", "Riemen", "beeld", dollen["dol-stuurboord-achter"], "Staat al in de tekening.", "gemeten", bij="boot"),
    nieuw("dol-queequeg", "Dol van Queequeg", "Riemen", "beeld", dollen["dol-queequeg"], "Ontbreekt in de tekening. Moet er op deze plek bij.", bij="boot"),
    nieuw("dol-roeier-3", "Dol van roeier 3", "Riemen", "beeld", dollen["dol-roeier-3"], "Ontbreekt in de tekening. Moet er op deze plek bij.", bij="boot"),
])
boeg = P(688, 122)
groepen.append([
    nieuw("harpoenvork", "Harpoenvork", "Harpoen", "punt", [P(770, 158)],
          "Boek: een vork bij de boeg, aan stuurboord, met beide harpoenen. Binnen bereik van Queequeg.", bij="boot"),
    nieuw("lijn", "Harpoenlijn", "Lijn", "lijn", [P(712, 590), P(712, 470), P(706, 360), P(700, 285), P(693, 228), boeg],
          "Boek: de lijn loopt van achter jou over de hele lengte van de boot naar de boeg.", bij="boot"),
    nieuw("walvis-raakvlak", "Raakvlak van de walvis", "Walvis", "vlak", [[1000, 272], [1075, 270], [1130, 280], [1130, 306], [1000, 306]],
          "Het deel achter de kop waar een harpoen kan blijven zitten. Beginwaarde.", bij="walvis"),
    nieuw("golf-hoogste", "Hoogste golf", "Golven", "lijn", [[0, 170], [340, 120], [700, 60], [1050, 80], [1365, 150]],
          "Zo hoog mag een golf voor je opkomen in de storm. Beginwaarde.", ),
    nieuw("golf-laagste", "Laagste golf", "Golven", "lijn", [[0, 330], [1365, 330]],
          "In een dal zakt de zee tot hier. Beginwaarde.", ),
])

if __name__ == "__main__":
    ag = Agent(*(sys.argv[1:2] or ["http://127.0.0.1:8130"]))
    if ag.lees()["items"]:
        raise SystemExit("Beeld 1 is niet leeg; er is niets veranderd.")
    for g in groepen:
        doc = ag.doe(*g)
        time.sleep(.3)
    for c in doc["controles"]:
        print("goed " if c["ok"] else "FOUT ", c["tekst"])
