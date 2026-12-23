"""Whaleboat storyboard v2: composed only from art that already exists in this repo.

Composition review only. Source files are read, never changed. No image generation.
Run from the repo root with pillow, numpy and scipy installed.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ni

W, H = 1365, 768
OUT = "previews/whaleboat-redesign-v2/"
CYC = "previews/whaleboat-svga-boat-cycle/"
STA = "previews/whaleboat-svga-states/"


def load(p, mode="RGB"):
    return np.asarray(Image.open(p).convert(mode)).astype(float)


def paste(dst, src, a, x, y):
    """Paste src with alpha a (0-1) at x, y, clipped."""
    h, w = src.shape[:2]
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, dst.shape[1]), min(y + h, dst.shape[0])
    s, m = src[y0 - y:y1 - y, x0 - x:x1 - x], a[y0 - y:y1 - y, x0 - x:x1 - x, None]
    dst[y0:y1, x0:x1] = dst[y0:y1, x0:x1] * (1 - m) + s * m


def patch(img, box, sx, sy, soft=9):
    """Cover box with sea from (sx, sy) in the same picture, ragged pixel-block edges."""
    x0, y0, x1, y1 = box
    h, w = y1 - y0, x1 - x0
    d = np.minimum(np.minimum(np.arange(w), np.arange(w)[::-1])[None] / 60, np.minimum(np.arange(h), np.arange(h)[::-1])[:, None] / soft)
    n = np.kron(np.random.default_rng(3).random((h // 3 + 1, w // 24 + 1)), np.ones((3, 24)))[:h, :w]
    paste(img, img[sy:sy + h, sx:sx + w].copy(), (d > n).astype(float), x0, y0)


def cut_boat(path):
    im = load(path)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    lum = im.mean(2)
    water = ((b - r > 5) & (lum > 34)) | (lum > 150)
    lab, _ = ni.label(water)
    ids = np.unique(np.r_[lab[0], lab[:, 0], lab[:, -1]])
    out = np.isin(lab, ids[ids > 0])
    fg = ni.binary_opening(~out, iterations=1)
    lab, n = ni.label(fg)
    size = ni.sum(fg, lab, range(1, n + 1))
    fg = lab == 1 + int(np.argmax(size))
    return im, fg.astype(float)


def background():
    """Concept-wide sea without boat, whale and ship; clean sky of the rowing cycle. Horizon at y=279."""
    im = load("previews/whaleboat-concept-wide.png")
    patch(im, (240, 440, 660, 660), 800, 440)
    patch(im, (0, 560, 330, 660), 900, 545)
    patch(im, (310, 352, 830, 440), 850, 372)
    im[293:378, 780:1290] = im[293:378, 40:550].copy()   # hull; hard edges fall inside the painted streaks
    im[293:372, 560:720] = im[293:372, 380:540].copy()
    sky = load(CYC + "01-catch-reach.png")
    patch(sky, (470, 196, 960, 330), 880, 196)               # bow and caps above the horizon
    out = np.zeros((H + 60, W, 3))
    out[:279] = sky[:279, :W]
    out[279:279 + H - 295] = im[295:H, :W]
    k = out.shape[0] - (279 + H - 295)
    out[279 + H - 295:] = im[H - k:H, :W][::-1]
    return out[:H].copy()


def boat(n="01-catch-reach", dy=215, ang=0.0, grade=None, dx=-6):
    im, a = cut_boat(CYC + n + ".png")
    im, a = np.pad(im, ((0, 0), (60, 60), (0, 0)), mode="edge"), np.pad(a, ((0, 0), (60, 60)), mode="edge")
    if ang:
        c = (im.shape[1] // 2, 520)
        im = np.asarray(Image.fromarray(im.astype("uint8")).rotate(ang, Image.NEAREST, center=c)).astype(float)
        a = np.asarray(Image.fromarray((a * 255).astype("uint8")).rotate(ang, Image.NEAREST, center=c)) / 255.0
    if grade:
        im = tone(im, *grade)
    return im, a, dx - 60, dy


def tone(im, mul, sat=1.0, tint=(1, 1, 1), con=1.0):
    g = im.mean(-1, keepdims=True)
    im = (g + (im - g) * sat) * np.array(tint)
    return np.clip(((im - 90) * con + 90) * mul, 0, 255)


def blocks(shape, seed, bw=3, bh=3):
    r = np.random.default_rng(seed).random((shape[0] // bh + 1, shape[1] // bw + 1))
    return np.kron(r, np.ones((bh, bw)))[:shape[0], :shape[1]]


def heave(bg, crest, foam=1.0, seed=5):
    """Raise the painted sea into a wave: every column of sea is stretched up to crest(x)."""
    out, sea = bg.copy(), bg[300:].copy()
    xs = np.arange(W)
    c = np.round(crest(xs) / 3) * 3
    yy = np.arange(H)[:, None]
    t = (yy - c) / (H - c)
    # tilt the painted streaks along the slope of the wave
    src = np.clip((np.clip(t, 0, 1) ** 1.15) * (len(sea) - 1), 0, len(sea) - 1).astype(int)
    tex = sea[src, np.broadcast_to(xs, src.shape)]
    d = yy - c
    lift = 1 + .22 * np.exp(-np.clip(d, 0, None) / 60)          # light through the top of the wave
    shade = 1 - .30 * np.exp(-((d - 210) / 130) ** 2)            # dark hollow
    tex = np.clip(tex * (lift * shade)[..., None], 0, 255)
    m = d >= 0
    out[m] = tex[m]
    if not foam:
        return out
    n, streak = blocks((H, W), seed, 12, 3), blocks((H, W), seed + 1, 30, 3)
    f = m & ((d < 6) | ((d < 60) & (n * .5 + streak * .5 > 1 - .55 * foam * np.exp(-d / 26))))
    out[f] = np.array((205, 219, 217)) * (0.82 + .18 * n[f][:, None])
    return out


def rain(im, n, seed=2):
    p = Image.fromarray(im.astype("uint8")).convert("RGBA")
    o = Image.new("RGBA", p.size)
    d, r = ImageDraw.Draw(o), np.random.default_rng(seed)
    for _ in range(n):
        x, y, l = r.integers(0, W), r.integers(-20, H), r.integers(4, 13)
        for i in range(l):
            d.rectangle([x - i, y + i * 3, x - i + 1, y + i * 3 + 2], fill=(170, 190, 200, 70))
    return np.asarray(Image.alpha_composite(p, o).convert("RGB")).astype(float)


def crop_resize(im, a, k):
    sz = (int(im.shape[1] * k), int(im.shape[0] * k))
    return (np.asarray(Image.fromarray(im.astype("uint8")).resize(sz, Image.NEAREST)).astype(float),
            np.asarray(Image.fromarray((a * 255).astype("uint8")).resize(sz, Image.NEAREST)) / 255.0)


def whale(k=1.0, body_only=True):
    im = load("assets/whaleboat/whale-sperm-side-alpha-candidate.png", "RGBA")
    a = im[..., 3] > 128
    a &= ~((im[..., 0] > im[..., 1] + 45) & (im[..., 2] > im[..., 1] + 45))
    spout = a.copy(); spout[150:] = False; spout[:, :225] = False; spout[:, 335:] = False
    if body_only:
        a[:136] = False
    a = ni.binary_erosion(a, iterations=2)
    return crop_resize(tone(im[..., :3], .62, .35, (.98, 1, 1.03), 1.15), a.astype(float), k) + (crop_resize(im[..., :3], spout.astype(float), k),)


def text(im, s):
    from PIL import ImageFont
    p = Image.fromarray(im.astype("uint8"))
    f = ImageFont.load_default(17)
    b = f.getbbox(s, stroke_width=1)
    t = Image.new("RGBA", (b[2] + 4, b[3] + 4))
    ImageDraw.Draw(t).text((2, 1), s, font=f, fill=(238, 226, 190), stroke_width=1, stroke_fill=(14, 16, 20))
    t = t.resize((t.width * 3, t.height * 3), Image.NEAREST)
    p.paste(t, (W // 2 - t.width // 2, 34), t)
    return np.asarray(p).astype(float)


def spout_at(im, x, y, k, op=.9):
    s, a = whale(k)[2]
    g = s.mean(-1, keepdims=True)
    s = np.clip(g * 1.05 + (8, 16, 20), 0, 255)
    ys = int(150 * k)
    paste(im, s, a * op, int(x - 280 * k), int(y - ys))


def f1():
    bg = background()
    im = heave(bg, lambda x: 285 + 5 * np.sin(x / 90) + 4 * np.sin(x / 37), .25)
    w, a, _ = whale(.34)
    a = a * (np.arange(a.shape[0])[:, None] < 84 + 2 * np.sin(np.arange(a.shape[1]) / 9))
    paste(im, tone(w, 1.15), a, 850, 224)
    spout_at(im, 946, 274, .36)
    im[306:309, 846:1130] = im[306:309, 846:1130] * .5 + 100
    b = boat("03-power-drive")
    paste(im, *b)
    return text(im, "Pull!")


def f2():
    bg = tone(background(), .84, .8, (.96, 1.02, 1.0), 1.08)
    im = heave(bg, lambda x: 300 - 238 * np.exp(-((x - 930) / 400) ** 2) + 7 * np.sin(x / 47) + 4 * np.sin(x / 21), 1.1)
    paste(im, *boat("02-blades-enter", 222, -5, (.82, .85, (.97, 1.01, 1.02), 1.05)))
    return im


def f3():
    im = background()
    im = tone(im, .80, .45, (.93, 1.04, .98), .62)
    yy, xx = np.mgrid[:H, :W]
    e = ((xx - 300) / 190.0) ** 2 + ((yy - 352) / 26.0) ** 2
    g = np.clip(1.25 - e, 0, 1) > blocks((H, W), 4, 18, 3) * .9
    im[g] = im[g] * .45 + np.array((150, 196, 168)) * .55
    for x, k in ((235, .30), (300, .38), (362, .27)):
        spout_at(im, x, 350, k, .8)
    paste(im, *boat("01-catch-reach", 215, 0, (.84, .75, (.95, 1.02, .98), .95)))
    return im


def f4():
    bg = tone(background(), .37, .55, (.93, 1.02, 1.03), 1.2)
    im = heave(bg, lambda x: 288 + 18 * np.sin(x / 170 + 1) + 9 * np.sin(x / 41), 1.3)
    w, a, _ = whale(1.6)
    w = tone(w, .72, .6, (1, 1, 1), 1.1)
    X, Y = 760, -32
    hh, ww = a.shape
    yy, xx = np.mgrid[:hh, :ww]
    line = 474 - Y + 10 * np.sin(xx / 33) + 6 * np.sin(xx / 14)
    a = a * (yy < line)
    paste(im, w, a, X, Y)
    n = blocks((hh, ww), 12, 9, 3)
    near = ni.binary_dilation(a > 0, iterations=9)
    fo = near & (yy > line - 46) & (yy < line + 24) & (n > np.abs(yy - line) / 40)
    paste(im, np.zeros((hh, ww, 3)) + (196, 212, 212), fo.astype(float) * .92, X, Y)
    spout_at(im, 1208, 196, 1.15, .85)
    paste(im, *boat("01-catch-reach", 218, 4, (.58, .75, (.95, 1.02, 1.03), 1.15)))
    return text(rain(im, 420), "Stand up!")


def f5():
    im = tone(load(STA + "capsized.png")[:, :W], .52, .65, (.93, 1.02, 1.02), 1.25)
    sp = load("previews/whaleboat-svga-states/capsized.png")[355:470, 960:1130]
    mask = (sp.mean(-1) > 150).astype(float)
    r = np.random.default_rng(6)
    for i in range(24):
        k = r.uniform(.8, 2.2)
        s, a = crop_resize(np.clip(sp * .95, 0, 255), mask, k)
        if r.random() < .5:
            s, a = s[:, ::-1], a[:, ::-1]
        x = int(W * (1 - r.random() ** 2)) - 60
        y = 735 - r.integers(0, 400) * (max(x, 0) / W) ** 1.2
        paste(im, s, a * .95, int(x), int(y) - s.shape[0] // 2)
    return rain(im, 500, 9)


def glow(im, x, y, rad, col, amt):
    yy, xx = np.mgrid[:H, :W]
    d = np.sqrt((xx - x) ** 2 + ((yy - y) * 1.15) ** 2) / rad
    q = np.clip(1 - d, 0, 1) ** 1.6
    q = np.floor(q * 9 + blocks((H, W), 21) * .9) / 9          # stepped light, like the inn
    return np.clip(im * (1 + q[..., None] * np.array(col) * amt), 0, 255), q


def f6():
    day = background()
    im = tone(day, .20, .55, (.85, 1.0, 1.25), 1.0)
    im = heave(im, lambda x: 284 + 8 * np.sin(x / 120) + 4 * np.sin(x / 37), .0)
    b, a, x, y = boat("01-catch-reach", 235, -2)
    lx, ly = 684, 505
    # water inside the boat: the painted sea shows through below the benches
    lit = im.copy()
    paste(lit, tone(b, .34, .7, (.92, 1.0, 1.18)), a, x, y)
    yy, xx = np.mgrid[:H, :W]
    A = np.zeros((H, W, 3)); paste(A, np.ones(b.shape), a, x, y)
    lvl = 668 + 5 * np.sin(xx / 60)
    wat = (A[..., 0] > .5) & (yy > lvl) & (xx > 235) & (xx < 1130)
    sea = tone(day, .26, .6, (.85, 1, 1.25))
    lit[wat] = lit[wat] * .25 + sea[wat] * .75
    lit[wat & (yy < lvl + 4)] = (52, 66, 76)
    out, q = glow(lit, lx, ly - 40, 520, (1.75, 1.05, .35), 2.0)
    inn = load("assets/spouter-inn-common-room.png")
    L = inn[466:556, 376:432]
    la = ((L.mean(-1) > 95) | (L[..., 0] > 150)).astype(bool)
    la = ni.binary_fill_holes(ni.binary_closing(la, iterations=3)).astype(float)
    paste(out, np.clip(L * 1.1, 0, 255), la, lx - 28, ly - 82)
    return out


def f7():
    im = tone(background(), .92, .35, (.99, 1.0, 1.0), .45)
    har = load("assets/nantucket-harbor.png")
    c = har[0:446, 905:1365]
    lum = c.mean(-1)
    solid = lum < 78
    lab, n = ni.label(ni.binary_closing(solid, iterations=1))
    sz = ni.sum(solid, lab, range(1, n + 1))
    a = np.isin(lab, 1 + np.flatnonzero(sz > 400)).astype(float)
    c, a = crop_resize(tone(c, .95, .5, (1, 1, 1.02), 1.0), a, 1.7)
    fog = np.array((150, 160, 162))
    c = c * .8 + fog * .2
    n = blocks(a.shape, 14, 18, 3)
    row = np.arange(a.shape[0])[:, None] - 318
    a = a * (row < 392 + 9 * n)
    paste(im, c, a, -4, -318)
    im[396:405, :462] = im[396:405, :462] * .4 + 104          # pale line where the hull meets the sea
    yy = np.arange(H)[:, None, None]
    im = im * .88 + fog * .12
    paste(im, *boat("01-catch-reach", 235, -2, (.82, .5, (.98, 1, 1.02), .85)))
    return im


FR = [(f1, "1  Achtervolging"), (f2, "2  De golf boven je"), (f3, "3  Stilte: het lichtgroene water"),
      (f4, "4  De walvis komt naast de boeg boven"), (f5, "5  De klap: je slaat om"), (f6, "6  De lantaarn in de nacht"),
      (f7, "7  Ochtend: de Pequod komt uit de mist")]

if __name__ == "__main__":
    import sys
    from PIL import ImageFont
    pick = [int(v) for v in sys.argv[1:]] or range(1, len(FR) + 1)
    for i in pick:
        Image.fromarray(FR[i - 1][0]().clip(0, 255).astype("uint8")).save(f"{OUT}frame-{i}.png")
    w, h, t = 900, 506, 40
    S = Image.new("RGB", (2 * w + 30, 4 * (h + t) + 50), (16, 18, 24))
    d = ImageDraw.Draw(S)
    d.text((12, 10), "Storyboard v2 - samengesteld uit bestaande art van de game, om de beelden te kiezen", font=ImageFont.load_default(24), fill=(230, 210, 150))
    for i, (_, name) in enumerate(FR):
        x, y = 10 + i % 2 * (w + 10), 50 + i // 2 * (h + t)
        d.text((x + 2, y + 6), name, font=ImageFont.load_default(24), fill=(225, 230, 235))
        S.paste(Image.open(f"{OUT}frame-{i + 1}.png").resize((w, h), Image.LANCZOS), (x, y + t - 4))
    S.save(OUT + "storyboard-v2.png")
