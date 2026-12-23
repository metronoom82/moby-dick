"""De sloep met banken, dolken, mannen en riemen, opgemaakt uit art/maten.json.

Alles rekent vanaf de plek van de boot, zodat alles in elk beeld bij elkaar past.
begin_beeld_1.py en begin_beeld_2.py gebruiken dit.

Maten van de mannen: de art zelf al groter wordt van voren naar achteren (156 tot 470 px). KM is daar
nog eenmaal overheen, de maat van de boot in dit beeld.
"""
import math

# art-id, naam, midden x in het beeld, hand als deel van de figuur, sleutel van de dol, reden
MANNEN = [
    ("queequeg", "Queequeg", 640, (.50, .37), "queequeg",
     "Boek: de harpoenier trekt de voorste riem, vlak bij de boeg, met zijn rug naar de walvis."),
    ("roeier-1", "Roeier 1", 782, (.50, .45), "bakboord-voor", "Tweede van voren. Riem aan bakboord."),
    ("roeier-2", "Roeier 2", 560, (.41, .36), "stuurboord-achter", "Derde van voren. Riem aan stuurboord."),
    ("roeier-3", "Roeier 3", 935, (.48, .36), "roeier-3", "Het dichtst bij jou. Riem aan bakboord."),
]
HEUP = .56                     # heup op deel van de zittende figuur, met het oog bepaald
R = 11                         # straal van een dol die nog getekend moet worden


def bouwen(M, P, nieuw, KM, houding="trek", boot_rede=None):
    """Geeft (groepen, dollen) terug. Eerst de boot, dan per man, dan de dolken.

    P(x, y)    zet een punt in de boot van 1376 bij 768 om naar een punt in het beeld
    nieuw(...) maakt een item, zoals in begin_beeld_N.py
    """
    dollen = {
        "bakboord-voor": [P(*M["dollen"][1][:2]), P(M["dollen"][1][2], M["dollen"][1][3] + 3)],
        "stuurboord-achter": [P(*M["dollen"][4][:2]), P(M["dollen"][4][2], M["dollen"][4][3] + 3)],
        "queequeg": [P(938 - R, 252 - R), P(938 + R, 252 + R)],
        "roeier-3": [P(122 - R, 484 - R), P(122 + R, 484 + R)],
    }
    naam_van = {"queequeg": "Queequeg", "bakboord-voor": "roeier 1", "stuurboord-achter": "roeier 2", "roeier-3": "roeier 3"}

    boot = [nieuw("boot", "Boot", "Boot", "beeld", [P(0, 0), P(1376, 768)],
                   boot_rede or "De lege sloep die we al hadden, lager gezet. Zo blijft er vooral zee in beeld.",
                   beeld="boot", leeg_boven=round(M["dollen"][0][1] / 768, 3))]
    banken, mensen, riemen = [], [], []
    for k, (id_, titel, mx, hand, dol, reden) in enumerate(MANNEN):
        x0, t, x1, b = M["doften"][k]
        banken.append(nieuw(f"doft-{k + 1}", f"Bank van {titel.replace('Roeier', 'roeier')}", "Boot", "beeld",
                            [P(x0, t), P(x1, b)],
                            "Voorste bank, gemeten in de tekening." if not k else
                            "Gemeten in de tekening. Ligt voor de benen van de man erachter.",
                            "gemeten", f"doft-{k + 1}", bij="boot"))
        w, h = (v * KM for v in M["bemanning"][f"{id_}-{houding}"])
        p0, p1 = P(x0, t), P(x1, b)
        top = p0[1] + (p1[1] - p0[1]) * .45 - HEUP * h
        mensen.append(nieuw(id_, titel, "Bemanning", "beeld", [[round(mx - w / 2, 1), round(top, 1)],
                                                              [round(mx + w / 2, 1), round(top + h, 1)]],
                            reden, beeld=f"{id_}-{houding}", bij="boot", doft=f"doft-{k + 1}", heup=HEUP, hand=list(hand)))
        hx, hy = mx - w / 2 + hand[0] * w, top + hand[1] * h
        dx = (dollen[dol][0][0] + dollen[dol][1][0]) / 2
        dy = (dollen[dol][0][1] + dollen[dol][1][1]) / 2
        lengte = 4.9 / 1.35 * h          # riem van 4,9 m naast een zittende man van 1,35 m
        ax, ay = dx - hx, dy - hy
        u = math.hypot(ax, ay) or 1
        ux, uy = ax / u, ay / u
        gx, gy = hx - ux * .10 * h, hy - uy * .10 * h     # greep iets voor de handen, zoals in de rijcyclus
        riemen.append(nieuw(f"riem-{id_}", f"Riem van {titel.replace('Roeier', 'roeier')}", "Riemen", "riem",
                            [[round(gx, 1), round(gy, 1)], [round(dx, 1), round(dy, 1)],
                             [round(gx + ux * lengte, 1), round(gy + uy * lengte, 1)]],
                            "Lengte berekend: 4,9 meter naast een zittende man van 1,35 meter.", beeld="riem",
                            bij="boot", man=id_, dol=f"dol-{dol}", breed=round(.13 * h, 1)))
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
