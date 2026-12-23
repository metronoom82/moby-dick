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


def middelpunt(punten):
    """Het gemiddelde van de punten van een stuk: bij een doos is dat het hart, bij een punt dat punt."""
    return tuple(sum(q[k] for q in punten) / len(punten) for k in (0, 1))


def verschoven(it, a):
    """De afstand tussen waar een stuk staat en waar de bouw het hebben wil (middelpunt-middelpunt)."""
    c0, c1 = middelpunt(it["punten"]), middelpunt(a["punten"])
    return math.hypot(c1[0] - c0[0], c1[1] - c0[1])


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def binnen(p):
    return 0 <= p[0] <= sloep.B and 0 <= p[1] <= sloep.D


GREEP = 0.35   # greep op de steel: vanaf hier begint het ijzer voorbij de vuist


def knijpt(p, maat, grens=.03):
    """Staat een doos in de verhouding van zijn tekening? Dezelfde regel als het programma meet."""
    (x0, y0), (x1, y1) = p
    if not (x1 - x0) or not (y1 - y0):
        return True
    return abs(((x1 - x0) / (y1 - y0)) / (maat[0] / maat[1]) - 1) > grens


def werp_man(n, bestaand):
    """Geef de staande Queequeg in beeld 4 zijn werparm. De tekening is van de agent (`plaatje`), de doos niet.

    De nieuwe art is bredér — 118 px tegen 65 — omdat zijn arm omhoog gaat, niet omdat hij groter wordt:
    kroon tot zool is dezelfde 177 px. De doos volgt daarom het ene punt van zijn lichaam dat geen houding
    kent: de heup, in beide tekeningen gemeten (`heuppunt` in maten.json). Zijn voeten blijven op dek,
    zijn kop staat 12 px lager omdat hij naar achteren leunt, en de vuist komt 90 px hoger dan hangend.

    Het stuk staat op naam van de speler, dus de tool mag de doos niet verzetten: `zet` biedt een plek en
    de speler kiest. Zolang die keuze openstaat, staat de art in de oude, smalle doos en is hij geknepen.

    Alleen in beeld 4 — of op een stuk dat de werparm al draagt. In de roeiende beelden hangt zijn hand aan
    zijn riem en hoort `hand` bij zijn zittende art; daar zou deze maat elke riem naar zijn vuist sleuren.
    """
    it = bestaand.get("queequeg")
    h, maat = M.get("heuppunt", {}), M.get("bemanning", {}).get("queequeg-werp")
    if not it or not maat or not h.get("queequeg-werp") or not h.get("queequeg-staat"):
        return [], None
    if n != 4 and it.get("beeld") != "queequeg-werp":
        return [], None
    hand = M.get("handpunt", {}).get("queequeg-werp")
    akt = []
    if it.get("beeld") != "queequeg-werp":
        akt += _werp_doos(it, h["queequeg-staat"], h["queequeg-werp"], maat)
    elif knijpt(it["punten"], maat):
        # hij draagt de arm al, maar de doos is van de vorige tekening: 0,58 × zijn eigen breedte. Alleen
        # de vorm hoeft terug — zijn maat is van de speler. Hij sjouwde hem onlangs naar 98 x 268, dus de
        # corretie houdt zijn hoogte en zijn heup aan en rekent alleen de breedte uit de art: 268 x 118/186
        # = 170 px. `tekening=False`: de art staat er al, een tweede `plaatje` zou hem onnodig op open
        # zetten. Of zijn hoogte klopt met de vergrendelde skaal van de bemanning is zijn besluit, niet dit.
        akt += _werp_vorm(it, maat, h["queequeg-werp"])
    # het stuk zoals het eruitziet zodra de speler kiest: de tool hangt het ijzer aan die doos op, niet aan
    # de doos van nu. Anders wijst de aanbieding zes px langs zijn vuist als hij "kies de agent" doet.
    bied = [a["punten"] for a in akt if a["wat"] == "zet"]
    nieuw = {"punten": (bied or [(it.get("strijd") or {}).get("punten", it["punten"])[0:2]])[0].copy(),
             "beeld": "queequeg-werp", "extra": {**(it.get("extra") or {}), "hand": hand}}
    if hand and (it.get("extra") or {}).get("hand") != hand:   # de controle meet aan deze breuk
        akt.append({"wat": "extra", "id": "queequeg", "extra": {"hand": hand},
                    "reden": "Zijn vuist is geen gok meer: gemeten uit de werparm, en het ijzer hangt ervan."})
    return akt, nieuw


