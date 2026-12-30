#!/usr/bin/env python3
"""Samen Meten: twee mensen (hier: de agent en de speler) meten tegelijk in hetzelfde beeld.

Alleen standaard Python. Starten vanaf elke map:
    python3 tools/samen-meten/server.py --host 0.0.0.0 --port 8130
De metingen staan leesbaar in tools/samen-meten/werk/. De game wordt nergens aangeraakt.
"""
import argparse
import json
import math
import os
import re
import secrets
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

HIER = Path(__file__).resolve().parent
REPO = HIER.parent.parent
FRAMES = REPO / "previews" / "whaleboat-redesign-v2"
B, H = 1365, 768
SCENES = ["De achtervolging", "Golf boven je", "Stilte", "De walvis komt boven", "De klap", "Lantaarn", "De Pequod"]
LAGEN = ["Boot", "Bemanning", "Riemen", "Walvis", "Golven", "Harpoen", "Lijn", "Vragen"]
EXTRA = {"hand", "heup", "breed", "doft", "man", "dol", "bij", "leeg_boven"}
SOORTEN = {"beeld": (2, 2), "lijn": (2, 60), "vlak": (3, 60), "punt": (1, 1), "riem": (3, 3)}
ID = re.compile(r"[a-z0-9-]{1,40}")
TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8", ".png": "image/png"}


class Fout(Exception):
    pass


def punten_ok(soort, punten):
    lo, hi = SOORTEN[soort]
    if not isinstance(punten, list) or not lo <= len(punten) <= hi:
        raise Fout("Aantal punten klopt niet")
    uit = []
    for p in punten:
        if not (isinstance(p, list) and len(p) == 2 and all(type(v) in (int, float) and math.isfinite(v) and -4000 < v < 6000 for v in p)):
            raise Fout("Punt klopt niet")
        uit.append([round(p[0], 1), round(p[1], 1)])
    if soort == "beeld" and (uit[1][0] - uit[0][0] < 4 or uit[1][1] - uit[0][1] < 4):
        raise Fout("Te klein")
    return uit


def tekst(v, n=600):
    if not isinstance(v, str) or len(v) > n:
        raise Fout("Tekst klopt niet")
    return v.strip()


