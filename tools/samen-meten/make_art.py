"""Maakt de losse lagen voor Samen Meten uit bestaande art in deze repo.

Bronbestanden worden alleen gelezen. Dit is meetmateriaal, geen productie-art.
Draaien vanaf de repo-root; pillow, numpy en scipy nodig.
"""
import json
import sys

import numpy as np
from PIL import Image
import math

from scipy import ndimage as ni

sys.dont_write_bytecode = True
sys.path.insert(0, "previews/whaleboat-redesign-v2")
import make_storyboard as sb  # noqa: E402

OUT = "tools/samen-meten/art/"
STORY = "previews/whaleboat-redesign-v2/"
STA = "previews/whaleboat-svga-states/"
CAND = "previews/whaleboat-svga-rebuild/candidates/"
WERP = "previews/whaleboat-werp-arm-v01/"   # door de speler gekozen kandidaat, geen productie-art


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


# volgorde: vangen (arms out) , trek (drive) , hoogte , einde (finish)
CREW = {
    "queequeg": ("queequeg-rowing-front-v01-alpha", "queequeg-cycle-drive-v02-alpha", 156, "queequeg-cycle-finish-v02-alpha"),
    "roeier-1": ("unnamed-rower-01-rowing-front-v01-alpha", "unnamed-rower-01-cycle-drive-v03-alpha", 226, "unnamed-rower-01-cycle-finish-v03-alpha"),
    "roeier-2": ("unnamed-rower-02-rowing-front-v02-alpha", "unnamed-rower-02-cycle-drive-v04-alpha", 322, "unnamed-rower-02-cycle-finish-v02-alpha"),
    "roeier-3": ("unnamed-rower-03-rowing-front-v01-alpha", "unnamed-rower-03-cycle-drive-v02-alpha", 470, "unnamed-rower-03-cycle-finish-v01-alpha"),
}
FASEN = {"vooruit": 0, "trek": 1, "einde": 3}   # 'herstel' is in het spel een alias van 'vooruit', geen eigen pose


def vuisten(im, zij=None, band=(.26, .52)):
    """Middelpunt van de vuisten, uit de pixels van de tekening zelf.

    Huid is het enige spoor. De armen hangen van de schouders naar de greep, dus liggen de
    vuisten aan het onderste eind van het huidvlak tussen schouder en heup: boven .26 valt het
    hoofd af, onder .52 vallen dijen en laarzen af. Kleding is donkerder dan huid van dezelfde
    man, dus de helft donkerste warmte-pixels valt af. Het laagste deel van de rest is de greep.
    Fracties van de doos, precies zoals `hand` in maten.json die gebruikt.
    """
    px = np.asarray(im).astype(float)
    r, g, b, a = (px[..., i] for i in range(4))
    h, w = a.shape
    warm = (a > 110) & (r > g + 12) & (g > b) & (r - b > 22)
    y, x = np.nonzero(warm)
    if len(x) < 20:
        return None
    d = r[y, x] > np.quantile(r[y, x], .55)
    x, y = x[d], y[d]
    r, g = band
    inband = (y / h >= r) & (y / h <= g)       # zittend hangt zijn hand op .26-.52, staand op .40-.66
    x, y = x[inband], y[inband]
    if len(x) < 12:
        return None
    greep = (y / h) >= np.quantile(y / h, .70)
    x, y = x[greep], y[greep]
    if zij:                                   # één hand: van een figuur van achteren is rechts zijn rechts
        v = x >= np.quantile(x, .66) if zij > 0 else x <= np.quantile(x, .34)
        x, y = x[v], y[v]
    return [round(float(x.mean()) / w, 3), round(float(y.mean()) / h, 3)]


