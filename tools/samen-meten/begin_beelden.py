#!/usr/bin/env python3
"""Beeld 3 tot en met 7 meten, en de nieuwe lagen eraan hangen.

Eerst de maten: elk nieuw stuk art gaat als maat in het programma, met een leeg vak op de plek die
gemeten of berekend is. Pas daarna komt de tekening erbij, met `plaatje`. Zo is in het log te zien
dat er gemeten is vóórdat er getekend is, en blijft de maat leidend voor de art.

    python3 tools/samen-meten/begin_beelden.py 3 4 5 6 7          maten zetten
    python3 tools/samen-meten/begin_beelden.py 4 --teken          tekeningen eraan hangen
"""
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from agent import Agent  # noqa: E402
import sloep  # noqa: E402

M = json.loads((Path(__file__).parent / "art/maten.json").read_text())
B = M["benodigd"]
NIEUW = {"groen-water", "spuit", "regen", "walvis-dicht", "queequeg-staat", "harpoen", "lantaarn",
         "golf-voor", "golf-achter", "omslag", "queequeg-water", "roeier-1-water", "roeier-2-water",
         "roeier-3-water"}
KIES = 3 if "--teken" in sys.argv else 0
BEELD = int(sys.argv[1]) if sys.argv[1:2] and sys.argv[1].isdigit() else 3


def P(bx, by, ky):
    def p(x, y):
        return [round(bx + x, 1), round(by + ky * y, 1)]
    return p


def nieuw(id_, naam, laag, soort, punten, reden, herkomst="voorstel", beeld=None, **extra):
    return {"wat": "nieuw", "id": id_, "naam": naam, "laag": laag, "soort": soort, "punten": punten,
            "reden": reden, "herkomst": herkomst, "beeld": beeld, "extra": extra}


def bak(bx, by, ky, km, houding, rede):
    return sloep.bouwen(M, P(bx, by, ky), nieuw, km, houding=houding, boot_rede=rede)


def waterlijn(n, x):
    g = M["zee_2"] if n == 2 else M["zee_rest"][str(n)]
    return min(g["top"], key=lambda t: 0) if not g["top"] else g["top"][g["x"].index(min(g["x"], key=lambda v: abs(v - x)))]


