#!/usr/bin/env python3
"""Zet de eerste metingen en voorstellen van de agent in beeld 1, de achtervolging. Eenmalig, op een leeg beeld.

Alles wat met de sloep te maken heeft komt uit sloep.py, zodat de andere beelden hetzelfde gebruiken.
"""
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402
import sloep  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
BX, BY, KY, KM = -5, 400, .62, .86      # boot: plek en hoogtemaat; KM: maat van de bemanning


def P(x, y):
    return [round(BX + x, 1), round(BY + KY * y, 1)]


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def bouw():
    groepen, dollen, _ = sloep.bouwen(M, P, nieuw, KM)
    groepen.insert(0, [
        nieuw("horizon", "Horizon", "Golven", "lijn", [[0, M["horizon"]], [1365, M["horizon"]]],
              "Overgang van lucht naar zee, gemeten in de achtergrond.", "gemeten"),
        nieuw("walvis", "Walvis", "Walvis", "beeld", [M["walvis"][:2], M["walvis"][2:]],
              "Ver weg, rechts van de boeg, zodat niemand ervoor zit.", beeld="walvis"),
    ] + groepen.pop(0))
    boeg = P(688, 122)
    groepen.append([
        nieuw("harpoenvork", "Harpoenvork", "Harpoen", "punt", [P(770, 158)],
              "Boek: een vork bij de boeg, aan stuurboord, met beide harpoenen. Binnen bereik van Queequeg.", bij="boot"),
        nieuw("lijn", "Harpoenlijn", "Lijn", "lijn", [P(712, 590), P(712, 470), P(706, 360), P(700, 285),
                                                      P(693, 228), boeg],
              "Boek: de lijn loopt van achter jou over de hele lengte van de boot naar de boeg.", bij="boot"),
        nieuw("walvis-raakvlak", "Raakvlak van de walvis", "Walvis", "vlak",
              [[1000, 272], [1075, 270], [1130, 280], [1130, 306], [1000, 306]],
              "Het deel achter de kop waar een harpoen kan blijven zitten. Beginwaarde.", bij="walvis"),
        nieuw("golf-hoogste", "Hoogste golf", "Golven", "lijn", [[0, 170], [340, 120], [700, 60],
                                                                 [1050, 80], [1365, 150]],
              "Zo hoog mag een golf voor je opkomen in de storm. Beginwaarde.", ),
        nieuw("golf-laagste", "Laagste golf", "Golven", "lijn", [[0, 330], [1365, 330]],
              "In een dal zakt de zee tot hier. Beginwaarde.", ),
    ])
    return groepen


if __name__ == "__main__":
    ag = Agent(*(sys.argv[1:2] or ["http://127.0.0.1:8130"]))
    if ag.lees()["items"]:
        raise SystemExit("Beeld 1 is niet leeg; er is niets veranderd.")
    for g in bouw():
        doc = ag.doe(*g)
    for c in doc["controles"]:
        print("goed " if c["ok"] else "FOUT ", c["tekst"])