def _werp_doos(it, a, b, maat, tekening=True):
    """De plaatje- en zet-akties voor de werparm; de doos volgt zijn heup, niet zijn armen."""
    (x0, y0), (x1, y1) = it["punten"]
    hx, hy = x0 + a[0] * (x1 - x0), y0 + a[1] * (y1 - y0)
    x, y = round(hx - b[0] * maat[0], 1), round(hy - b[1] * maat[1], 1)
    doos = {"wat": "zet", "id": "queequeg", "punten": [[x, y], [round(x + maat[0], 1), round(y + maat[1], 1)]],
            "reden": "Zelfde heup, zelfde voetgrond — de doos is breder omdat zijn arm omhoog gaat. "
                     "Klik op Queequeg en kies de agent, anders blijft hij in de smalle doos geknepen."}
    # (niet `[] if not tekening else [...] + [doos]` — die voorwaarde slurpt de som en geeft dan niets)
    return ([doos] if not tekening else
            [{"wat": "plaatje", "id": "queequeg", "beeld": "queequeg-werp",
             "reden": "Er is een werparm: hij gooit, dus hij staat niet met hangende armen. "
                      "Kroon tot zool dezelfde 177 px, gemeten uit de gekozen kandidaat."}] + [doos])


def _werp_vorm(it, maat, heup):
    """De doos rechtzetten zonder zijn maat aan te raken: zelfde hoogte, zelfde heup, breedte uit de art."""
    (x0, y0), (x1, y1) = it["punten"]
    hh, ww = y1 - y0, round((y1 - y0) * maat[0] / maat[1], 1)
    hx = x0 + heup[0] * (x1 - x0)
    return [{"wat": "zet", "id": "queequeg", "punten": [[round(hx - heup[0] * ww, 1), round(y0, 1)],
                                                        [round(hx - heup[0] * ww + ww, 1), round(y1, 1)]],
             "reden": f"Zelfde hoogte ({round(hh)} px) en zelfde heup, maar de breedte volgt zijn tekening: "
                      f"{ww} px bij 118/186. Verder schuif ik niets aan jouw stuk."}]


def harpoen(bestaand, akkoord_=True):
    """Hang het werpspieg in zijn rechtervuist.

    Het ijzer heeft geen eigen maat: de speler wijst er drie punten voor aan en de tool zet er één ding
    op — de handpunt wint. Richting en lengte blijven de zijne, de lijf wordt verschoven tot de steel door
    de vuist gaat, op GREEP van de kont af. Zonder die greep (kont = vuist) houdt hij het ijzer vast alsof
    hij het aan een stok heft: geen kont meer achter de hand.

    De handpunt hoort bij de art die hij draagt. `queequeg-staat` hangt de armen langs het lichaam en
    kende geen werparm — vandaar een eigen stuk, `queequeg-werp`, uit `previews/whaleboat-werp-arm-v01/`
    (kroon tot zool op zijn 177 px, vuist boven de kop). De armen-hangende maat van toen blijft in de
    code zitten: een stuk zonder handpunt in `maten.json` levert geen actie, geen verzonnen punt.
    """
    if "harpoen" not in bestaand or "queequeg" not in bestaand:
        return []
    (x0, y0), (x1, y1) = bestaand["queequeg"]["punten"]
    hand = M.get("handpunt", {}).get(bestaand["queequeg"].get("beeld", "queequeg-staat"))
    if not hand:
        return []
    hx, hy = x0 + hand[0] * (x1 - x0), y0 + hand[1] * (y1 - y0)
    p = bestaand["harpoen"]["punten"]
    ax, ay = p[2][0] - p[0][0], p[2][1] - p[0][1]
    l = math.hypot(ax, ay) or 1
    ux, uy = ax / l, ay / l
    bx, by = hx - ux * GREEP * l, hy - uy * GREEP * l          # kont van de steel, achter de vuist
    akt = [{"wat": "zet", "id": "harpoen",
            "punten": [[round(bx, 1), round(by, 1)],
                       [round(bx + ux * l / 2, 1), round(by + uy * l / 2, 1)],
                       [round(bx + ax, 1), round(by + ay, 1)]],
            "reden": f"Door zijn rechtervuist op {int(GREEP * 100)} % van de kont, gemeten uit "
                     f"`{bestaand['queequeg'].get('art')}`; richting en lengte van jouw drie punten."}]
    # zijn breedte volgt de art, niet een gok: `harpoen.png` meet 26 x 303, [breed, lengte] zoals `riem`.
    # Bij een staaf van 290 px hoort dan een doos van 24,9 px breed — anders wordt het ijzer halveerd
    # getekend, precies zoals de verrekende riemen van de roeiers.
    db, dl = (M.get("benodigd", {}).get("harpoen") or [26, 303])[:2]
    breed = round(l * db / dl, 1)
    if round((bestaand["harpoen"].get("extra") or {}).get("breed", 0), 1) != breed:
        akt.insert(1, {"wat": "extra", "id": "harpoen", "extra": {"breed": breed},
                       "reden": f"Breedte uit de art zelf: {db} px bij een lengte van {dl}, "
                                f"op {l:.0f} px getekend is dat {breed} px."})
    if akkoord_:
        akt.append({"wat": "status", "id": "harpoen", "status": "akkoord",
                    "status_reden": "Ijzer door de gemeten vuist van de werpende Queequeg."})
    return akt


