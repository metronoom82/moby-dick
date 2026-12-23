#!/usr/bin/env python3
"""Zet bemanning, dolken en riemen in de ongeschonden boot op de nieuwe maten.

`make_art.py` tekent de riem nu op echte verhoudingen en `sloep.py` legt hem lichamelijk
aan: greep in de handen, door de dol, blad achter en onder hem in het water, en de man
zelf in het midden van zijn bank. Dit script past dat toe op beelden die al gemeten zijn,
zonder de rest van het werk aan te raken: alleen `punten` en `extra` gaan mee.

    python3 tools/samen-meten/zet_riemen.py 1                 kijken wat er verandert
    python3 tools/samen-meten/zet_riemen.py 1 2 3 6 7 --doen   in het programma zetten
    python3 tools/samen-meten/zet_riemen.py 1 --doen --akkoord daarna ook goedkeuren

Beeld 4 en 5 overslaan: daar staat Queequeg op en ligt de sloep om.
"""
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402
import sloep  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
ANKER = {  # beeld: (boot x, boot y, hoogte-maat, maat van de bemanning, houding)
    1: (-5, 400, .62, .86, "trek"),
    2: (-5, 440, .62, .86, "vooruit"),
    3: (-5, 420, .62, .86, "trek"),
    4: (-5, 470, .62, .86, "vooruit"),
    6: (-5, 430, .62, .86, "trek"),
    7: (-5, 440, .62, .86, "trek"),
}
RAAK = ("doft-", "queequeg", "roeier-", "riem-", "dol-")
# In beeld 4 staat Queequeg op en werpt; zijn bank, dol en riem zijn daar apart voor gemeten.
OVERSLAAN = {4: {"queequeg", "riem-queequeg", "dol-queequeg"}}
REDEN = "Nieuwe riem, nieuwe plek: greep in zijn handen, blad in het water, man op zijn bank."


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def bouw(n):
    bx, by, ky, km, houd = ANKER[n]

    def P(x, y):
        return [round(bx + x, 1), round(by + ky * y, 1)]

    groepen, _, _ = sloep.bouwen(M, P, nieuw, km, houding=houd)
    return {a["id"]: a for g in groepen for a in g}


def een(n, doen, akkoord):
    ag = Agent(n=n)
    doc = ag.lees()
    bestaand = {i["id"]: i for i in doc["items"]}
    akt, gemist = [], []
    for id_, a in bouw(n).items():
        if not id_.startswith(RAAK) or id_ in OVERSLAAN.get(n, set()):
            continue
        it = bestaand.get(id_)
        if not it:
            gemist.append(id_)
            continue
        anders = [[round(q[0], 1), round(q[1], 1)] for q in a["punten"]] != [[round(q[0], 1), round(q[1], 1)]
                                                                            for q in it["punten"]]
        if anders:
            akt.append({"wat": "zet", "id": id_, "punten": a["punten"], "reden": REDEN, "rev": doc["rev"]})
        ex = {k: v for k, v in (a.get("extra") or {}).items()
              if k in ("hand", "heup", "breed") and (it.get("extra") or {}).get(k) != v}
        if ex:
            akt.append({"wat": "extra", "id": id_, "extra": ex})
        if akkoord:
            akt.append({"wat": "status", "id": id_, "status": "akkoord", "status_reden": REDEN})
    print(f"beeld {n}: {len(akt)} acties op {len(bestaand)} items, overgeslagen: {gemist or 'geen'}")
    for a in akt:
        if a["wat"] == "zet":
            print(f"   {a['id']:16} {[list(map(round, q)) for q in a['punten']]}")
        elif a["wat"] == "extra":
            print(f"   {a['id']:16} extra {json.dumps(a['extra'], ensure_ascii=False)[:70]}")
    if doen and akt:
        d = ag.doe(*akt)
        print(f"   weggeschreven, rev {d['rev']}")
        for c in d["controles"]:
            if not c["ok"]:
                print("   KLOPT NIET:", c["tekst"])


if __name__ == "__main__":
    doen = "--doen" in sys.argv
    akkoord = "--akkoord" in sys.argv
    ns = [int(v) for v in sys.argv[1:] if v.isdigit()]
    for n in ns or [1]:
        if n not in ANKER:
            print(f"beeld {n}: overgeslagen (daar staat of ligt de boot anders)")
            continue
        een(n, doen, akkoord)
