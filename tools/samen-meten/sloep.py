"""De sloep met banken, dolken, mannen en riemen, opgemaakt uit art/maten.json.

Alles rekent vanaf de plek van de boot, zodat alles in elk beeld bij elkaar past.
begin_beeld_1.py en begin_beeld_2.py gebruiken dit.

Maten van de mannen: de art zelf al groter wordt van voren naar achteren (156 tot 470 px). KM is daar
nog eenmaal overheen, de maat van de boot in dit beeld.
"""
import math

# art-id, naam, bank in de boot, boord van zijn riem, sleutel van de dol, reden
MANNEN = [
    ("queequeg", "Queequeg", 0, "sterboord", "queequeg", (.50, .37),
     "Boek: de harpoenier trekt de voorste riem, vlak bij de boeg, met zijn rug naar de walvis."),
    ("roeier-1", "Roeier 1", 1, "bakboord", "bakboord-voor", (.50, .45), "Tweede van voren. Riem aan bakboord."),
    ("roeier-2", "Roeier 2", 2, "sterboord", "stuurboord-achter", (.41, .36), "Derde van voren. Riem aan stuurboord."),
    ("roeier-3", "Roeier 3", 3, "bakboord", "roeier-3", (.48, .36), "Het dichtst bij jou. Riem aan bakboord."),
]
B, D = 1365, 768               # het beeld: hier mag het blad niet buiten vallen


def tot_rand(x, y, ux, uy, marge=40):
    """Hoe ver een lijn vanaf (x, y) in richting (ux, uy) binnen het beeld blijft."""
    k = []
    if abs(ux) > 1e-6:
        k.append(((B - marge) - x) / ux if ux > 0 else (marge - x) / ux)
    if abs(uy) > 1e-6:
        k.append(((D - marge) - y) / uy if uy > 0 else (marge - y) / uy)
    return min(k) if k else 1e9
HEUP = .56                     # heup op deel van de zittende figuur, met het oog bepaald
# De hoek die een riem op het scherm maakt in de oude storyboardtekening: 8 graden, gemeten aan de
# bladen buiten de boot, aan beide kanten. Valgt een dol buiten het beeld, dan is dit de enige hoek
# die nog klopt met de tekening.
HOEK = math.radians(8)
R = 11                         # straal van een dol die nog getekend moet worden


def rand_y(M, x):
    """y van de verschansing (bovenrand van de boeg) op dibb x, uit de getraceerde lijn van de boot."""
    p = M["rand_lijn"]
    for (x0, y0), (x1, y1) in zip(p, p[1:]):
        if x0 <= x <= x1:
            return y0 + (y1 - y0) * (x - x0) / max(1, x1 - x0)
    return p[-1][1]


def raak(p, x, y, ux, uy, zij=1., minst=24):
    """Waar een lijn vanaf (x, y) in richting (ux, uy) de verschansing snijdt.

    De riem rust op zijn dol, en zijn dol ligt op de rand van de boot. Deze vindplaats is de
    snijding van beide, dus de riem gaat er gegarandeerd doorheen en houdt de hoek van de
    tekening. `zij` is de kant die hij roeit: -1 bakboord, 1 sterboord.
    """
    beste = None
    for (x0, y0), (x1, y1) in zip(p, p[1:]):
        dx, dy = x1 - x0, y1 - y0
        det = ux * dy - uy * dx
        if abs(det) < 1e-6:
            continue
        t = ((x0 - x) * dy - (y0 - y) * dx) / det      # afstand langs de riem
        s = ((x0 - x) * uy - (y0 - y) * ux) / det      # afstand langs de rand
        if t < 0 or not 0 <= s <= 1:
            continue
        px_, py_ = x + ux * t, y + uy * t
        if (px_ - x) * zij < minst:
            continue
        if beste is None or t < beste[0]:
            beste = (t, px_, py_)
    return None if beste is None else (beste[1], beste[2])