class Werk:
    """Eén JSON-bestand per beeld. Elk onderdeel heeft een eigen versie, zodat gelijktijdig werk samengaat."""

    def __init__(self, map_):
        self.map, self.slot = Path(map_), threading.RLock()
        self.map.mkdir(parents=True, exist_ok=True)
        self.docs = {}

    def doc(self, n):
        if not 1 <= n <= len(SCENES):
            raise Fout("Onbekend beeld")
        if n not in self.docs:
            pad = self.map / f"beeld-{n}.json"
            self.docs[n] = json.loads(pad.read_text("utf-8")) if pad.exists() else {
                "beeld": n, "naam": SCENES[n - 1], "maat": [B, H], "rev": 0, "items": [], "log": []}
        return self.docs[n]

    def bewaar(self, doc):
        pad = self.map / f"beeld-{doc['beeld']}.json"
        tijdelijk = pad.with_suffix(".tmp")
        tijdelijk.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n", "utf-8")
        os.replace(tijdelijk, pad)

    def doe(self, n, acties, wie):
        if not isinstance(acties, list) or not 1 <= len(acties) <= 100:
            raise Fout("Geen acties")
        with self.slot:
            oud = self.doc(n)
            doc = json.loads(json.dumps(oud))
            doc["rev"] += 1
            regels = [self._een(doc, a, wie) for a in acties]
            regels = [r for r in regels if r]
            tijd = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
            if len(regels) > 3:
                regels = [f"{regels[0]} (en {len(regels) - 1} onderdelen die erbij horen)"]
            doc["log"] = (doc["log"] + [{"wie": wie, "tijd": tijd, "tekst": r} for r in regels])[-200:]
            self.bewaar(doc)            # eerst bewaren: lukt dat niet, dan blijft het oude werk staan
            self.docs[n] = doc
            return doc

    def _een(self, doc, a, wie):
        if not isinstance(a, dict):
            raise Fout("Actie klopt niet")
        wat, id_ = a.get("wat"), a.get("id")
        if not isinstance(id_, str) or not ID.fullmatch(id_):
            raise Fout("Naam klopt niet")
        it = next((i for i in doc["items"] if i["id"] == id_), None)
        rev = doc["rev"]
        if wat == "nieuw":
            if it:
                raise Fout(f"{id_} bestaat al")
            if len(doc["items"]) >= 300:
                raise Fout("Te veel onderdelen")
            soort = a.get("soort")
            if soort not in SOORTEN or a.get("laag") not in LAGEN:
                raise Fout("Soort of laag klopt niet")
            it = {"id": id_, "naam": tekst(a.get("naam"), 80), "laag": a["laag"], "soort": soort,
                  "punten": punten_ok(soort, a.get("punten")), "reden": tekst(a.get("reden", "")),
                  "herkomst": ("gemeten" if a.get("herkomst") == "gemeten" else "voorstel") if wie == "agent" else "jij",
                  "status": "open", "status_door": None, "versies": {wie: rev}}
            if wie == "agent":
                if a.get("beeld"):
                    if not (HIER / "art" / f"{a['beeld']}.png").exists():
                        raise Fout("Tekening bestaat niet")
                    it["beeld"] = a["beeld"]
                if isinstance(a.get("extra"), dict):
                    it["extra"] = a["extra"]
            doc["items"].append(it)
            return f"{it['naam']}: neergezet" if it["laag"] != "Vragen" else f"Vraag: {it['reden']}"
        if not it:
            raise Fout(f"{id_} bestaat niet")
        ander = "jij" if wie == "agent" else "agent"

        if wat == "zet":
            nieuw = punten_ok(it["soort"], a.get("punten"))
            if nieuw == it["punten"]:
                return None
            basis = a.get("rev")
            if type(basis) is not int:
                raise Fout("Versie ontbreekt")
            # De agent schrijft nooit over iets heen wat de speler heeft neergezet. Andersom botst het alleen
            # als de speler een oudere versie zag.
            if (wie == "agent" and it["herkomst"] == "jij") or it["versies"].get(ander, 0) > basis:
                it["strijd"] = {"door": wie, "punten": nieuw, "reden": tekst(a.get("reden", ""))}
                return f"{it['naam']}: we zetten hem allebei ergens anders"
            vorig = it.get("vorig")
            nu = {k: it[k] for k in ("punten", "herkomst", "status", "status_door")}
            it["punten"] = nieuw
            if wie == "jij" and vorig and vorig["punten"] == nieuw:     # ongedaan gemaakt: alles weer zoals het was
                it.update(vorig)
            elif not a.get("mee"):          # schuift het alleen mee met de boot, dan blijft het oordeel staan
                it["herkomst"] = "jij" if wie == "jij" else ("gemeten" if a.get("herkomst") == "gemeten" else "voorstel")
                it.update(status="open", status_door=None)
            it["vorig"] = nu
            if a.get("reden"):
                it["reden"] = tekst(a["reden"])
            it["versies"][wie] = rev
            # Een sleep van de speler is een plek, geen vonnis. Het aanbod van de agent blijft daarom
            # staan — anders verdwijnt de keuze die hij net kreeg uit het beeld doordat de molen draaide,
            # en is er niets meer te klikken. Alleen `kies` beslist, en een aanbod van de speler zelf
            # vervalt uiteraard als hij hem elders zet.
            if wie == "jij" and (it.get("strijd") or {}).get("door") == "agent":
                tekst_ = f"{it['naam']}: verplaatst (aanbod van de agent staat nog)"
            else:
                it.pop("strijd", None)
                tekst_ = f"{it['naam']}: verplaatst"
            it.pop("opmerking", None)
            return tekst_

        if wat == "plaatje":
            if wie != "agent":
                raise Fout("Alleen de agent hangt een tekening aan")
            naam_ = a.get("beeld")
            if not isinstance(naam_, str) or not ID.fullmatch(naam_) or not (HIER / "art" / f"{naam_}.png").exists():
                raise Fout("Tekening bestaat niet")
            if it.get("beeld") == naam_:
                return None
            it["beeld"] = naam_
            if it["status"] != "later":
                it.update(status="open", status_door=None)
            it["versies"][wie] = rev
            if a.get("reden"):
                it["status_reden"] = tekst(a["reden"])
            return f"{it['naam']}: tekening erbij, opnieuw kijken"

        if wat == "extra":
            if wie != "agent":
                raise Fout("Alleen de agent zet maten")
            v = a.get("extra")
            if not isinstance(v, dict) or not set(v) <= EXTRA or not v:
                raise Fout("Maat klopt niet")
            for k, w in v.items():
                if k in ("hand",):
                    if not isinstance(w, list) or len(w) != 2 or not all(isinstance(q, (int, float)) for q in w):
                        raise Fout("Hand klopt niet")
                elif k in ("heup", "breed", "leeg_boven"):
                    if not isinstance(w, (int, float)):
                        raise Fout("Maat moet een getal zijn")
                elif k not in ("doft", "man", "dol", "bij"):
                    raise Fout("Maat klopt niet")
                elif w is None:
                    pass                                  # geen verwijzing: een riem in de dol hoort bij geen hand
                elif not isinstance(w, str) or not ID.fullmatch(w):
                    raise Fout("Verwijzing klopt niet")
            it["extra"] = {**it.get("extra", {}), **v}
            if not a.get("mee"):
                it.update(status="open", status_door=None)
            it["versies"][wie] = rev
            return f"{it['naam']}: maat aangepast"

        if wat == "status":
            st = a.get("status")
            if st not in ("open", "akkoord", "later"):
                raise Fout("Status klopt niet")
            if wie == "agent":
                if it.get("beslis") or it.get("strijd") or it.get("opmerking"):
                    raise Fout(f"{it['naam']} wacht op de speler")
                if it["status_door"] == "jij":
                    raise Fout("De speler heeft dit al bepaald")
            elif it.get("strijd") or it.get("beslis"):
                raise Fout("Kies eerst een van de antwoorden")
            it.update(status=st, status_door=None if st == "open" else wie)
            if wie == "jij":
                it.pop("opmerking", None)
            if a.get("reden"):
                it["status_reden"] = tekst(a["reden"])
            it["versies"][wie] = rev
            return f"{it['naam']}: " + {"open": "weer open", "akkoord": "goedgekeurd", "later": "vastleggen na het proefspelen"}[st]

        if wat == "opmerking":
            it["opmerking"] = tekst(a.get("tekst"))
            if wie != "jij" or not it["opmerking"]:
                raise Fout("Opmerking klopt niet")
            it.update(status="open", status_door=None)
            it["versies"][wie] = rev
            return f"{it['naam']}: {it['opmerking']}"

        if wat == "verwerkt":           # de agent heeft een opmerking of vraag van de speler behandeld
            if wie != "agent":
                raise Fout("Dit kan alleen de agent")
            it.pop("opmerking", None)
            it["antwoord_agent"] = tekst(a.get("tekst"))
            it["versies"][wie] = rev
            return f"{it['naam']}: {it['antwoord_agent']}"

        if wat == "beslis":
            if wie != "agent":
                raise Fout("Dit kan alleen de agent")
            opties = a.get("opties")
            if not isinstance(opties, list) or not 2 <= len(opties) <= 4:
                raise Fout("Geef twee tot vier antwoorden")
            it["beslis"] = {"vraag": tekst(a.get("tekst")), "opties": [tekst(o, 80) for o in opties]}
            it.update(status="open", status_door=None)
            it["versies"][wie] = rev
            return f"{it['naam']}: vraag voor jou"

        if wat == "antwoord":
            if wie != "jij" or not it.get("beslis"):
                raise Fout("Er staat geen vraag open")
            k = a.get("keuze")
            if type(k) is not int or not 0 <= k < len(it["beslis"]["opties"]):
                raise Fout("Keuze klopt niet")
            b = it.pop("beslis")
            it["besloten"] = {"vraag": b["vraag"], "antwoord": b["opties"][k]}
            it.update(status="akkoord", status_door="jij")
            it["versies"][wie] = rev
            return f"{it['naam']}: {b['opties'][k]}"

        if wat == "kies":
            if wie != "jij" or not it.get("strijd"):
                raise Fout("Er valt niets te kiezen")
            s = it.pop("strijd")
            if a.get("keuze") == "ander":
                it["punten"], it["herkomst"] = s["punten"], "jij" if s["door"] == "jij" else "voorstel"
            it.update(status="open" if it.get("beslis") else "akkoord", status_door=None if it.get("beslis") else "jij")
            it["versies"][wie] = rev
            return f"{it['naam']}: plek gekozen"

        if wat == "delegeer":
            # De speler mag in de chat zeggen "neem je aanbod over". Dan doet de agent precies wat
            # kies doet — maar het log onthoudt dat de opdracht uit de chat kwam, niet uit een klik.
            if wie != "agent":
                raise Fout("Alleen de agent kan een aanbod overnemen, op verzoek van de speler")
            s = it.get("strijd")
            if not s:
                raise Fout("Er staat geen aanbod")
            if s["door"] != "agent":
                raise Fout("Dat aanbod is van de speler; alleen hij wijst het aan")
            it.pop("strijd")
            it["punten"] = s["punten"]              # de plek is van de agent, ook in herkomst: zo mag
            it["herkomst"] = "voorstel"             # het gereedschap in één bouwronde verder
            it.update(status="akkoord", status_door="agent")
            it["versies"][wie] = rev
            return f"{it['naam']}: aanbod van de agent aanvaard, op verzoek van de speler in de chat"

        if wat == "weg":
            if wie == "jij" and it["laag"] != "Vragen":
                raise Fout("Alleen je eigen vragen kun je weghalen")
            if wie == "agent" and it["herkomst"] == "jij":
                raise Fout("Dit is van de speler")
            doc["items"].remove(it)
            return f"{it['naam']}: weggehaald"
        raise Fout("Onbekende actie")


