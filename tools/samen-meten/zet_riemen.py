#!/usr/bin/env python3
"""Zet bemanning, dolken en riemen in de ongeschonden boot op de nieuwe maten.

`make_art.py` tekent de riem nu op echte verhoudingen en `sloep.py` legt hem lichamelijk
aan: greep in de handen, door de dol, blad achter en onder hem in het water, en de man
zelf in het midden van zijn bank. Dit script past dat toe op beelden die al gemeten zijn,
zonder de rest van het werk aan te raken: alleen `punten` en `extra` gaan mee.

    python3 tools/samen-meten/zet_riemen.py 1                 kijken wat er verandert
    python3 tools/samen-meten/zet_riemen.py 1 2 3 6 7 --doen   in het programma zetten
    python3 tools/samen-meten/zet_riemen.py 1 --doen --akkoord daarna ook goedkeuren

Beeld 5 overslaat dit script: daar ligt de sloep om. In beeld 4 staan de roeiers wel, maar staat
Queequeg op en werpt; zijn bank, dol en riem zijn daar apart gemeten en blijven zoals ze zijn.
"""
import json
import math
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402
import sloep  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
# Het beeld geeft de boot zelf: zijn box staat in de `boot`-item. Overig alleen de maat van de
# bemanning t.o.v. de referentie-boot van 476 px hoog, en de fase van de slag in dit beeld.
ANKER = {  # beeld: (maat van de bemanning, houding)
    # Houding per beeld, naar wat er in het verhaal gebeurt. Een bemanning roeit in de maat, dus
    # staat een beeld overal op dezelfde fase; een dict per man kan, voor een golf van posities.
    1: (.86, "vooruit"),       # uitvaren: de bladen vangen net het water
    2: (.86, "trek"),          # door de golf: volle slag
    3: (.86, "trek"),          # de walvis vlakbij: doorhalen
    4: (.86, "trek"),          # Queequeg werpt, de anderen houden de vaart erin
    6: (.86, "trek"),
    7: (.86, "vooruit"),       # de walvis is gezonken: de bladen liggen plat, de boot glijdt uit
}
RAAK = ("doft-", "queequeg", "roeier-", "riem-", "dol-")
# In beeld 4 staat Queequeg op en werpt; zijn bank, dol en riem zijn daar apart voor gemeten.
OVERSLAAN = {4: {"queequeg", "riem-queequeg", "dol-queequeg"}}   # riem-queequeg: zie werp_riem()
REDEN = "Nieuwe riem, nieuwe plek: greep in zijn handen, blad in het water, man op zijn bank."


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def binnen(p):
    return 0 <= p[0] <= sloep.B and 0 <= p[1] <= sloep.D


def harpoen(bestaand, akkoord_=True):
    """Zet de werpspieg in zijn rechterhand. De art-set is zonder attributen gemaakt: hij staat met
    hangende armen, dus het ijzer kan niet hoger beginnen dan zijn vuist. Een opgeheven werparm is een
    nieuw artstuk, geen maatwijziging."""
    if "harpoen" not in bestaand or "queequeg" not in bestaand:
        return []
    (x0, y0), (x1, y1) = bestaand["queequeg"]["punten"]
    hand = M.get("handpunt", {}).get("queequeg-staat")
    if not hand:
        return []
    hx, hy = x0 + hand[0] * (x1 - x0), y0 + hand[1] * (y1 - y0)
    p = bestaand["harpoen"]["punten"]
    ax, ay = p[2][0] - p[0][0], p[2][1] - p[1 - 1][1]
    l = math.hypot(ax, ay) or 1
    akt = [{"wat": "zet", "id": "harpoen",
            "punten": [[round(hx, 1), round(hy, 1)],
                       [round(hx + ax / l * l / 2, 1), round(hy + ay / l * l / 2, 1)],
                       [round(hx + ax, 1), round(hy + ay, 1)]],
            "reden": "In zijn rechterhand, op de maat die `handpunt` in maten.json meet."}]
    if akkoord_:
        akt.append({"wat": "status", "id": "harpoen", "status": "akkoord",
                    "status_reden": "Hand van de staande Queequeg, gemeten uit zijn art."})
    return akt


def bouw(n, bestaand):
    """Bouwt de bemanning van dit beeld, op de boot en de dollen zoals ze nu in het werk staan.

    De maten komen uit de `boot`-item zelf, niet uit een tabel: verplaatst of schaalt de speler de
    boot, dan loopt de bemanning mee. Een dol die de speler gezet heeft, blijft staan en de riem krijgt
    zijn hoek; valt die dol buiten het beeld, dan is er geen riem mogelijk en mag de agent een plek
    bieden — de speler beslist. ANKER houdt alleen nog de factor per beeld.
    """
    km, houd = ANKER[n]
    (bx, by), (x1, y1) = bestaand["boot"]["punten"]
    sx, sy = (x1 - bx) / 1376, (y1 - by) / 768

    def P(x, y):
        return [round(bx + sx * x, 1), round(by + sy * y, 1)]

    sleutel = ("queequeg", "bakboord-voor", "stuurboord-achter", "roeier-3")
    klaar = {}
    for k in sleutel:
        it = bestaand.get(f"dol-{k}")
        if it is not None and it.get("herkomst") == "jij" and all(binnen(p) for p in it["punten"]):
            klaar[k] = [list(map(float, q)) for q in it["punten"]]
    groepen, _, _ = sloep.bouwen(M, P, nieuw, km * sy / .62, houding=houd, dol_klaar=klaar)
    return {a["id"]: a for g in groepen for a in g}


