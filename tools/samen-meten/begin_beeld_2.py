#!/usr/bin/env python3
"""Beeld 2, de golf boven je. Eenmalig, op een leeg beeld.

Het belangrijkste hier is de maat van de golf: hoe hoog hij boven de horizon uit komt en hoe breed de muur is.
De boot staat lager dan in beeld 1, zodat de muur er bovenuit torent. Riemen en mannen staan in de rekker
("vooruit"), want in dit beeld gaan de bladen net het water in.
"""
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402
import sloep  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
G = M["zee_2"]
BX, BY, KY, KM = -5, 440, .62, .86


def P(x, y):
    return [round(BX + x, 1), round(BY + KY * y, 1)]


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def bouw():
    top = [[x, y] for x, y in zip(G["x"], G["top"])]
    hol = [[x, y] for x, y in zip(G["x"], G["holte"])]
    groepen, dollen, _ = sloep.bouwen(M, P, nieuw, KM, houding="vooruit",
                                      boot_rede="De sloep uit beeld 1, hier lager gezet. De golf moet er bovenuit torenten.")
    groepen.insert(0, [
        nieuw("golf-top", "Rand van de golf", "Golven", "lijn", top,
              "Witter dan wit schuim boven op de watermassa, punt voor punt gelezen uit de pixels van zee-2.png.",
              "gemeten"),
        nieuw("golf-holte", "Donkere band in de golf", "Golven", "lijn", hol,
              "De donkerste strook in de voorkant van de golf, gelezen uit de pixels. Laat zien waar het water omhoog krult.",
              "gemeten"),
        nieuw("golf-muur", "Muur van de golf", "Golven", "vlak",
              [[G["muur"][0], G["muur"][2]], [G["muur"][1], G["muur"][2]], [G["muur"][1], G["horizon_2"]],
               [G["muur"][0], G["horizon_2"]]],
              f"Het deel van de golf dat boven de horizon uitkomt: {G['muur'][1] - G['muur'][0]} px breed, "
              f"{G['horizon_2'] - G['muur'][2]} px hoog. Dit is de maat die je in dit beeld moet voelen.", "gemeten"),
        nieuw("horizon", "Horizon", "Golven", "lijn", [[0, G["horizon_2"]], [1365, G["horizon_2"]]],
              "Zelfde horizon als in beeld 1. De golf steekt er hier bovenuit.", "gemeten"),
        nieuw("zicht", "Zicht op de walvis", "Walvis", "punt", [[G["muur"][0] + 30, G["muur"][2] + 20]],
              "In dit beeld zie je de walvis niet: de golf staat ertussen. Pas in beeld 4 is hij weer te zien.",
              "voorstel"),
    ])
    return groepen


if __name__ == "__main__":
    ag = Agent(*(sys.argv[1:2] or ["http://127.0.0.1:8130"]), 2)
    if ag.lees()["items"]:
        raise SystemExit("Beeld 2 is niet leeg; er is niets veranderd.")
    for g in bouw():
        doc = ag.doe(*g)
    for c in doc["controles"]:
        print("goed " if c["ok"] else "FOUT ", c["tekst"])