_TEKEN = {"stamp": None, "maten": {}}


def tekeningen():
    """Wat de tekeningen zelf meten: [breed, hoog] per art, uit `art/maten.json`. Eén keer gelezen,
    en opnieuw als het bestand is herbouwd — `make_art.py` schrijft het elke keer weer anders."""
    pad = HIER / "art" / "maten.json"
    try:
        st = pad.stat().st_mtime
    except OSError:
        return {}
    if _TEKEN["stamp"] != st:
        try:
            m = json.loads(pad.read_text("utf-8"))
        except (OSError, ValueError):
            return _TEKEN["maten"]
        uit = {}
        for blok in ("bemanning", "benodigd"):
            for k, v in (m.get(blok) or {}).items():
                if isinstance(v, list) and len(v) >= 2 and v[0] and v[1]:
                    uit[k] = [v[0], v[1]]
        if isinstance(m.get("riem"), list) and len(m["riem"]) >= 2:
            uit["riem"] = m["riem"][:2]
        _TEKEN.update(stamp=st, maten=uit)
    return _TEKEN["maten"]


def controles(doc):
    """Meetkundige controles. Zeggen niets over smaak; dat blijft kijken."""
    uit, it = [], {i["id"]: i for i in doc["items"]}

    def meld(ok, id_, t):
        uit.append({"ok": bool(ok), "id": id_, "tekst": t})
    boot = it.get("boot")
    if boot:
        (x0, y0), (x1, y1) = boot["punten"]
        y0 += boot.get("extra", {}).get("leeg_boven", 0) * (y1 - y0)
        zicht = max(0, min(H, y1) - max(0, y0)) / H
        meld(x0 <= 0 and x1 >= B and y1 >= H, "boot", "De boot loopt door tot de randen van het beeld")
        meld(zicht <= .42, "boot", f"Van de punt tot onderaan is de boot {zicht * 100:.0f}% van de hoogte (grens 42%)")
    rand = it.get("golf-top")
    if boot and rand:                                   # in de storm moet een golf boven je uit torenten
        (bx0, by0), (bx1, by1) = boot["punten"]
        by0 += boot.get("extra", {}).get("leeg_boven", 0) * (by1 - by0)
        hoogte = by0 - min(p[1] for p in rand["punten"])
        meld(hoogte >= 300, "golf-top", f"De golf steekt {hoogte:.0f} px boven de rand van de boot uit (grens 300 px)")
    vorige = None
    for i in doc["items"]:
        e = i.get("extra", {})
        if e.get("doft") in it:
            (x0, y0), (x1, y1) = i["punten"]
            (dx0, dy0), (dx1, dy1) = it[e["doft"]]["punten"]
            hx, hy = (x0 + x1) / 2, y0 + e["heup"] * (y1 - y0)
            meld(dx0 <= hx <= dx1 and dy0 - 3 <= hy <= dy1 + 3, i["id"], f"{i['naam']} zit op zijn eigen bank")
            if vorige:
                meld(y1 - y0 > vorige[1], i["id"], f"{i['naam']} is groter dan {vorige[0]}, want hij zit dichterbij")
            vorige = (i["naam"], y1 - y0)
        if i["soort"] == "riem":
            (gx, gy), (px, py), (bx, by) = i["punten"]
            hoek = math.degrees(math.atan2(py - gy, px - gx) - math.atan2(by - py, bx - px))
            hoek = abs((hoek + 180) % 360 - 180)
            meld(hoek < 2, i["id"], f"{i['naam']} is recht")
            man, dol = it.get(e.get("man")), it.get(e.get("dol"))
            if man:
                (x0, y0), (x1, y1) = man["punten"]
                hx, hy = x0 + man["extra"]["hand"][0] * (x1 - x0), y0 + man["extra"]["hand"][1] * (y1 - y0)
                t = max(0, min(1, ((hx - gx) * (px - gx) + (hy - gy) * (py - gy)) / max(1, (px - gx) ** 2 + (py - gy) ** 2)))
                af = math.hypot(gx + t * (px - gx) - hx, gy + t * (py - gy) - hy)
                meld(af < .06 * (y1 - y0), i["id"], f"{man['naam']} heeft zijn riem in handen")
                if boot and i.get("beeld") == "riem":      # gilt voor riemen; een werpspieg hangt aan dezelfde man
                    m = (boot["punten"][0][0] + boot["punten"][1][0]) / 2
                    meld(abs(hx - m) < abs(px - m), i["id"], f"{man['naam']} zit binnenboord van zijn dol")
            if dol:
                p = dol["punten"]
                cx, cy = (p[0][0] + p[-1][0]) / 2, (p[0][1] + p[-1][1]) / 2
                meld(math.hypot(px - cx, py - cy) < 16, i["id"], f"{i['naam']} ligt in zijn dol")
    # Een tekening die in een andere verhouding staat dan hij zelf meet, is uitgerekte of ingeknepen
    # art — hetzelfde gebrek waaraan de roeiers knullig uitzien. De figuur tekent in een andere slag
    # dan zijn handen en zijn riem meten, en een ijzer halveert tot een dunne lijn.
    tek = tekeningen()
    for i in doc["items"]:
        b, laag = i.get("beeld"), i.get("laag")
        if not b or b not in tek or laag not in ("Bemanning", "Riemen", "Harpoen"):
            continue
        if i["soort"] == "riem":
            (gx, gy), _, (ex, ey) = i["punten"]
            h, w = math.hypot(ex - gx, ey - gy), (i.get("extra") or {}).get("breed") or 0
        else:
            xs = [q[0] for q in i["punten"]]
            ys = [q[1] for q in i["punten"]]
            w, h = max(xs) - min(xs), max(ys) - min(ys)
        if not w or not h:
            continue
        f = (w / h) / (tek[b][0] / tek[b][1])
        meld(abs(f - 1) < .03, i["id"],
             f"{i['naam']} staat in de verhouding van zijn tekening ({f:.2f} ×)")
    return uit