def bouwen(M, P, nieuw, KM, houding="trek", boot_rede=None, dol_klaar=None):
    """Geeft (groepen, dollen) terug. Eerst de boot, dan per man, dan de dolken.

    P(x, y)       zet een punt in de boot van 1376 bij 768 om naar een punt in het beeld
    nieuw(...)    maakt een item, zoals in begin_beeld_N.py
    houding       één fase voor de hele bemanning, of een dict {art-id: fase} (sleutel "alle" als rest)
    dol_klaar     {sleutel: [punt, punt]} van dollen die al gemeten zijn; die blijven zoals ze staan
    """
    # Dolken: waar zijn riem de rand van de boot snijdt. De rand is getraceerd uit de pixels van
    # boot.png (`rand_lijn` in maten.json) en de hoek van de riem is gemeten in de oude tekening.
    # Twee van de vier dollen staan ook echt in de tekening: die snijden op 6 tot 8 px na.
    rand_c = [P(x, y) for x, y in M["rand_lijn"]]
    dollen = {}
    naam_van = {"queequeg": "Queequeg", "bakboord-voor": "roeier 1", "stuurboord-achter": "roeier 2", "roeier-3": "roeier 3"}

    boot = [nieuw("boot", "Boot", "Boot", "beeld", [P(0, 0), P(1376, 768)],
                   boot_rede or "De lege sloep die we al hadden, lager gezet. Zo blijft er vooral zee in beeld.",
                   beeld="boot", leeg_boven=round(M["dollen"][0][1] / 768, 3))]
    banken, mensen, riemen = [], [], []
    for k, (id_, titel, zit, zijde, dol, hand, reden) in enumerate(MANNEN):
        x0, t, x1, b = M["doften"][k]
        p0, p1 = P(x0, t), P(x1, b)
        banken.append(nieuw(f"doft-{k + 1}", f"Bank van {titel.replace('Roeier', 'roeier')}", "Boot", "beeld",
                            [p0, p1],
                            "Voorste bank, gemeten in de tekening." if not k else
                            "Gemeten in de tekening. Ligt voor de benen van de man erachter.",
                            "gemeten", f"doft-{k + 1}", bij="boot"))
        pose = houding.get(id_, houding.get("alle", "vooruit")) if isinstance(houding, dict) else houding
        # Waar zijn vuisten in zijn eigen tekening zitten, is gemeten (`handpunt` in maten.json) en niet
        # geraad: de fase bepaalt het, en de riem moet door dat punt. Zonder meting blijft de ouderwetse.
        hand = M.get("handpunt", {}).get(f"{id_}-{pose}") or hand
        w, h = (v * KM for v in M["bemanning"][f"{id_}-{pose}"])
        # Een roeier zit in het midden van zijn bank en leunt naar de kant waar hij trekt. Zet je hem
        # precies op de aslijn, dan schuift hij in dit perspectief volledig achter zijn voorman.
        mx = round((p0[0] + p1[0]) / 2 + (.55 * w if zijde == "sterboord" else -.55 * w), 1)
        top = p0[1] + (p1[1] - p0[1]) * .45 - HEUP * h
        mensen.append(nieuw(id_, titel, "Bemanning", "beeld", [[round(mx - w / 2, 1), round(top, 1)],
                                                              [round(mx + w / 2, 1), round(top + h, 1)]],
                            reden, beeld=f"{id_}-{pose}", bij="boot", doft=f"doft-{k + 1}", heup=HEUP,
                            hand=list(hand)))
        hx, hy = mx - w / 2 + hand[0] * w, top + hand[1] * h
        zij = 1. if zijde == "sterboord" else -1.
        ux, uy = zij * math.cos(HOEK), math.sin(HOEK)
        klaar = (dol_klaar or {}).get(dol)
        if klaar:                                        # een dol van de speler blijft, hoek volgt uit hem
            ax, ay = (klaar[0][0] + klaar[1][0]) / 2, (klaar[0][1] + klaar[1][1]) / 2
            if 0 <= ax <= B and 0 <= ay <= D:
                l = math.hypot(ax - hx, ay - hy) or 1
                ux, uy = (ax - hx) / l, (ay - hy) / l
        p = rand_c if not klaar else None
        v = raak(p, hx, hy, ux, uy, zij) if p else (ax, ay)
        if v is None:                                    # geen snijding: dan de rand boven zijn eigen bank
            px_ = x1 if zijde == "sterboord" else x0
            v = P(px_, rand_y(M, px_) - 8)
            l = math.hypot(v[0] - hx, v[1] - hy) or 1
            ux, uy = (v[0] - hx) / l, (v[1] - hy) / l
        dx, dy = v
        dollen[dol] = [[round(dx - R, 1), round(dy - R, 1)], [round(dx + R, 1), round(dy + R, 1)]]
        # De greep eindigt net voor zijn vuisten: een duim greep achter de handen, niet meer. Loopt de
        # lijn verder door, dan ligt er een dwarslat over de boot en dat leest als een leuning.
        gx, gy = hx - ux * .05 * h, hy - uy * .05 * h
        # Riem van 4,9 m naast een zittende man van 1,35 m. Past die niet in het beeld, dan loopt hij
        # tot aan de rand: het blad moet te zien blijven, zoals in de oude storyboardtekening.
        lengte = 4.9 / 1.35 * h
        getekend = min(lengte, max(lengte * .35, tot_rand(gx, gy, ux, uy)))
        ar, ah = M["riem"]
        riemen.append(nieuw(f"riem-{id_}", f"Riem van {titel.replace('Roeier', 'roeier')}", "Riemen", "riem",
                            [[round(gx, 1), round(gy, 1)], [round(dx, 1), round(dy, 1)],
                             [round(gx + ux * getekend, 1), round(gy + uy * getekend, 1)]],
                            f"Lengte van 4,9 m; hier {getekend / lengte:.0%} daarvan, anders valt het blad "
                            "buiten beeld. Greep in zijn handen, door zijn dol.", beeld="riem",
                            bij="boot", man=id_, dol=f"dol-{dol}", breed=round(getekend * ar / ah, 1)))
    dol_items = [nieuw(f"dol-{k}", f"Dol van {naam_van[k]}", "Riemen", "beeld", v,
                        "Staat al in de tekening." if k in ("bakboord-voor", "stuurboord-achter")
                        else "Ontbreekt in de tekening. Moet er op deze plek bij.",
                        "gemeten" if k in ("bakboord-voor", "stuurboord-achter") else "voorstel", bij="boot")
                 for k, v in dollen.items()]
    groepen = [[boot[0]]]
    for k in range(4):
        groepen.append([banken[k], mensen[k], riemen[k]])
    groepen.append(dol_items)
    return groepen, dollen, {m["id"]: m for m in mensen}
