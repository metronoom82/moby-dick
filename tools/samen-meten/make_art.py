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


def gronden():
    """Beeld 2: dezelfde zee met de golf, maar zonder boot, en de oppervlakte uit de pixels meten.

    De golf is er in `heave` in geschoven, dus het verschil met de zee zonder golf is precies het water.
    """
    base = sb.tone(sb.background(), .84, .8, (.96, 1.02, 1.0), 1.08)
    raw = base.copy()
    im = sb.heave(base, golf, 1.1)
    Image.fromarray(np.clip(im, 0, 255).astype("uint8")).save(OUT + "zee-2.png", optimize=True)
    d = np.abs(im - raw).mean(-1) > 6
    lum = im.mean(-1)
    xs = list(range(0, 1366, 30))
    top, hol = [], []
    for x in xs:
        t = int(np.flatnonzero(d[:, x]).min())
        top.append(t)
        hol.append(t + 120 + int(np.argmin(lum[t + 120:min(t + 330, 768), x])))
    hor = int(250 + np.argmax(-np.diff(raw.mean(-1)[250:320].mean(1))) + 1)
    breed = [x for x, t in zip(xs, top) if t < hor]
    return {"x": xs, "top": top, "holte": hol, "horizon_2": hor,
            "muur": [min(breed), max(breed), min(top), int(golf(930))], "rand": [int(golf(60)), int(golf(1300))]}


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
    m.update(walvis=whale_box, bemanning=crew(), zee_2=gronden())
    with open(OUT + "maten.json", "w") as f:
        json.dump(m, f, indent=1)
    print(json.dumps(m))
