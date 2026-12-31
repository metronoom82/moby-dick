"""Stijlproef: past onze SVGA-stijl over de 3D-sloep uit de Drive-demo?

De demo levert de romp (gefreesde stations, `models.ts:275-470`). Wij leveren de stijlwetten die in
`WHALEBOAT_REDESIGN_V1.md` staan: blokken van ±3 schermpixels voor de achtergrond, personen fijner
getekend, donkere omlijning, schaduw in vlakke stappen, gedempt palet. Geen GPU nodig — de romp wordt
hier wiskundig geprojecteerd en gevuld met vlakke polygonen, en daarna door precies die wetten
gehaald. Het palet is niet verzonnen: het is afgelezen uit onze eigen `art/boot.png` en `art/zee-1.png`.

Draaien:  python3 tools/samen-meten/stijlproef_3d.py     →  .cache/s/stijlproef-*.png
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HIER = Path(__file__).resolve().parent
ART = HIER / "art"
OUT = HIER.parent.parent / ".cache" / "s"
B, H = 1365, 768                    # ons doek, idem het meetprogramma
BLOK = 3                            # achtergrondblok, gemeten ±2,9 px op het Pequod-dek
TRAPPEN = 4                         # schaduw in vlakke stappen
KLEUREN = 24                        # paletgrootte uit onze art

# ── de sloep, maten uit models.ts (meters, kiel op y=0, boeg naar -z) ──────────────────────
STATIONS = [(-5.5, .08, .98, -.14), (-4.2, .88, .94, -.56), (-2.2, 1.38, .86, -.78),
            (0.0, 1.54, .84, -.88), (2.2, 1.38, .86, -.78), (4.2, .88, .94, -.56), (5.5, .08, .98, -.14)]
BANKEN = [(-2.8, -1, 1.30), (-1.0, +1, 1.48), (0.9, -1, 1.48), (2.7, +1, 1.30)]  # z, zijde, halfboord
RIEM, SCHOOT, KRUIS, ZIT = 3.85, 0.84, 1.50, 0.48
SN = 14                             # punten langs een dwarsdoorsnede
LICHT = np.array([-0.35, 0.88, 0.32])
LICHT = LICHT / np.linalg.norm(LICHT)
HOUT, BINNEN, DONKER, ZEE, LUCHT = (143, 97, 61), (186, 148, 104), (38, 27, 22), (46, 62, 74), (58, 74, 84)


def doorsnede(w, h, d):
    """U-vorm: van bakboordboord (-w,h) via de kiel (0,d) naar stuurboordboord (+w,h)."""
    return [(-w + 2 * w * t, d + (h - d) * abs(2 * t - 1) ** 1.55) for t in (i / SN for i in range(SN + 1))]


class Lens:
    """Pinhole met verticale fov, als in de demo (helm: 6,4 m achter het midde, 3,2 m hoog, 63°)."""

    def __init__(self, pos, kijk, fov, breed, hoog):
        self.o = np.array(pos, float)
        v = np.array(kijk, float) - self.o
        self.v = v / np.linalg.norm(v)
        self.r = np.cross(self.v, [0, 1, 0])
        self.r /= np.linalg.norm(self.r)
        self.u = np.cross(self.r, self.v)
        self.t = np.tan(np.radians(fov) / 2)
        self.b, self.h = breed, hoog

    def __call__(self, punt):
        d = np.array(punt, float) - self.o
        c = float(np.dot(d, self.v))
        if c <= 1e-4:
            return None
        return (np.dot(d, self.r) / (c * self.t) * (self.b / 2) + self.b / 2,
                self.h / 2 - np.dot(d, self.u) / (c * self.t) * (self.h / 2), c)


def romp_vlakken():
    sn = [doorsnede(w, h, d) for _, w, h, d in STATIONS]
    vlakken = []
    for a in range(len(sn) - 1):
        z0, z1 = STATIONS[a][0], STATIONS[a + 1][0]
        for i in range(SN):
            hoek = [(sn[a][i][0], sn[a][i][1], z0), (sn[a][i + 1][0], sn[a][i + 1][1], z0),
                    (sn[a + 1][i + 1][0], sn[a + 1][i + 1][1], z1), (sn[a + 1][i][0], sn[a + 1][i][1], z1)]
            n = np.cross(np.subtract(hoek[1], hoek[0]), np.subtract(hoek[2], hoek[0]))
            if np.linalg.norm(n) < 1e-9:
                continue
            vlakken.append((hoek, n / np.linalg.norm(n)))
    for a in range(len(sn) - 1):              # het verschot: stroken langs de boorden
        for i in (0, SN):
            hoek = [(sn[a][i][0], sn[a][i][1], STATIONS[a][0]), (sn[a][i][0], sn[a][i][1], STATIONS[a + 1][0]),
                    (sn[a + 1][i][0], sn[a + 1][i][1], STATIONS[a + 1][0]),
                    (sn[a + 1][i][0], sn[a + 1][i][1], STATIONS[a][0])]
            vlakken.append((hoek, np.array([0.0, 1.0, 0.0])))
    return vlakken


def bouw(breed, hoog):
    """Romp + water op een raster van `breed × hoog`, plus de silhouet-lijnen."""
    cam = Lens((3.9, 3.1, 6.6), (-0.2, 0.55, -0.6), 63.0, breed, hoog)
    doek = Image.new("RGB", (breed, hoog), LUCHT)
    d = ImageDraw.Draw(doek)
    d.rectangle([0, hoog * 0.30, breed, hoog], fill=ZEE)            # horizon op 30 %
    for r in (0.42, 0.56, 0.72, 0.88):                             # zeeslagen, ver → dichtbij
        d.line([(0, hoog * r), (breed, hoog * r)], fill=(38, 52, 63))
    rand, tekenen = {}, []
    for hoek, n in romp_vlakken():
        p = [cam(q) for q in hoek]
        if any(x is None for x in p):
            continue
        c = [q[:2] for q in p]
        diep = sum(q[2] for q in p) / len(p)
        stap = round(max(0.12, float(np.dot(n, LICHT))) * (TRAPPEN - 1)) / (TRAPPEN - 1)
        basis = BINNEN if n[1] > 0.6 else HOUT
        kleur = tuple(int(min(255, v * (0.34 + 0.86 * stap))) for v in basis)
        tekenen.append((diep, c, kleur))
        for i in range(len(c)):
            sleutel = frozenset((tuple(np.round(c[i], 2)), tuple(np.round(c[(i + 1) % len(c)], 2))))
            rand[sleutel] = rand.get(sleutel, 0) + 1
    for _, c, kleur in sorted(tekenen, key=lambda x: -x[0]):
        d.polygon([tuple(q) for q in c], fill=kleur)
    for e, n in rand.items():                                       # randen van één vlak = silhouet
        if n == 1:
            d.line(list(e), fill=DONKER)
    return doek, cam


def fijn_laag(cam_meters):
    """Bemanning en riemen op native pixelmaat — onze regel: personen fijner dan de achtergrond."""
    laag = Image.new("RGBA", (B, H), (0, 0, 0, 0))
    f = ImageDraw.Draw(laag)
    cam = Lens((3.9, 3.1, 6.6), (-0.2, 0.55, -0.6), 63.0, B, H)
    for z, s, hb in BANKEN:
        romp = cam((s * hb * 0.5, ZIT, z))
        kruin = cam((s * hb * 0.5, KRUIS, z))
        boegh = cam((0.0, ZIT, z))
        boegk = cam((0.0, KRUIS, z))
        greep = cam((s * (hb + 0.55), SCHOOT + 0.10, z - 0.35))
        blad = cam((s * (hb + RIEM * 0.78), SCHOOT - RIEM * 0.30, z - RIEM * 0.22))
        if None in (romp, kruin, boegh, boegk, greep, blad):
            continue
        f.polygon([boegk[:2], kruin[:2], romp[:2], boegh[:2]], fill=(74, 68, 78, 255), outline=DONKER)
        f.ellipse([kruin[0] - 7, kruin[1] - 9, kruin[0] + 7, kruin[1] + 9], fill=(126, 96, 74, 255),
                  outline=DONKER)
        f.line([greep[:2], blad[:2]], fill=(120, 84, 54, 255), width=5)
        f.ellipse([blad[0] - 7, blad[1] - 16, blad[0] + 7, blad[1] + 16], fill=(96, 68, 46, 255),
                  outline=DONKER)
    return laag


def palet():
    meng = Image.new("RGB", (512, 256), ZEE)
    boot = Image.open(ART / "boot.png").convert("RGB").resize((256, 256), Image.LANCZOS)
    zee = Image.open(ART / "zee-1.png").convert("RGB").resize((256, 256), Image.LANCZOS)
    meng.paste(boot, (0, 0))
    meng.paste(zee, (256, 0))
    return meng.quantize(colors=KLEUREN, method=Image.MEDIANCUT, dither=Image.Dither.NONE)


def blokmaat(pad):
    """Hoe breed is een blok in onze art gemiddeld? Langste reeks gelijke pixels, horizontaal."""
    a = np.asarray(Image.open(pad).convert("RGB").resize((910, 512), Image.LANCZOS), int)
    verschil = np.abs(a[:, 1:] - a[:, :-1]).sum(2) > 14
    reeksen = []
    for rij in verschil[::6]:
        start = 0
        for i, v in enumerate(np.append(rij, True)):
            if v:
                reeksen.append(i - start + 1)
                start = i + 1
    return round(float(np.median(reeksen)), 2)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    grof, _ = bouw(B // BLOK, H // BLOK)
    stijf = grof.resize((B, H), Image.NEAREST)                      # 3-px blokken, geen yumps
    pal = palet()
    gestileerd = stijf.quantize(palette=pal, dither=Image.Dither.NONE).convert("RGB")
    laag = fijn_laag(None)
    alles = Image.new("RGB", (B, H), LUCHT)
    alles.paste(gestileerd, (0, 0))
    alles.paste(laag.convert("RGB"), (0, 0), laag)
    onzes = Image.open(ART / "boot.png").convert("RGB").resize((B, H), Image.LANCZOS)
    verschil = Image.new("RGB", (B, H * 2 + 12), (11, 26, 38))
    verschil.paste(alles, (0, 0))
    verschil.paste(onzes, (0, H + 12))
    alles.save(OUT / "stijlproef-3d-in-svga.png")
    verschil.save(OUT / "stijlproef-vergelijk.png")
    kb = len(set(map(tuple, np.asarray(alles).reshape(-1, 3)[::97])))
    print(f"geschreven: .cache/s/stijlproef-3d-in-svga.png en -vergelijk.png  ({B}×{H})")
    print(f"blok {BLOK} px · {TRAPPEN} schaduwtrappen · palet {KLEUREN} kleuren uit onzes art")
    print(f"gemeten blokmaat in onze art: boot {blokmaat(ART / 'boot.png')} px, "
          f"zee {blokmaat(ART / 'zee-1.png')} px (op een 910×512-herrekening, dus ×1,5)")
    print(f"kleuren in de proef: {kb} (monster every 97e pixel)")


if __name__ == "__main__":
    main()