def werp(hoog=177):
    """De werpende Queequeg, uit de gekozen kandidaat: ontdaan van magenta, op zijn maat, 2 px blokken.

    De maat is niet de doos maar het lichaam: kroon tot zool is dezelfde 177 px als `queequeg-staat.png`,
    want hij verandert van houding, niet van lengte. De opgeheven arm steekt daarboven uit, dus de doos
    wordt hoger dan die van de staande figuur. De broek van de kandidaat is witter dan die van de sheet
    (178,163,147 tegen 123,101,80), dus die ene kleur wordt overgezet; huid en haar blijven zoals ze zijn.
    """
    im = np.asarray(Image.open(WERP + "queequeg-werp-v01.png").convert("RGB")).astype(float)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    m = ~((r > 135) & (b > 105) & (g < r * .78))            # het keying-vlak
    m = ni.binary_fill_holes(ni.binary_opening(m, iterations=1))
    lab, n = ni.label(m)
    m = lab == (int(np.argmax(ni.sum(m, lab, range(1, n + 1)))) + 1)     # alleen de man, geen vlekken
    roos = m & (b > g + 12) & (r > g + 30)                  # roze frange van de overgang
    im[..., 2] = np.where(roos, np.minimum(b, g + 12), b)
    im[..., 0] = np.where(roos, np.minimum(r, g + 42), r)
    ys, xs = np.nonzero(m)
    im, m = im[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    donker = (im[..., 0] < 70) & (im[..., 1] < 62) & (im[..., 2] < 60) & m
    lh, nh = ni.label(donker)
    hy, _ = np.nonzero(lh == (int(np.argmax(ni.sum(donker, lh, range(1, nh + 1)))) + 1))
    kroon = int(hy.min())
    s = hoog / (im.shape[0] - kroon)                        # lichaam, niet doos
    HW, HH = int(round(im.shape[1] * s)), int(round(im.shape[0] * s))
    px = np.asarray(Image.fromarray(np.clip(im, 0, 255).astype("uint8"), "RGB").resize((HW, HH), Image.LANCZOS)).astype(float)
    al = np.asarray(Image.fromarray((m * 255).astype("uint8"), "L").resize((HW, HH), Image.LANCZOS)).astype(float) / 255.
    # De broek van de kandidaat is witter dan die van de sheet (178,163,147 tegen 128,89,60 gemeten over
    # dezelfde mask). Een verzonnen kleur is er geen: het doel is de broek van `queequeg-staat.png` zelf,
    # met dezelfde mask gemeten. Huid en haar blijven zoals ze zijn — die vallen binnen de set.
    broek = (al > .5) & (px[..., 0] > 110) & (px[..., 0] > px[..., 2] + 18) & ((px[..., 0] - px[..., 2]) < 95)
    staat = np.asarray(Image.open(OUT + "queequeg-staat.png").convert("RGBA")).astype(float)
    sa = staat[..., 3] > 110
    sbroek = (sa & (staat[..., 0] > 110) & (staat[..., 0] > staat[..., 2] + 18)
              & ((staat[..., 0] - staat[..., 2]) < 95))
    if broek.sum() > 200 and sbroek.sum() > 200:
        px[broek] = np.clip(px[broek] + (staat[..., :3][sbroek].mean(0) - px[broek].mean(0)), 0, 255)
    rgb = sb.tone(px, .92, .78, (.98, 1, 1.02), 1.05)
    out = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), al * 255]).astype("uint8"), "RGBA")
    hw = (out.width // 2, out.height // 2)
    out = out.resize(hw, Image.LANCZOS).resize((hw[0] * 2, hw[1] * 2), Image.NEAREST)
    out.save(OUT + "queequeg-werp.png", optimize=True)
    return ([out.width, out.height], werp_vuist(out), heup(out),
            round((kroon * s) / out.height, 3))       # zijn kroon in de doos: de arm steekt erboven uit


def werp_vuist(im):
    """De opgeheven rechtervuist: het hoogste deel van de huid aan zijn rechterkant, boven de schouder."""
    px = np.asarray(im).astype(float)
    r, g, b, a = (px[..., i] for i in range(4))
    h, w = a.shape
    haar = (a > 110) & (r < 70) & (g < 62) & (b < 60)
    huid = (a > 110) & (r > 95) & (r > g + 10) & (g >= b - 6) & (r - b > 18)
    ys, _ = np.nonzero(haar)
    schouder = ys.min() + .45 * (ys.max() - ys.min()) if len(ys) else .3 * h
    Y, X = np.meshgrid(np.arange(h), np.arange(w), indexing="ij")
    v = huid & (Y <= schouder + 6) & (X > .5 * w)
    yy, xx = np.nonzero(v)
    if len(yy) < 12:
        return None
    top = yy <= yy.min() + .12 * (yy.max() - yy.min())    # de vuist, niet de onderarm eronder
    return [round(float(xx[top].mean()) / w, 3), round(float(yy[top].mean()) / h, 3)]


def heup(im):
    """Waar zijn heup in de doos zit: het zwaartepunt van de romp, tussen schouder en broekspijpen."""
    px = np.asarray(im.convert("RGBA")).astype(float)
    a = px[..., 3]
    h, w = a.shape
    y0, y1 = int(.45 * h), int(.62 * h)
    band = a[y0:y1] > 110
    Y, X = np.meshgrid(np.arange(y0, y1), np.arange(w), indexing="ij")
    if not band.sum():
        return None
    return [round(float(X[band].mean()) / w, 3), round(float(Y[band].mean()) / h, 3)]


def kroonpunt(im):
    """De bovenste rij van het donkerste haar, als fractie van de doos: bij een figuur met hangende
    armen is de doos zelf al zijn kroon, bij de werparm niet. Bijna nul, en dat is de meet."""
    px = np.asarray(im.convert("RGBA")).astype(float)
    haar = (px[..., 3] > 110) & (px[..., 0] < 78) & (px[..., 1] < 70) & (px[..., 2] < 68)
    yy = np.nonzero(haar.any(1))[0]
    return round(float(yy.min()) / px.shape[0], 3) if len(yy) else 0.0


def crew():
    """De vier phases van de slag, per man, op zijn maat en in de blokken van de game.

    Geeft (maten, handpunt): de doos van elke tekening en waar zijn vuisten darin zitten.
    """
    sizes, handen = {}, {}
    for who, regel in CREW.items():
        for phase, i in sorted(FASEN.items(), key=lambda kv: kv[1]):
            if i >= len(regel):
                continue
            f, height = regel[i], regel[2]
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
            handen[f"{who}-{phase}"] = vuisten(im)
    return sizes, handen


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
    """De riem, 4,9 m lang, op echte verhoudingen getekend.

    De oude `riem.png` was een uitvergroot detail uit het storyboard: blade plus een stuk
    schacht. Die als hele riem over 4,9 m uitrekken maakt van elk blad een plat roeispaan
    van 300 px, en dat was het eerste wat in de ongeslagen boot knullig oogde.

    Maten van een walvisvaartriem: 4,9 m totaal, 1,35 m binnenboord, blad 0,85 m lang en
    0,20 m breed, schacht 0,05 m. De tekening is 1166 px hoog, dus 238 px op de meter.
    De as ligt precies in het midden, want `app.js` tekent de riem gecentreerd op de lijn
    van greep naar blad. De onderste helft van het blad zit in het water: daar loopt de
    alpha terug en staat schuim.
    """
    mpm, H, as_ = 238, 1166, 28
    W = round(.20 * mpm) + 12
    eik = np.asarray(Image.open("assets/whaleboat/textures/weathered-oak-albedo.png").convert("RGB")).astype(float)
    donker = np.median(eik[eik.mean(-1) < np.percentile(eik, 25)], 0)
    licht = np.median(eik[eik.mean(-1) > np.percentile(eik, 75)], 0)
    rgb = np.zeros((H, W, 3))
    a = np.zeros((H, W))
    yy = np.arange(H)

    def helft(y):
        """Halve breedte van de riem op hoogte y: greep, schacht, binding, blad."""
        if y < 40:
            return 9 - y / 40 * 1.5
        if y < 900:
            return 6 + 3 * np.exp(-(y - 40) / 260)
        if y < 940:
            return 8.5                                   # binding, waar het blad aanzet
        t = (y - 940) / (0.85 * mpm)
        if t >= 1:
            return 0.0
        return .5 * .20 * mpm * math.sqrt(max(0., 1 - (t - .45) ** 2 / .55 ** 2))

    breed = np.array([helft(float(y)) for y in yy])
    kor = sb.blocks((H, W), 17, 3, 5)
    for y in range(H):
        b = int(round(breed[y]))
        if b <= 0:
            continue
        x0, x1 = max(0, as_ - b), min(W, as_ + b + 1)
        r = (np.arange(x0, x1) - as_) / b                      # -1..1 over de breedte
        z = np.abs(r)[:, None]
        kn = kor[y, x0:x1][:, None]
        rgb[y, x0:x1] = (licht[None, :] * (1 - z * .20) * (1 + .28 * kn)
                         + np.where(z > .45, donker[None, :] * .40, 0.0))
        a[y, x0:x1] = 1
    omtrek = np.zeros((H, W))
    for y in range(H):
        b = int(round(breed[y]))
        if b <= 0:
            continue
        for x in (as_ - b, as_ + b):
            if 0 <= x < W:
                omtrek[y, x] = 1
    rgb = np.where(omtrek[..., None] > 0, rgb * .38, rgb)
    a = np.clip(a + omtrek, 0, 1)
    water = 1046                                             # waar het blad het water raakt
    z = np.clip((yy - water) / (H - water), 0, 1)
    a = np.where((yy > water)[:, None], a * (1 - .70 * z[:, None]), a)           # het onderste deel zit onder water
    n2 = sb.blocks((H, W), 23, 5, 4)
    schuim = (np.abs(yy[:, None] - water) <= 7) & (a > 0) & (n2 > .40)
    rgb = np.where(schuim[..., None], rgb * .3 + np.array((214, 228, 230)) * .7, rgb)
    ys, xs = np.nonzero(a > 0)
    save(rgb[ys.min():ys.max() + 1, xs.min():xs.max() + 1], a[ys.min():ys.max() + 1, xs.min():xs.max() + 1], "riem.png")
    return [int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)]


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