def werp_riem(n, bestaand, akkoord_=True):
    """In beeld 4 staat Queequeg op en werpt: zijn riem rust in zijn dol, zijn handen zijn vrij.

    De boeking van het boek is dat de voorman bij de werpslag zijn riem in de dol laat liggen. De
    riem houdt dezelfde 8,8 graden als de anderen en valt door zijn dol — anders staat er een los
    hout in beeld en klopt de controle niet — maar hij houdt hem niet vast. Daarom gaat `man` eraf.
    """
    if n != 4 or "riem-queequeg" not in bestaand or "dol-queequeg" not in bestaand:
        return [] if "harpoen" not in bestaand else harpoen(bestaand)
    d = bestaand["dol-queequeg"]["punten"]
    px, py = (d[0][0] + d[-1][0]) / 2, (d[0][1] + d[-1][1]) / 2
    ux, uy = math.cos(sloep.HOEK), math.sin(sloep.HOEK)
    h = sloep.hoogte(bestaand["queequeg"]["punten"]) if hasattr(sloep, "hoogte") else \
        (bestaand["queequeg"]["punten"][1][1] - bestaand["queequeg"]["punten"][0][1])
    lengte = 4.9 / 1.35 * h
    gx, gy = px - ux * lengte * 1.35 / 4.9, py - uy * lengte * 1.35 / 4.9
    s_ = min(lengte, max(lengte * .35, sloep.tot_rand(gx, gy, ux, uy)))
    ar, ah = M["riem"]
    it = bestaand["riem-queequeg"]
    pun = [[round(gx, 1), round(gy, 1)], [round(px, 1), round(py, 1)],
           [round(gx + ux * s_, 1), round(gy + uy * s_, 1)]]
    akt = []
    if [[round(v) for v in q] for q in pun] != [[round(v) for v in q] for q in it["punten"]]:
        akt.append({"wat": "zet", "id": "riem-queequeg", "punten": pun,
                    "reden": "Rust in zijn dol: hij staat en werpt, dus hij houdt hem niet vast."})
    ex = {"man": None, "breed": round(s_ * ar / ah, 1)}
    if any((it.get("extra") or {}).get(k) != v for k, v in ex.items()):
        akt.append({"wat": "extra", "id": "riem-queequeg", "extra": ex})
    if akkoord_ and akt:
        akt.append({"wat": "status", "id": "riem-queequeg", "status": "akkoord",
                    "status_reden": "Riem in de dol, handen vrij: de werpslag."})
    return akt


def een(n, doen, akkoord):
    ag = Agent(n=n)
    doc = ag.lees()
    bestaand = {i["id"]: i for i in doc["items"]}
    # Een dol van de speler die buiten het beeld valt, kan niet: daar mag de agent een plek voor bieden
    # en de speler beslist. De overige stukken van de speler blijven zoals ze staan.
    buitenspel = {i for i in bestaand if i.startswith("dol-") and bestaand[i].get("herkomst") == "jij"
                  and not all(binnen(p) for p in bestaand[i]["punten"])}
    akt, gemist = [], []
    akt += werp_riem(n, bestaand, akkoord) + harpoen(bestaand, akkoord)
    for id_, a in bouw(n, bestaand).items():
        if not id_.startswith(RAAK) or id_ in OVERSLAAN.get(n, set()):
            continue
        it = bestaand.get(id_)
        if not it:
            gemist.append(id_)
            continue
        if it.get("herkomst") == "jij" and id_ not in buitenspel:
            for x in [x for x in akt if x["id"] == id_]:        # de speler heeft hier aan gezeten
                akt.remove(x)
            gemist.append(f"{id_} (eigen)")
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
    if not doen or not [a for a in akt if a["wat"] != "status"]:
        pass
    if not doen:
        return
    # Eerst de plekken, daarna het oordeel: een batch die geweigerd wordt, schrijft niets. Zo blijven
    # stukken die op de speler wachten over in de log, in plaats van dat alles vervalt.
    plek = [a for a in akt if a["wat"] != "status"]
    d = ag.doe(*plek) if plek else doc
    print(f"   {len(plek)} plekken weggeschreven, rev {d['rev']}")
    vonnis = [a for a in akt if a["wat"] == "status"
              and a["id"] not in {i["id"] for i in d["items"] if i.get("strijd") or i.get("beslis")
                                  or i.get("opmerking")}]
    if vonnis:
        d = ag.doe(*vonnis)
        print(f"   {len(vonnis)} goedgekeurd, rev {d['rev']}")
    for c in d["controles"]:
        if not c["ok"]:
            print("   KLOPT NIET:", c["tekst"])
    for i in d["items"]:
        if i.get("strijd"):
            print(f"   JIJ MOET KIEZEN: {i['naam']}")


if __name__ == "__main__":
    doen = "--doen" in sys.argv
    akkoord = "--akkoord" in sys.argv
    ns = [int(v) for v in sys.argv[1:] if v.isdigit()]
    for n in ns or [1]:
        if n not in ANKER:
            print(f"beeld {n}: overgeslagen (daar staat of ligt de boot anders)")
            continue
        een(n, doen, akkoord)