def bouw(n):
    """De groepen van één beeld, en de rij tekeningen die er later aan vastkomen."""
    teken = []

    def houd(a):
        if a.get("beeld") in NIEUW:
            teken.append({"wat": "plaatje", "id": a["id"], "beeld": a.pop("beeld"),
                          "reden": "Gewerkt op de maat die hier eerder gemeten is."})
        return a

    horizon = M["zee_rest"][str(n)]["horizon"] if n != 2 else M["zee_2"]["horizon"]
    groen = B["groen-water"]
    if n == 3:
        groepen, dollen, _ = bak(-5, 420, .62, .86, "trek",
                                 "De sloep van beeld 1, hier op de kalme zee. De mannen kijken naar het groene water.")
        g = [nieuw("horizon", "Horizon", "Golven", "lijn", [[0, horizon], [1365, horizon]],
                   "Zelfde horizon als in beeld 1 en 2.", "gemeten"),
             houd(nieuw("groen", "Groen water", "Golven", "beeld", [[groen[2], groen[3]], [groen[2] + groen[0], groen[3] + groen[1]]],
                        "Boek: het water verkleurt waar de walvis onder ligt. Vak overgenomen uit de pixels van beeld 3.",
                        "gemeten", "groen-water")),
             nieuw("walvis-onder", "Walvis onder water", "Walvis", "punt", [[296, 353]],
                   "De plek waar hij zakt. Je ziet hem niet, alleen het lichtgroene water.", "voorstel")]
        for k, (x, s) in enumerate(((235, .30), (300, .38), (362, .27)), 1):
            w, h = round(B["spuit"][0] * s), round(B["spuit"][1] * s)
            g.append(houd(nieuw(f"spuit-{k}", f"Spuit {k}", "Walvis", "beeld", [[x - w // 2, 350 - h], [x + w // 2, 350]],
                                "Drie blazen van veraf, uit de opbouw van storyboard v2.", "voorstel", "spuit")))
        groepen.insert(0, g)
    elif n == 4:
        p = P(-5, 470, .62)
        groepen, dollen, mensen = bak(-5, 470, .62, .86, "vooruit",
                                      "De sloep van beeld 1, dichter bij de walvis. De mannen roeien nog, Queequeg staat op.")
        q = mensen["queequeg"]
        w, h = B["queequeg-staat"]
        voet = p(0, M["doften"][0][3])
        q["punten"] = [[604, voet[1] - h], [604 + w, voet[1]]]
        q["extra"]["doft"] = None
        q["beeld"], q["reden"] = None, "Boek: hij zet zijn riem vast, keert half om en staat op met het ijzer in de hand."
        teken.append({"wat": "plaatje", "id": "queequeg", "beeld": "queequeg-staat",
                      "reden": "Gewerkt op de hoogte die hier gemeten is: 210 px, 1,56 keer zijn zittende maat."})
        q["extra"]["hand"] = [.74, .30]
        r = next(a for a in groepen[1] if a["id"] == "riem-queequeg")
        gx, gy = q["punten"][0][0] + w * .74, q["punten"][0][1] + h * .30
        dx = (dollen["queequeg"][0][0] + dollen["queequeg"][1][0]) / 2
        dy = (dollen["queequeg"][0][1] + dollen["queequeg"][1][1]) / 2
        ux, uy = .98, -.18                                  # blad uit het water, naar achteren gericht
        r["punten"] = [[round(dx - 120 * ux, 1), round(dy - 120 * uy, 1)], [dx, dy],
                       [round(dx + 367 * ux, 1), round(dy + 367 * uy, 1)]]
        r["reden"] = "Zijn riem ligt vast in de dol, het blad uit het water. Zo staat het in het boek."
        r["extra"]["man"] = None
        ze = max(300, waterlijn(4, 900) + 34)          # de bil der baren ligt wat onder de optrekkende rand
        walvis = houd(nieuw("walvis-dicht", "Walvis van dichtbij", "Walvis", "beeld",
                            [[560, ze - B["walvis-dicht"][1]], [560 + B["walvis-dicht"][0], ze]],
                            "Het dier komt naast de boeg boven. Rand van het water is gemeten in zee-4.png.",
                            "gemeten", "walvis-dicht"))
        sp = houd(nieuw("spuit", "Spuit van de walvis", "Walvis", "beeld",
                        [[986, ze - B["walvis-dicht"][1] - 96], [986 + B["spuit"][0], ze - B["walvis-dicht"][1] + 34]],
                        "De blaas boven zijn rug, uit dezelfden art.", "voorstel", "spuit"))
        ax, ay = .97, -.243                                 # van de hand naar de rug van de walvis
        harp = houd(nieuw("harpoen", "Harpoen", "Harpoen", "riem",
                          [[round(gx - 30 * ax, 1), round(gy - 30 * ay, 1)], [round(gx + 60 * ax, 1), round(gy + 60 * ay, 1)],
                           [round(gx + 260 * ax, 1), round(gy + 260 * ay, 1)]],
                          "Staat in de hand van Queequeg, punt richting de rug van de walvis. Staaf van 2,6 m, ijzer erop.", "voorstel", "harpoen",
                          man="queequeg", breed=round(290 * B["harpoen"][0] / B["harpoen"][1], 1)))
        top = [[x, y] for x, y in zip(M["zee_rest"]["4"]["x"], M["zee_rest"]["4"]["top"])]
        groepen.insert(0, [nieuw("horizon", "Horizon", "Golven", "lijn", [[0, horizon], [1365, horizon]],
                                 "Zee-4.png heeft dezelfde horizon als de andere beelden.", "gemeten"),
                           nieuw("water-rand", "Rand van het water", "Golven", "lijn", top,
                                 "Waar het water optrekt, punt voor punt uit de pixels van zee-4.png.", "gemeten"),
                           walvis, sp, harp,
                           houd(nieuw("regen", "Regen", "Golven", "beeld", [[0, 0], [1365, 768]],
                                      "Regen als losse laag, uit de opbouw van storyboard v2. Zo kan hij later bewegen.",
                                      "voorstel", "regen")),
                           nieuw("walvis-raakvlak", "Raakvlak van de walvis", "Walvis", "vlak",
                                 [[760, ze - 210], [900, ze - 232], [1040, ze - 216], [1040, ze - 40], [760, ze - 40]],
                                 "De rug, waar een harpoen blijven kan. Beginwaarde, pas vast na het proefspelen.",
                                 "voorstel", bij="walvis-dicht"),
                           nieuw("kreet", "Kreet: Stand up!", "Bemanning", "punt", [[700, 60]],
                                "Boek: "
                                "\"Stand up, and give it to him!\" De kreet komt in beeld, nog niet vast.",
                                "voorstel")])
    elif n == 5:
        # De sloep ligt om. Maten: boot van beeld 1 is 1376 px voor 8,5 m, dus 162 px op de meter.
        # Een rompdiepte van 1,63 m komt dan 264 px boven het water uit, en een man die drijft
        # steekt 0,73 m uit: 118 px op de maat van de boot. Dichterbij schaalt mee met 1,15 per plaats.
        ze = 520
        w, h = B["omslag"]
        groepen = [[
            houd(nieuw("boot-om", "Omlagende sloep", "Boot", "beeld", [[-5, ze - h], [-5 + w, ze]],
                       "Kiel boven, beide einden in het water. Getekend op deze maten, geen uitsnede uit oude art.",
                       "gemeten", "omslag")),
            houd(nieuw("water-voor", "Water voor de boot", "Golven", "beeld", [[0, 470], [1365, 771]],
                       "De rand van het water ligt hier lager dan in beeld 2: we kijken over de golf heen op de romp.",
                       "gemeten", "golf-voor")),
            houd(nieuw("regen", "Regen", "Golven", "beeld", [[0, 0], [1365, 768]],
                       "Zelfde regellaag als in beeld 4.", "voorstel", "regen")),
        ]]
        voor = [("queequeg", 430, 505, 145), ("roeier-1", 660, 510, 167),
                ("roeier-2", 900, 515, 192), ("roeier-3", 1170, 530, 222)]
        g = []
        for id_, x, bodem, hoog in voor:
            ar, a = B[f"{id_}-water"]
            w = round(hoog * ar / a)                               # breedte volgt de tekening, geen rek
            naam = id_.replace("queequeg", "Queequeg").replace("roeier", "Roeier")
            g.append(houd(nieuw(f"{id_}-water", f"{naam} in het water", "Bemanning", "beeld",
                                [[x - w // 2, bodem - hoog], [x + w // 2, bodem]],
                                "Romp, armen en vuisten uit zijn eigen figuur, geknipt waar het water komt "
                                "(water_bouw in maten.json). Hij houdt de romp vast.", "voorstel", f"{id_}-water")))
        groepen.append(g)
        groepen.append([nieuw("drijf-plek", "Bereik van de boot", "Boot", "vlak",
                               [[40, ze - 50], [1320, ze - 50], [1320, 700], [40, 700]],
                               "Alles waar je je aan vast kunt houden. Beginwaarde, pas vast na het proefspelen.", "voorstel")])
    elif n == 6:
        groepen, dollen, _ = bak(-5, 430, .62, .86, "trek",
                                 "De sloep van beeld 1, in de nacht. De mannen roeien langzaam, ze horen je.")
        w, h = B["lantaarn"]
        groepen.insert(0, [nieuw("horizon", "Horizon", "Golven", "lijn", [[0, horizon], [1365, horizon]],
                                 "In de nacht is de horizon amper te zien, maar hij staat op dezelfde hoogte.", "gemeten"),
                           houd(nieuw("lantaarn", "Lantaarn", "Boot", "beeld", [[656, 423], [656 + w, 423 + h]],
                                      "De lamp uit de herberg-art, losgesneden. Hij hangt bij de boeg, zoals in het boek.",
                                      "gemeten", "lantaarn", bij="boot")),
                           nieuw("licht-reeks", "Wat de lantaarn raakt", "Boot", "vlak",
                                 [[164, 465 - 260], [1204, 465 - 260], [1204, 465 + 260], [164, 465 + 260]],
                                 "De straal is 520 px, gemeten in het licht van beeld 6. Wat verder is, zie je niet.",
                                 "gemeten")])
    else:
        groepen, dollen, _ = bak(-5, 440, .62, .86, "trek",
                                 "De sloep van beeld 1. De ochtend is kalm en de Pequod komt uit de mist.")
        x0, y0, x1, y1 = M["zee_rest"]["7"]["pequod"]
        groepen.insert(0, [nieuw("horizon", "Horizon", "Golven", "lijn", [[0, horizon], [1365, horizon]],
                                 "Zee-7.png heeft dezelfde horizon als de andere beelden.", "gemeten"),
                           nieuw("pequod", "De Pequod", "Walvis", "vlak", [[x0, y0], [x1, y0], [x1, y1], [x0, y1]],
                                "Het schip is uit de pixels van zee-7.png gehaald: de omtrek van het donkere hout.",
                                "gemeten")])
    return groepen, teken


if __name__ == "__main__":
    url = next((v for v in sys.argv[1:] if v.startswith("http")), "http://127.0.0.1:8130")
    ag = Agent(url, BEELD)
    if not KIES and ag.lees()["items"]:
        raise SystemExit(f"Beeld {BEELD} is niet leeg; er is niets veranderd.")
    groepen, teken = bouw(BEELD)
    if KIES:
        for k in range(0, len(teken), 8):
            doc = ag.doe(*teken[k:k + 8])
        print(f"{len(teken)} tekeningen aan de maten gehangen in beeld {BEELD}")
    else:
        for g in groepen:
            doc = ag.doe(*g)
        print(f"{sum(len(g) for g in groepen)} maten gezet in beeld {BEELD}")
        for c in doc["controles"]:
            if not c["ok"]:
                print("KLOPT NIET ", c["tekst"])
        for i in doc["items"]:
            if i.get("opmerking") or i.get("beslis") or i.get("strijd"):
                print("WACHT OP JOU ", i["naam"])
