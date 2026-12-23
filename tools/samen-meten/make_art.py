"""Maakt de losse lagen voor Samen Meten uit bestaande art in deze repo.

Bronbestanden worden alleen gelezen. Dit is meetmateriaal, geen productie-art.
Draaien vanaf de repo-root; pillow, numpy en scipy nodig.
"""
import json
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ni

sys.dont_write_bytecode = True
sys.path.insert(0, "previews/whaleboat-redesign-v2")
import make_storyboard as sb  # noqa: E402

OUT = "tools/samen-meten/art/"
STORY = "previews/whaleboat-redesign-v2/"
STA = "previews/whaleboat-svga-states/"
CAND = "previews/whaleboat-svga-rebuild/candidates/"


def save(rgb, alpha, name):
    im = np.dstack([np.clip(rgb, 0, 255), alpha * 255]).astype("uint8")
    Image.fromarray(im, "RGBA").save(OUT + name, optimize=True)


RIM = [(0, 583), (258, 378), (340, 315), (540, 193), (662, 121), (712, 121), (840, 193), (1036, 318), (1118, 380), (1376, 583)]
STICKS_OUT = [(676, 86, 700, 125), (336, 276, 374, 322), (256, 330, 298, 384), (1004, 276, 1042, 322), (1078, 330, 1120, 384)]