FASEN = ("vooruit", "trek", "einde")     # de drie houdingen van één slag, zoals de art ze tekent


def bouw(n, bestaand, houding=None):
    """Bouwt de bemanning van dit beeld, op de boot en de dollen zoals ze nu in het werk staan.

    De maten komen uit de `boot`-item zelf, niet uit een tabel: verplaatst of schaalt de speler de
    boot, dan loopt de bemanning mee. Een dol die de speler gezet heeft, blijft staan en de riem krijgt
    zijn hoek; valt die dol buiten het beeld, dan is er geen riem mogelijk en mag de agent een plek
    bieden — de speler beslist. ANKER houdt alleen nog de factor per beeld.

    `houding` zet een fase naar keuze, voor het proefspelen; zonder die regel doet het beeld zelf mee
    (ANKER) en schrijft dit script de riemen in zoals het verhaal ze vraagt.
    """
    km, houd = ANKER[n]
    houd = houding or houd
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


def cyclus(doc):
    """De drie houdingen van één slag, op de maten van dit beeld. Leest alleen, schrijft niets.

    Roeien over golven is een vraag over beweging: blijft in elke fase de greep in zijn handen, gaat
    het blad onder de waterspiegel, en houdt de dol het uit als de boot op de deining gaat? Daar geef
    je geen antwoord op door stil te staan, dus dit laat precies zien wat `bouw` per fase zou zetten —
    zonder dat er één regel in het werk verandert. De speler houdt dus zijn eigen stukken.
    """
    n, bestaand = doc["beeld"], {i["id"]: i for i in doc["items"]}
    if n not in ANKER:
        raise KeyError("In dit beeld roeit niemand: de sloep ligt om")
    if "boot" not in bestaand:
        raise KeyError("Er staat geen boot in dit beeld")
    fasen = []
    meer = {}
    for f in FASEN:
        stukken = {}
        for id_, a in bouw(n, bestaand, houding=f).items():
            # de boot hoort mee: hij is het anker van de slag en hij moet met de deining meegaan
            if id_ in OVERSLAAN.get(n, set()):
                # wie er niet roeit (beeld 4: de staande werp) blijft zoals de speler hem gezet heeft
                it = bestaand.get(id_)
                if it:
                    meer[id_] = {"soort": it["soort"], "laag": it["laag"], "beeld": it.get("beeld"),
                                 "punten": it["punten"], "extra": it.get("extra") or {}}
                continue
            if id_ == "boot" or id_.startswith(RAAK):
                stukken[id_] = {"soort": a["soort"], "laag": a["laag"], "beeld": a.get("beeld"),
                                "punten": a["punten"], "extra": a["extra"]}
        fasen.append({"houding": f, "stukken": stukken})
    vast = {id_: {"soort": it["soort"], "laag": it["laag"], "beeld": it.get("beeld"),
                  "punten": it["punten"], "extra": it.get("extra") or {}}
            for id_, it in bestaand.items()
            if it.get("beeld") and (id_ == "walvis" or id_.startswith(("water-", "golf-")))}
    # De golven zoals ze in dit beeld gemeten zijn (of nog niet): de pagina raadpleegt niets bij.
    lijnen = {id_: {"punten": it["punten"], "soort": it["soort"], "status": it["status"]}
              for id_, it in bestaand.items() if it["laag"] in ("Golven", "Walvis") and it["soort"] in ("lijn", "vlak")}
    return {"beeld": n, "naam": doc.get("naam"), "maat": [sloep.B, sloep.D], "fasen": fasen,
            "vast": vast, "meer": meer, "lijnen": lijnen, "anker": list(ANKER[n])}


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
    # zijn lichaam, niet zijn doos: bij de werparm steekt de arm 9 px boven de kroon uit, en anders groeide
    # zijn riem mee met een houding. `bestaand["queequeg"]` is hier al het stuk zoals het er na een klik
    # uitziet (zie `een`), dus deze doos en deze art horen bij elkaar, ook als hij nu nog geknepen staat.
    q = bestaand["queequeg"]
    h = (q["punten"][1][1] - q["punten"][0][1]) * (1 - M.get("kroon", {}).get(q.get("beeld", "queequeg-staat"), 0.0))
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