# Mannen in het water, figuur per figuur gemeten in hun eigen rijfiguur.
# knip = deel van de figuur dat boven het water uitkomt, vuist = hoe hoog zijn handen
# zitten, als deel van dat stuk. Zonder die cijfers is het een ratie uit het hoofd.
WATER = {
    "queequeg": {"knip": .62, "vuist": .74, "spiegel": True},
    "roeier-1": {"knip": .62, "vuist": .74, "spiegel": False},
    "roeier-2": {"knip": .60, "vuist": .70, "spiegel": True},
    "roeier-3": {"knip": .62, "vuist": .74, "spiegel": False},
}


def kwart(rgb, a):
    """Op de halvende maat zetten en weer terug: dat geeft dezelfde 2 px blokken als de
    bemanning van beeld 1, zodat een man in het water niet fijner is geschilderd dan een man in de boot."""
    im = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a * 255]).astype("uint8"), "RGBA")
    im = im.resize((max(1, im.width // 2), max(1, im.height // 2)), Image.LANCZOS)
    im = im.resize((im.width * 2, im.height * 2), Image.NEAREST)
    px = np.asarray(im).astype(float)
    return px[..., :3], px[..., 3] / 255


def water_man(drive, hoog, wie, zaad=7):
    """Nieuwe figuur voor in het water: zijn eigen romp, armen en vuisten, afgesneden waar
    het water hem te grazen neemt. Geen benen, geen laarzen: die zie je onder water niet.

    De oude laag was het bovenste deel van de rijfiguur, tot de dijen. Dat dreeft als een
    personage zonder armen. Hier blijft de knip lager, zodat de armen en de vuisten in het
    beeld blijven en hij iets vast kan houden.
    """
    e = WATER[wie]
    vol = np.asarray(Image.open(CAND + drive + ".png").convert("RGBA")).astype(float)
    laag_ = np.minimum(vol[..., 0], vol[..., 2])
    roze = (vol[..., 0] > 115) & (vol[..., 2] > 85) & (vol[..., 1] < laag_ * .78)
    m = (vol[..., 3] > 60) & ~roze        # de roze contourlijn uit de kandidaten is geen deel van de man
    ys, xs = np.nonzero(m)
    vol, m = vol[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    rgb, a = schaal_naar(vol[..., :3], m.astype(float), hoog)   # zijn hele figuur op de maat van deze boot
    cut = int(round(hoog * e["knip"]))                          # de rest komt onder water
    rgb, a = rgb[:cut], a[:cut]
    if e["spiegel"]:
        rgb, a = rgb[:, ::-1].copy(), a[:, ::-1].copy()
    n = sb.blocks(a.shape, zaad, 6, 5)
    kor = np.arange(a.shape[0])[:, None] > (cut - 1 - int(hoog * .06) * (1 - n) * 1.9)
    a = np.where(kor, 0.0, a)                                       # geen rechte kniplijn, het water vreet erin
    zakt = np.clip((cut - np.arange(a.shape[0])[:, None]) / max(1, hoog * .20), 0, 1) ** 1.5
    a = a * np.maximum(zakt, .12)                                   # zijn heupen verdwijnen in de golf
    last = int(np.flatnonzero(a.max(1) > 0)[-1])
    n2 = sb.blocks(a.shape, zaad + 4, 5, 4)
    yy = np.arange(a.shape[0])[:, None]
    sp = (yy > last - int(hoog * .04)) & (a > 0) & (n2 > .66)      # alleen hier schuimt het water op
    rgb[sp] = rgb[sp] * .25 + np.array((212, 226, 228)) * .75
    a = np.clip(a + ((yy > last - 2) & (n2 > .4) & (a.max(0)[None, :] > 0)) * .5, 0, 1)
    wh = int(hoog * .14)                                            # zijn lichaam zakt weg in het donkere water
    sub = np.zeros((wh, a.shape[1]))
    b = np.arange(a.shape[1])
    romp = np.flatnonzero((a > 0).sum(0) > .45 * (a > 0).sum(0).max())[[0, -1]]
    for r in range(wh):
        t = r / wh
        sub[r] = ((b > romp[0] + wh * t * .55) & (b < romp[1] - wh * t * .55)) * max(0., 1 - t * 1.25)
    canvas = np.zeros((a.shape[0] + wh, a.shape[1], 3))
    cav = np.zeros((a.shape[0] + wh, a.shape[1]))
    canvas[:a.shape[0]] = rgb
    canvas[a.shape[0]:] = (22, 42, 50)
    cav[:a.shape[0]] = a
    cav[a.shape[0]:] = sub * .32
    # kraag: het water rond hem schuimt, anders staat hij als een uitgeknipt personage op de zee
    n3 = sb.blocks(cav.shape, zaad + 9, 6, 4)
    yy2 = np.arange(cav.shape[0])[:, None]
    breed = cav.max(0) > 0
    kraag = (yy2 >= last - 3) & (yy2 <= last + int(hoog * .04)) & breed[None, :] & (n3 > .58)
    canvas[kraag] = canvas[kraag] * .45 + np.array((196, 214, 218)) * .55
    cav = np.clip(cav + kraag * .55, 0, 1)
    canvas, cav = kwart(canvas, cav)                                # 2 px blokken, als de rest van de bemanning
    # roze resten uit de kandidaten: door het halveren blijven ze staan als paarse vlekken op het water
    r2, g2, b2 = canvas[..., 0], canvas[..., 1], canvas[..., 2]
    roze2 = (cav > 0) & (r2 > 110) & (b2 > 85) & (g2 < np.minimum(r2, b2) * .85)
    canvas[roze2] = np.array((150, 172, 178))
    cav = np.clip(cav * ~roze2 + roze2 * .45, 0, 1)
    return sb.tone(canvas, .86, .72, (.94, 1.0, 1.09), 1.08), cav


def omslag():
    """De sloep, kielboven, getekend op de maten van beeld 1. Geen uitsnede uit oude art.

    De boot van beeld 1 is 1376 px, dat is 8,5 m: 162 px op de meter. Een sloep die om is
    geslaan steekt zo hoog boven het water als hij breed is, en die breedte is 1,63 m:
    264 px. De Curve is de bilgerand van een boomkomboot: vol in het midden, aan beide
    einden in het water. Houtkleur en spanten staan in de gemeten maten van `boot.png`.
    """
    L, D, wat = 1376, 264, 300
    x = np.arange(L)
    t = np.abs(x - L / 2) / (L / 2)
    hoog = D * (1 - t ** 1.8) ** .8
    top = (wat - hoog).astype(int)
    yy, xx = np.mgrid[:wat, :L]
    romp = np.clip((yy - top[None, :]) / np.maximum(hoog[None, :], 1), 0, 1)
    a = (yy >= top[None, :]) * 1.0
    eik = np.asarray(Image.open("assets/whaleboat/textures/weathered-oak-albedo.png").convert("RGB")).astype(float)
    donker, licht = np.median(eik[eik.mean(-1) < np.percentile(eik, 25)], 0), np.median(eik[eik.mean(-1) > np.percentile(eik, 75)], 0)
    rgb = donker[None, None, :] + (licht - donker)[None, None, :] * (1 - romp)[..., None] * .85
    kor = sb.blocks((wat, L), 21, 3, 3)
    rgb = rgb * (.88 + .24 * kor[..., None])
    for v in (.10, .26, .42, .58, .74, .88):                        # de gangen van de betimmering
        band = (np.abs(romp - v) * hoog[None, :] < 2.2) & (a > 0)
        rgb[band] = rgb[band] * .55
    kiel = (romp < .045) & (a > 0)                                   # de kiel, het hoogste punt
    rgb[kiel] = rgb[kiel] * 1.22 + 16
    naad = (np.abs(romp - .045) * hoog[None, :] < 1.6) & (a > 0)
    rgb[naad] = rgb[naad] * .45
    zee = np.asarray(Image.open(OUT + "zee-5.png").convert("RGB")).astype(float)
    groen = np.median(zee[520:640].reshape(-1, 3), 0)
    bilge = (romp > .90) & (a > 0)
    rgb[bilge] = rgb[bilge] * .55 + groen * .45
    rand = (np.abs(yy - top[None, :]) < 3) & (a > 0)
    rgb[rand] = rgb[rand] * .35
    schuim = sb.blocks((wat, L), 8, 4, 3)
    raak = (np.abs(yy - (wat - 1)) < 5) & (a > 0) & (schuim > .45)
    rgb[raak] = rgb[raak] * .3 + np.array((214, 228, 230)) * .7
    a = ni.binary_opening(a > 0, iterations=1).astype(float)
    ys, xs = np.nonzero(a > 0)
    s2, a2 = rgb[ys.min():ys.max() + 1, xs.min():xs.max() + 1], a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return sb.tone(s2, .92, .82, (.95, 1.0, 1.06), 1.06), a2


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
    # de tekenaar van een riem-achtig stuk schaaft de art in een doos van `breed x lengte` op de as van
    # de steel (app.js: drawImage(img, -br/2, 0, br, l) na een rotatie), precies zoals riem.png 49 x 1143
    # hoog staat. Een liggende 303 x 26 wordt dan een band van 25 px breed en 290 lang: het ijzer van
    # Queequeg was op het toneel een bruine lap. Dus: over de as draaien, kop naar +y.
    canvas, alphas = np.transpose(canvas, (1, 0, 2)), alphas.T
    save(canvas, alphas, "harpoen.png")
    out["harpoen"] = [dik, lang]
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
    for who, (catch, drive, hoog, *_s) in CREW.items():
        r, a = water_man(drive, hoog * km, who)
        save(r, a, f"{who}-water.png")
        out[f"{who}-water"] = [a.shape[1], a.shape[0]]
    out["water_bouw"] = WATER
    r, a = omslag()
    save(r, a, "omslag.png")
    out["omslag"] = [a.shape[1], a.shape[0]]
    return out


DOFT_X = [(540, 838), (460, 916), (360, 1016), (228, 1152)]      # ends of the thwarts, read off the drawing


if __name__ == "__main__":
    whale_box = scenery()
    rverh = oar()
    im, a = boat()
    save(im, a.astype(float), "boot.png")
    m = measure(im, a)
    m["riem"] = rverh
    m["rand_lijn"] = [[int(x), int(y)] for x, y in RIM]
    m["doften"] = [[x0, t, x1, b + 1] for (x0, x1), (t, b) in zip(DOFT_X, m["doften"])]
    for k, (x0, t, x1, b) in enumerate(m["doften"], 1):
        save(im[t:b, x0:x1], np.ones((b - t, x1 - x0)), f"doft-{k}.png")
    twee, rest = gronden()
    maten, handpunt = crew()
    staat = Image.open(OUT + "queequeg-staat.png").convert("RGBA")
    heuppunt = {"queequeg-staat": heup(staat)}
    kroon = {"queequeg-staat": kroonpunt(staat)}
    maat, handpunt["queequeg-werp"], heuppunt["queequeg-werp"], kroon["queequeg-werp"] = werp()
    maten["queequeg-werp"] = maat
    handpunt["queequeg-staat"] = vuisten(Image.open(OUT + "queequeg-staat.png").convert("RGBA"),
                                         zij=1, band=(.40, .66))
    m.update(walvis=whale_box, bemanning=maten, handpunt=handpunt, heuppunt=heuppunt, kroon=kroon, zee_2=twee, zee_rest=rest, benodigd=lagen())
    with open(OUT + "maten.json", "w") as f:
        json.dump(m, f, indent=1)
    print(json.dumps(m))