def boat():
    im = np.asarray(Image.open("previews/whaleboat-staging-redesign/v01-empty-boat.png").convert("RGB")).astype(float)
    h, w = im.shape[:2]
    xs, ys = np.meshgrid(np.arange(w), np.arange(h))
    # The rim is pale on pale sea, so colour alone fails. Everything below the traced rim line belongs to the
    # boat; only stem and oarlocks, which stick out above it, are found by colour.
    inside = ys > np.interp(xs, *zip(*RIM))
    warm = ni.uniform_filter(im[..., 0] - im[..., 2], 3) > 3
    lab, _ = ni.label(ni.binary_closing(warm | inside, iterations=1))
    near = np.zeros((h, w), bool)
    for x0, y0, x1, y1 in STICKS_OUT:
        near[y0:y1, x0:x1] = True
    a = inside | (warm & near & (lab == lab[h - 9, w // 2]))
    a = ni.binary_opening(a, iterations=1)
    return im, a


CREW = {
    "queequeg": ("queequeg-rowing-front-v01-alpha", "queequeg-cycle-drive-v02-alpha", 156),
    "roeier-1": ("unnamed-rower-01-rowing-front-v01-alpha", "unnamed-rower-01-cycle-drive-v03-alpha", 226),
    "roeier-2": ("unnamed-rower-02-rowing-front-v02-alpha", "unnamed-rower-02-cycle-drive-v04-alpha", 322),
    "roeier-3": ("unnamed-rower-03-rowing-front-v01-alpha", "unnamed-rower-03-cycle-drive-v02-alpha", 470),
}


def crew():
    sizes = {}
    for who, (catch, drive, height) in CREW.items():
        for phase, f in (("vooruit", catch), ("trek", drive)):
            im = Image.open(CAND + f + ".png").convert("RGBA")
            im = im.crop(im.getchannel("A").point(lambda v: 255 * (v > 40)).getbbox())
            # 2 px blocks: figures are finer than the 3 px scenery everywhere in the game
            hw = (round(im.width * height / im.height / 2), height // 2)
            im = im.resize(hw, Image.LANCZOS)
            px = np.asarray(im).astype(float)
            alpha = (px[..., 3] > 110).astype(float)
            rgb = sb.tone(px[..., :3], .92, .78, (.98, 1, 1.02), 1.05)
            out = np.dstack([rgb, alpha * 255]).astype("uint8")
            im = Image.fromarray(out, "RGBA").resize((hw[0] * 2, hw[1] * 2), Image.NEAREST)
            im.save(f"{OUT}{who}-{phase}.png", optimize=True)
            sizes[f"{who}-{phase}"] = im.size
    return sizes


def scenery():
    """Sea and sky of frame 1 without boat, whale or text, plus the whale on its own."""
    bg = sb.heave(sb.background(), lambda x: 285 + 5 * np.sin(x / 90) + 4 * np.sin(x / 37), .25)
    Image.fromarray(bg.astype("uint8")).save(OUT + "zee-1.png", optimize=True)
    w, a, _ = sb.whale(.34)
    a = a * (np.arange(a.shape[0])[:, None] < 84 + 2 * np.sin(np.arange(a.shape[1]) / 9))
    can = np.zeros(bg.shape)
    al = np.zeros(bg.shape[:2])
    for src, m, x, y in [(sb.tone(w, 1.15), a, 850, 224)]:
        sb.paste(can, src, a, x, y)
        al[y:y + m.shape[0], x:x + m.shape[1]] = m
    s, m = sb.whale(.36)[2]
    s = np.clip(s.mean(-1, keepdims=True) * 1.05 + (8, 16, 20), 0, 255)
    x, y = int(946 - 280 * .36), 274 - int(150 * .36)
    sb.paste(can, s, m, x, y)
    al[y:y + m.shape[0], x:x + m.shape[1]] = np.maximum(al[y:y + m.shape[0], x:x + m.shape[1]], m)
    ys, xs = np.nonzero(al)
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    save(can[box[1]:box[3], box[0]:box[2]], al[box[1]:box[3], box[0]:box[2]], "walvis.png")
    return [int(v) for v in box]


def oar():
    im = Image.open("previews/whaleboat-svga-rebuild/review-batch-v02/oar/wooden-oar-v01.png").convert("RGBA")
    px = np.asarray(im).astype(float)
    pink = (px[..., 0] > px[..., 1] + 45) & (px[..., 2] > px[..., 1] + 25)
    a = ((px[..., 3] > 128) & ~pink).astype(float)
    save(sb.tone(px[..., :3], .8, .75, (1, 1, 1), 1), a, "riem.png")


def measure(im, a):
    """Values read from the pixels of the boat drawing: thwart edges and the oarlocks that stick out."""
    lum = im.mean(-1)
    out = {"doften": [], "dollen": []}
    for lo, hi in ((200, 262), (262, 330), (335, 420), (450, 555)):
        d = np.diff(lum[lo:hi, 560:640].mean(1))
        top = lo + 1 + int(np.argmax(d))
        low = max(range(top + 8, hi - 1), key=lambda y: lum[y - 5:y - 1, 560:640].mean() - lum[y:y + 3, 560:640].mean())
        out["doften"].append([top, low])
    rim = np.interp(np.arange(im.shape[1]), *zip(*RIM))
    for x0, y0, x1, y1 in STICKS_OUT:
        ys, xs = np.nonzero(a[y0:y1, x0:x1] & (np.arange(y0, y1)[:, None] < rim[x0:x1] - 1))
        out["dollen"].append([int(x0 + xs.min()), int(y0 + ys.min()), int(x0 + xs.max()), int(y0 + ys.max())])
    sea = np.asarray(Image.open(OUT + "zee-1.png").convert("RGB")).astype(float).mean(-1)
    out["horizon"] = int(250 + np.argmax(-np.diff(sea[250:320].mean(1))) + 1)
    return out


def golf(x):
    """De zee-oppervlakte van beeld 2, zoals die in het storyboard is opgebouwd."""
    return 300 - 238 * np.exp(-((x - 930) / 400) ** 2) + 7 * np.sin(x / 47) + 4 * np.sin(x / 21)


BODEN = {                       # zee van elk beeld, zonder boot, man, dier, licht en tekst
    2: (lambda: sb.tone(sb.background(), .84, .8, (.96, 1.02, 1.0), 1.08), golf, 1.1),
    3: (lambda: sb.tone(sb.background(), .80, .45, (.93, 1.04, .98), .62), None, 0),
    4: (lambda: sb.tone(sb.background(), .37, .55, (.93, 1.02, 1.03), 1.2),
        lambda x: 288 + 18 * np.sin(x / 170 + 1) + 9 * np.sin(x / 41), 1.3),
    5: (lambda: sb.tone(sb.background(), .52, .65, (.93, 1.02, 1.02), 1.25),
        lambda x: 300 - 210 * np.exp(-((x - 720) / 430) ** 2) + 8 * np.sin(x / 40), 1.2),
    6: (lambda: sb.tone(sb.background(), .20, .55, (.85, 1.0, 1.25), 1.0),
        lambda x: 284 + 8 * np.sin(x / 120) + 4 * np.sin(x / 37), 0),
    7: (lambda: sb.tone(sb.background(), .92, .35, (.99, 1.0, 1.0), .45), None, 0),
}


def schip():
    """De Pequod uit de haven, als losse laag, plus de plek die hij in beeld 7 inneemt."""
    har = sb.load("assets/nantucket-harbor.png")
    c = har[0:446, 905:1365]
    solid = c.mean(-1) < 78
    lab, k = ni.label(ni.binary_closing(solid, iterations=1))
    sz = ni.sum(solid, lab, range(1, k + 1))
    a = np.isin(lab, 1 + np.flatnonzero(sz > 400)).astype(float)
    c, a = sb.crop_resize(sb.tone(c, .95, .5, (1, 1, 1.02), 1.0), a, 1.7)
    n = sb.blocks(a.shape, 14, 18, 3)
    row = np.arange(a.shape[0])[:, None] - 318
    a = a * (row < 392 + 9 * n)
    ys, xs = np.nonzero(a > 0)
    return c, a, [int(xs.min()) - 4, int(ys.min()) - 318, int(xs.max()) - 3, int(ys.max()) - 317]


def vakken(basis_im, n, min_opp=400):
    """De stukken die in het storyboardbeeld anders zijn dan de kale zee: dier, boot, licht, man."""
    f = sb.load(STORY + f"frame-{n}.png")
    d = np.abs(f - basis_im).mean(-1) > 14
    d = ni.binary_closing(d, iterations=2)
    lab, k = ni.label(d)
    uit = []
    for j in range(1, k + 1):
        ys, xs = np.nonzero(lab == j)
        if len(ys) >= min_opp:
            uit.append([int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1, int(len(ys))])
    return sorted(uit, key=lambda v: -v[4])


def gronden():
    """Beeld 2 tot en met 7: dezelfde zee zonder boot, man, dier en licht, plus maten uit de pixels.

    De golf is er in `heave` in geschoven, dus het verschil met de zee zonder golf is precies het water.
    Geeft per beeld: de rand van het water, de donkere band, de horizon en de losse stukken.
    """
    uit = {}
    voor = None
    for n in (2, 3, 4, 5, 6, 7):
        makelijf, curve, schuim = BODEN[n]
        base = makelijf()
        im = sb.heave(base, curve, schuim) if curve else base.copy()
        if n == 6:
            im, _ = sb.glow(im, 684, 465, 520, (1.75, 1.05, .35), 2.0)
        if n == 7:
            c, a, box = schip()
            fog = np.array((150, 160, 162))
            c = c * .8 + fog * .2
            sb.paste(im, c, a, -4, -318)
            im[396:405, :462] = im[396:405, :462] * .4 + 104
            yy = np.arange(sb.H)[:, None, None]
            im = im * .88 + fog * .12
        else:
            box = None
        Image.fromarray(np.clip(im, 0, 255).astype("uint8")).save(OUT + f"zee-{n}.png", optimize=True)
        kaal = sb.heave(base, curve, 0) if curve else base
        hor = int(250 + np.argmax(-np.diff(kaal.mean(-1)[250:320].mean(1))) + 1)
        xs = list(range(0, 1366, 30))
        top, hol = [], []
        if curve:
            d = np.abs(im - kaal).mean(-1) > 6
            for x in xs:
                r = np.flatnonzero(d[:, x])
                t = int(r.min()) if r.size else hor
                top.append(t)
                hol.append(t + 120 + int(np.argmin(im.mean(-1)[t + 120:min(t + 330, 768), x])))
        breed = [x for x, t in zip(xs, top) if t < hor]
        g = {"x": xs, "top": top, "holte": hol, "horizon": hor, "vakken": vakken(im, n)}
        if n == 2:
            g.update(rand=[int(golf(60)), int(golf(1300))],
                     muur=[min(breed), max(breed), min(top), int(golf(930))] if breed else None)
        if box:
            g["pequod"] = box
        if n == 2:
            voor = g
        else:
            uit[n] = g
    return voor, uit


def cel(sheet, j, i, rijen=3, kolommen=10):
    """Een cel uit een spritesheet, bijgesneden op de alpha."""
    im = np.asarray(Image.open(sheet).convert("RGBA")).astype(float)
    h, w = im.shape[:2]
    c = im[int(j * h / rijen):int((j + 1) * h / rijen), int(i * w / kolommen):int((i + 1) * w / kolommen)]
    lab, k = ni.label(c[..., 3] > 60)
    if k:
        omvang = np.bincount(lab.ravel())[1:]
        top = omvang.max()
        houd = np.isin(lab, 1 + np.flatnonzero(omvang >= .10 * top))      # man aan elkaar, geen losse vlekken
        c = np.where(houd[..., None], c, 0)
    return c


def schaal_naar(rgb, a, hoog):
    """Laag op de maat zetten die in de tool gemeten is. NEAREST houdt de pixelblokken heel."""
    k = hoog / a.shape[0]
    b, aa = sb.crop_resize(rgb, a, k)
    x0, x1 = np.flatnonzero(aa.max(0) > 0)[[0, -1]] + 1
    y0, y1 = np.flatnonzero(aa.max(1) > 0)[[0, -1]] + 1
    return b[y0 - 1:y1, x0 - 1:x1], aa[y0 - 1:y1, x0 - 1:x1]


def lagen():
    """De art die nog niet bestond, gemaakt uit wat er wel is. Elk getal staat hieronder.

    Staand: 244 px lopend tegen 156 px zittend, gemeten in dezelfden art van Queequeg.
    Mannen in het water: 58% van de zittende hoogte, met het oog bepaald.
    """
    out = {}
    staand = 244 / 156
    km = .86
    cel_ = cel("assets/queequeg-sprite-sheet.png", 1, 0, rijen=4)
    rgb, a = schaal_naar(cel_[..., :3], cel_[..., 3] / 255, round(156 * km * staand))
    save(sb.tone(rgb, .96, .9, (1, 1, 1), 1.05), a, "queequeg-staat.png")
    out["queequeg-staat"] = [a.shape[1], a.shape[0]]
    steel = np.asarray(Image.open(OUT + "riem.png").convert("RGBA")).astype(float)
    hout = np.median(steel[steel[..., 3] > 200][..., :3], 0)
    ir = np.asarray(Image.open("assets/whaleboat/textures/harpoon-iron-albedo.png").convert("RGB"))
    donker = ir.reshape(-1, 3)[ir.reshape(-1, 3).mean(1) < 90].mean(0)
    lang, dik = 303, 26
    canvas = np.zeros((dik, lang, 3))
    alphas = np.zeros((dik, lang))
    mid = 9
    canvas[mid:mid + 7, :] = hout
    alphas[mid:mid + 7, :] = 1
    canvas[mid:mid + 7, lang - 78:lang - 70] = hout * .8            # binding bij het ijzer
    rr, cc = np.mgrid[:dik, :lang]
    kop = (cc >= lang - 44) & (np.abs(rr - mid - 3) <= (cc - (lang - 44)) / 44 * 5.5)
    canvas[kop] = donker + 30
    alphas[kop] = 1
    haak = (cc >= lang - 60) & (cc <= lang - 40) & (rr >= mid + 3) & (rr <= mid + 3 + (cc - (lang - 60)))
    canvas[haak] = donker + 14
    alphas[haak] = 1
    save(canvas, alphas, "harpoen.png")
    out["harpoen"] = [lang, dik]
    w_, a_, _ = sb.whale(1.6)
    hh, ww = a_.shape
    yy, xx = np.mgrid[:hh, :ww]
    lijn = 506 + 10 * np.sin(xx / 33) + 6 * np.sin(xx / 14)
    a2 = a_ * (yy < lijn)
    n = sb.blocks((hh, ww), 12, 9, 3)
    near = ni.binary_dilation(a2 > 0, iterations=9)
    fo = near & (yy > lijn - 46) & (yy < lijn + 24) & (n > np.abs(yy - lijn) / 40)
    img = w_ * (1 - fo)[..., None] + np.array((196, 212, 212)) * fo[..., None]
    a2 = np.clip(a2 + fo * .92, 0, 1)
    r0 = int(np.flatnonzero(a2.max(1) > 0)[0])
    x0, x1 = np.flatnonzero(a2[r0:507].max(0) > 0)[[0, -1]]
    img, a2 = img[r0:507, x0:x1 + 1], a2[r0:507, x0:x1 + 1]
    save(img, a2, "walvis-dicht.png")
    out["walvis-dicht"] = [a2.shape[1], a2.shape[0]]
    sprgb, spα = sb.whale(1.0)[2]
    rgb2 = np.clip(sprgb.mean(-1, keepdims=True) * 1.05 + np.array((8, 16, 20)), 0, 255)
    rgb2, spα = schaal_naar(rgb2, spα, spα.shape[0])
    save(rgb2, spα, "spuit.png")
    out["spuit"] = [spα.shape[1], spα.shape[0]]
    inn = sb.load("assets/spouter-inn-common-room.png")
    L = inn[466:556, 376:432]
    la = ((L.mean(-1) > 95) | (L[..., 0] > 150)).astype(float)
    la = ni.binary_fill_holes(ni.binary_closing(la, iterations=3)).astype(float)
    save(np.clip(L * 1.1, 0, 255), la, "lantaarn.png")
    out["lantaarn"] = [la.shape[1], la.shape[0]]
    g = sb.load(STORY + "frame-3.png")
    b0 = sb.tone(sb.background(), .80, .45, (.93, 1.04, .98), .62)
    d = (np.abs(g - b0).mean(-1) > 12) & (g[..., 1] - g[..., 0] > 20) & (g[..., 1] - g[..., 2] > 10)
    d = ni.binary_opening(d, iterations=1)
    ys, xs = np.nonzero(d)
    k = (int(ys.min()), int(ys.max()) + 1, int(xs.min()), int(xs.max()) + 1)
    save(g[k[0]:k[1], k[2]:k[3]], d[k[0]:k[1], k[2]:k[3]].astype(float), "groen-water.png")
    out["groen-water"] = [k[3] - k[2], k[1] - k[0], k[2], k[0]]
    z = np.asarray(Image.open(OUT + "zee-2.png").convert("RGB")).astype(float)
    basis = sb.tone(sb.background(), .84, .8, (.96, 1.02, 1.0), 1.08)
    d = np.abs(z - basis).mean(-1) > 6
    top_ = np.array([int(np.flatnonzero(d[:, x]).min()) for x in range(z.shape[1])])[None, :]
    yy = np.arange(z.shape[0])[:, None]
    rand = 496
    r = sb.blocks(z.shape, 7, 9, 3) * 14
    for naam_, m in (("golf-achter", (yy >= top_) & (yy < rand + r)), ("golf-voor", (yy >= rand - 30 + r) & (yy < z.shape[0]))):
        mm = ni.binary_opening(m, iterations=1)
        ys, xs = np.nonzero(mm)
        k = (int(ys.min()), int(ys.max()) + 1, int(xs.min()), int(xs.max()) + 1)
        save(z[k[0]:k[1], k[2]:k[3]], mm[k[0]:k[1], k[2]:k[3]].astype(float), naam_ + ".png")
        out[naam_] = [k[3] - k[2], k[1] - k[0], k[2], k[0]]
    base4 = sb.heave(sb.tone(sb.background(), .37, .55, (.93, 1.02, 1.03), 1.2),
                     lambda x: 288 + 18 * np.sin(x / 170 + 1) + 9 * np.sin(x / 41), 1.3)
    regen = sb.rain(base4, 420)
    d = np.abs(regen - base4).mean(-1) > 8
    save(regen, d.astype(float), "regen.png")
    out["regen"] = [d.shape[1], d.shape[0]]
    for who, (catch, drive, hoog) in CREW.items():
        full = np.asarray(Image.open(CAND + drive + ".png").convert("RGBA")).astype(float)
        m = full[..., 3] > 60
        ys, xs = np.nonzero(m)
        full, m = full[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        stuk, a = schaal_naar(full[..., :3], m.astype(float), hoog * km * .58)
        H = int(a.shape[0])
        save(sb.tone(stuk, .9, .8, (.97, 1, 1.05), 1.05), a, f"{who}-water.png")
        out[f"{who}-water"] = [a.shape[1], a.shape[0]]
    im, a = sb.cut_boat(STA + "capsized.png")
    ys, xs = np.nonzero(a > 0)
    k = (int(ys.min()), int(ys.max()) + 1, int(xs.min()), int(xs.max()) + 1)
    save(im[k[0]:k[1], k[2]:k[3]], a[k[0]:k[1], k[2]:k[3]], "boot-om.png")
    out["boot-om"] = [k[3] - k[2], k[1] - k[0]]
    return out


DOFT_X = [(540, 838), (460, 916), (360, 1016), (228, 1152)]      # ends of the thwarts, read off the drawing


if __name__ == "__main__":
    whale_box = scenery()
    oar()
    im, a = boat()
    save(im, a.astype(float), "boot.png")
    m = measure(im, a)
    m["doften"] = [[x0, t, x1, b + 1] for (x0, x1), (t, b) in zip(DOFT_X, m["doften"])]
    for k, (x0, t, x1, b) in enumerate(m["doften"], 1):
        save(im[t:b, x0:x1], np.ones((b - t, x1 - x0)), f"doft-{k}.png")
    twee, rest = gronden()
    m.update(walvis=whale_box, bemanning=crew(), zee_2=twee, zee_rest=rest, benodigd=lagen())
    with open(OUT + "maten.json", "w") as f:
        json.dump(m, f, indent=1)
    print(json.dumps(m))