def een(n, doen, akkoord, url=None):
    ag = Agent(n=n) if url is None else Agent(url=url, n=n)
    doc = ag.lees()
    bestaand = {i["id"]: i for i in doc["items"]}
    # Een dol van de speler die buiten het beeld valt, kan niet: daar mag de agent een plek voor bieden
    # en de speler beslist. De overige stukken van de speler blijven zoals ze staan.
    buitenspel = {i for i in bestaand if i.startswith("dol-") and bestaand[i].get("herkomst") == "jij"
                  and not all(binnen(p) for p in bestaand[i]["punten"])}
    akt, gemist = [], []
    man, nieuw = werp_man(n, bestaand)                          # de harpoen hangt aan de arm die hierna komt
    akt += man
    if nieuw:
        bestaand["queequeg"] = {**bestaand["queequeg"], **nieuw}
    akt += werp_riem(n, bestaand, akkoord) + harpoen(bestaand, akkoord)
    for id_, a in bouw(n, bestaand).items():
        if not id_.startswith(RAAK) or id_ in OVERSLAAN.get(n, set()):
            continue
        it = bestaand.get(id_)
        if not it:
            gemist.append(id_)
            continue
        if it.get("herkomst") == "jij" and id_ not in buitenspel:
            if id_.startswith("dol-") and verschoven(it, a) > 60:
                # de boot is verzet: zijn dol staat dan op de oude rand. Verplaatsen mag niet van de
                # agent — maar aanbieden op de nieuwe rand, met zijn eigen afmeting, moet wel.
                akt.append({"wat": "zet", "id": id_, "punten": a["punten"], "mee": True, "rev": doc["rev"],
                            "reden": "De boot staat nu anders: deze dol volgt zijn eigen rand mee. Verder"
                                     " hoef je niets te meten — het is dezelfde vierkante dol."})
                gemist.append(f"{id_} (aanbod)")
                continue
            for x in [x for x in akt if x["id"] == id_]:        # de speler heeft hier aan gezeten
                akt.remove(x)
            gemist.append(f"{id_} (eigen)")
            continue
        anders = [[round(q[0], 1), round(q[1], 1)] for q in a["punten"]] != [[round(q[0], 1), round(q[1], 1)]
                                                                            for q in it["punten"]]
        if anders:
            akt.append({"wat": "zet", "id": id_, "punten": a["punten"], "reden": REDEN, "rev": doc["rev"]})
        # zijn tekening volgt zijn fase. `ANKER` koos de slag per beeld en de maten komen uit diezelfde
        # fase, maar de `beeld` van een stuk is bij het aanzetten bepaald — veranderde later de fase, dan
        # tekende de man in een andere slag dan zijn handen en zijn riem meetten, en stond hij op 0,83
        # tot 1,20 × zijn eigen verhouding. Een tekening wisselen mag van de agent; de plek is van jou.
        if a.get("beeld") and it.get("beeld") != a["beeld"]:
            akt.append({"wat": "plaatje", "id": id_, "beeld": a["beeld"],
                        "reden": f"Zijn tekening volgt de fase van beeld {n} ({(ANKER[n][1] if not isinstance(ANKER[n][1], dict) else ANKER[n][1].get(id_, ANKER[n][1].get('alle')))}): "
                                 "anders is hij geknepen of gerekt ten opzichte van zijn eigen metingen."})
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
        elif a["wat"] == "plaatje":
            print(f"   {a['id']:16} tekening {a['beeld']}")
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
    url = None
    if "--url" in sys.argv:
        url = sys.argv[sys.argv.index("--url") + 1]
    for n in ns or [1]:
        if n not in ANKER:
            print(f"beeld {n}: overgeslagen (daar staat of ligt de boot anders)")
            continue
        een(n, doen, akkoord, url)