def roeicyclus(doc):
    """De slag in beweging, voor het proefspelen: drie houdingen op de maten van dit beeld.

    Zelfde regel als hierboven: de maten komen uit het werk, de geometrek uit `zet_riemen`. Deze route
    schrijft niets — wat er op het scherm staat, is wat de tool zou zetten als hij mocht, en de speler
    beslist nog steeds per stuk.
    """
    if str(HIER) not in sys.path:
        sys.path.insert(0, str(HIER))
    try:
        import zet_riemen
    except ImportError as f:                       # de tool is er, maar draait niet (onvolledige installatie)
        raise Fout(f"De bouwer ontbreekt: {f}") from f
    try:
        return zet_riemen.cyclus(doc)
    except KeyError as f:
        raise Fout(f.args[0] if f.args else str(f)) from f


class Balie(BaseHTTPRequestHandler):
    werk = None
    sleutel = ""
    protocol_version = "HTTP/1.1"

    def log_message(self, *a):
        pass

    def stuur(self, code, body, soort="application/json; charset=utf-8", cache="no-store"):
        if not isinstance(body, bytes):
            body = json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", soort)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", cache)
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        if self.command != "HEAD":                                  # mag vragen: kop alleen, geen lijf
            self.wfile.write(body)

    def do_HEAD(self):
        """De previewomgeving polt de haven vaak met een hoofd — zonder dit antwoord geeft ze 501 en
        staat het levende voorbeeld op dood. Zelfde weg als `do_GET`, zelfde koppen, lege body."""
        self.do_GET()

    def do_GET(self):
        u = urlparse(self.path)
        try:
            if u.path == "/api/beeld":
                q = parse_qs(u.query)
                with self.werk.slot:
                    doc = self.werk.doc(int(q.get("n", ["1"])[0]))
                    if q.get("rev", [""])[0] == str(doc["rev"]):
                        return self.stuur(200, {"rev": doc["rev"], "zelfde": True})
                    return self.stuur(200, dict(doc, controles=controles(doc), scenes=SCENES))
            if u.path == "/api/roeicyclus":
                q = parse_qs(u.query)
                with self.werk.slot:
                    return self.stuur(200, roeicyclus(self.werk.doc(int(q.get("n", ["1"])[0]))))
            naam = u.path.lstrip("/") or "index.html"
            m = re.fullmatch(r"frame/([1-7])\.png", naam)
            if m:
                schoon = HIER / "art" / f"zee-{m[1]}.png"       # lay-out zonder boot, als die er is
                pad = schoon if schoon.exists() else FRAMES / f"frame-{m[1]}.png"
            elif re.fullmatch(r"art/[a-z0-9-]+\.png", naam):
                pad = HIER / naam
            elif re.fullmatch(r"(index\.html|roeicyclus\.html|app\.js|roeicyclus\.js|stijl\.css)", naam):
                pad = HIER / "web" / naam
            else:
                return self.stuur(404, {"fout": "Niet gevonden"})
            if not pad.exists():
                return self.stuur(404, {"fout": "Niet gevonden"})
            self.stuur(200, pad.read_bytes(), TYPES[pad.suffix], "no-cache")
        except (Fout, ValueError) as f:
            self.stuur(400, {"fout": str(f)})

    def do_POST(self):
        try:
            n = int(self.headers.get("Content-Length", "0"))
            if not 0 < n < 400_000:
                self.close_connection = True
                return self.stuur(413, {"fout": "Te groot of leeg"})
            ruw = self.rfile.read(n)
            # JSON als verplicht type houdt formulieren van andere sites tegen
            if self.path != "/api/doe" or not self.headers.get("Content-Type", "").startswith("application/json"):
                return self.stuur(404, {"fout": "Niet gevonden"})
            s = self.headers.get("X-Agent-Sleutel")
            if s is not None and not secrets.compare_digest(s.encode(), self.sleutel.encode()):
                return self.stuur(403, {"fout": "Verkeerde sleutel"})
            v = json.loads(ruw)
            if not isinstance(v, dict) or type(v.get("n")) is not int:
                raise Fout("Vraag klopt niet")
            doc = self.werk.doe(v["n"], v.get("acties"), "agent" if s is not None else "jij")
            self.stuur(200, dict(doc, controles=controles(doc), scenes=SCENES))
        except (Fout, ValueError, TypeError, KeyError) as f:
            self.stuur(400, {"fout": str(f)})


def maak(host, poort, data, sleutelpad):
    sleutelpad = Path(sleutelpad)
    sleutelpad.parent.mkdir(parents=True, exist_ok=True)
    if not sleutelpad.exists():
        sleutelpad.touch(mode=0o600)
        sleutelpad.write_text(secrets.token_urlsafe(24))
    klas = type("Balie", (Balie,), {"werk": Werk(data), "sleutel": sleutelpad.read_text().strip()})
    return ThreadingHTTPServer((host, poort), klas)


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--host", default="127.0.0.1")
    p.add_argument("--port", type=int, default=8130)
    p.add_argument("--data", default=str(HIER / "werk"))
    p.add_argument("--sleutel", default=str(REPO / ".cache" / "samen-meten" / "sleutel"))
    a = p.parse_args()
    print(f"Samen Meten draait op {a.host}:{a.port}", flush=True)
    maak(a.host, a.port, a.data, a.sleutel).serve_forever()
