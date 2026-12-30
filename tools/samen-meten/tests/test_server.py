import json
import sys
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import server  # noqa: E402


class Test(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory()
        self.addCleanup(self.t.cleanup)
        self.w = server.Werk(self.t.name)
        for i in ("a", "b"):
            self.w.doe(1, [{"wat": "nieuw", "id": i, "naam": i, "laag": "Boot", "soort": "punt", "punten": [[1, 1]]}], "agent")

    def it(self, i):
        return next(x for x in self.w.doc(1)["items"] if x["id"] == i)

    def zet(self, wie, i, p, rev):
        return self.w.doe(1, [{"wat": "zet", "id": i, "punten": [[p, p]], "rev": rev}], wie)

    def test_verschillende_onderdelen_gaan_samen(self):
        rev = self.w.doc(1)["rev"]
        self.zet("agent", "a", 5, rev)
        self.zet("jij", "b", 6, rev)
        self.assertEqual((self.it("a")["punten"], self.it("b")["punten"]), ([[5, 5]], [[6, 6]]))
        self.assertNotIn("strijd", self.it("b"))
        self.assertEqual(self.it("b")["herkomst"], "jij")

    def test_zelfde_onderdeel_kiest_de_speler(self):
        rev = self.w.doc(1)["rev"]
        self.zet("agent", "a", 5, rev)
        self.zet("jij", "a", 6, rev)
        self.assertEqual(self.it("a")["punten"], [[5, 5]])
        self.assertEqual(self.it("a")["strijd"]["punten"], [[6, 6]])
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "status", "id": "a", "status": "akkoord"}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "kies", "id": "a", "keuze": "ander"}], "agent")
        self.w.doe(1, [{"wat": "kies", "id": "a", "keuze": "ander"}], "jij")
        self.assertEqual((self.it("a")["punten"], self.it("a")["status_door"]), ([[6, 6]], "jij"))

    def test_agent_schrijft_nooit_over_de_speler(self):
        self.zet("jij", "a", 6, self.w.doc(1)["rev"])
        self.zet("agent", "a", 9, self.w.doc(1)["rev"])
        self.assertEqual(self.it("a")["punten"], [[6, 6]])
        self.assertEqual(self.it("a")["strijd"]["door"], "agent")

    def test_meeschuiven_en_ongedaan_maken_houden_het_oordeel(self):
        self.w.doe(1, [{"wat": "status", "id": i, "status": "akkoord"} for i in "ab"], "agent")
        rev = self.w.doc(1)["rev"]
        self.w.doe(1, [{"wat": "zet", "id": "a", "punten": [[4, 4]], "rev": rev},
                       {"wat": "zet", "id": "b", "punten": [[4, 4]], "rev": rev, "mee": True}], "jij")
        self.assertEqual((self.it("a")["herkomst"], self.it("a")["status"]), ("jij", "open"))
        self.assertEqual((self.it("b")["herkomst"], self.it("b")["status"]), ("voorstel", "akkoord"))
        self.zet("jij", "a", 1, self.w.doc(1)["rev"])
        self.assertEqual((self.it("a")["herkomst"], self.it("a")["status_door"]), ("voorstel", "agent"))

    def test_akkoord_van_de_agent(self):
        self.w.doe(1, [{"wat": "status", "id": "a", "status": "akkoord"}], "agent")
        self.assertEqual(self.it("a")["status_door"], "agent")
        self.zet("agent", "a", 3, self.w.doc(1)["rev"])
        self.assertEqual(self.it("a")["status"], "open")
        self.w.doe(1, [{"wat": "beslis", "id": "a", "tekst": "?", "opties": ["ja", "nee"]}], "agent")
        for wat in ({"wat": "status", "id": "a", "status": "akkoord"}, {"wat": "antwoord", "id": "a", "keuze": 0}):
            with self.assertRaises(server.Fout):
                self.w.doe(1, [wat], "agent")
        self.w.doe(1, [{"wat": "antwoord", "id": "a", "keuze": 1}], "jij")
        self.assertEqual(self.it("a")["besloten"]["antwoord"], "nee")

    def test_foute_actie_verandert_niets_en_werk_blijft_bewaard(self):
        voor = json.dumps(self.w.doc(1))
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "zet", "id": "a", "punten": [[7, 7]], "rev": 99}, {"wat": "zet", "id": "weg", "punten": [[1, 1]], "rev": 9}], "jij")
        self.assertEqual(json.dumps(self.w.doc(1)), voor)
        self.assertEqual(server.Werk(self.t.name).doc(1), self.w.doc(1))

    def test_werk_getekend_van_ver_naar_dichtbij(self):
        """Het programma tekent op de volgorde van de stukken. Een verre roeispaan moet dus vóór de
        nadere roeier in de lijst staan — anders ligt hij over zijn schouder, zoals de speler zag."""
        staties = ["queequeg", "roeier-1", "roeier-2", "roeier-3"]
        for n in range(1, 8):
            pad = server.HIER / "werk" / f"beeld-{n}.json"
            if not pad.exists():
                continue
            ids = [i["id"] for i in json.loads(pad.read_text("utf-8"))["items"]]
            if "boot" not in ids or staties[0] not in ids:
                continue
            self.assertLess(ids.index("boot"), min(ids.index(s) for s in staties if s in ids),
                            f"beeld {n}: de boot moet onder de bemanning liggen")
            for k, man in enumerate(staties):
                if man not in ids:
                    continue
                for nadere in staties[k + 1:]:
                    if nadere not in ids:
                        continue
                    for stuk in (man, f"riem-{man}"):
                        if stuk in ids:
                            self.assertLess(ids.index(stuk), ids.index(nadere),
                                            f"beeld {n}: {stuk} wordt over {nadere} heen getekend")

    def test_cyclus_volgt_dezelfde_diepte(self):
        """De proefspeelpagina tekent op de volgorde van `cyclus`: ver naar dichtbij, man per man."""
        doc = {"beeld": 1, "items": [{"id": "boot", "soort": "beeld", "laag": "Boot", "beeld": "boot",
                                      "punten": [[-5, 452], [1371, 928]], "status": "akkoord", "extra": {}}]}
        import zet_riemen as z
        ids = list(z.cyclus(doc)["fasen"][0]["stukken"])
        for k, man in enumerate(["queequeg", "roeier-1", "roeier-2", "roeier-3"]):
            self.assertLess(ids.index(man), ids.index(f"riem-{man}"), f"{man}: zijn riem hoort ná zijn lijf")
            for nadere in ["queequeg", "roeier-1", "roeier-2", "roeier-3"][k + 1:]:
                self.assertLess(ids.index(f"riem-{man}"), ids.index(nadere), f"riem-{man} ligt over {nadere}")

    def test_golf_moet_boven_de_boot_uit_torenten(self):
        doc = {"items": [{"id": "boot", "soort": "beeld", "punten": [[-5, 440], [1371, 916]], "extra": {"leeg_boven": .117}},
                         {"id": "golf-top", "soort": "lijn", "punten": [[0, 300], [930, 63]]}]}
        c = server.controles(doc)
        self.assertIn("433 px", c[-1]["tekst"])
        self.assertTrue(c[-1]["ok"])
        doc["items"][1]["punten"] = [[0, 300], [930, 280]]
        self.assertFalse(server.controles(doc)[-1]["ok"])

    def test_tekening_erbij_hangen(self):
        self.w.doe(1, [{"wat": "nieuw", "id": "kast", "naam": "Kast", "laag": "Boot", "soort": "beeld",
                        "punten": [[0, 0], [10, 10]]}], "agent")
        self.assertNotIn("beeld", self.it("kast"))
        self.w.doe(1, [{"wat": "status", "id": "kast", "status": "akkoord"}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "plaatje", "id": "kast", "beeld": "bestaat-niet"}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "plaatje", "id": "kast", "beeld": "boot"}], "jij")
        self.w.doe(1, [{"wat": "plaatje", "id": "kast", "beeld": "boot"}], "agent")
        self.assertEqual((self.it("kast")["beeld"], self.it("kast")["status"]), ("boot", "open"))

    def test_extra_van_de_agent(self):
        self.w.doe(1, [{"wat": "nieuw", "id": "riem-x", "naam": "Riem", "laag": "Riemen", "soort": "riem",
                        "punten": [[1, 1], [2, 2], [3, 3]]}], "agent")
        self.w.doe(1, [{"wat": "status", "id": "riem-x", "status": "akkoord"}], "agent")
        self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"breed": 24}}], "agent")
        self.assertEqual(self.it("riem-x")["extra"]["breed"], 24)
        self.assertEqual(self.it("riem-x")["status"], "open")            # een nieuwe maat is nieuw werk
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"kleur": "blauw"}}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"breed": "groot"}}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"hand": [1, 2, 3]}}], "agent")
        self.w.doe(1, [{"wat": "status", "id": "riem-x", "status": "akkoord"}], "agent")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"breed": 30}}], "jij")

    def test_riem_ligt_binnenboord(self):
        doc = {"items": [
            {"id": "boot", "naam": "Boot", "soort": "beeld", "punten": [[0, 0], [1000, 700]], "laag": "Boot"},
            {"id": "man", "naam": "Roeier", "soort": "beeld", "punten": [[460, 100], [540, 300]],
             "laag": "Bemanning", "extra": {"hand": [.5, .4], "heup": .5}},
            {"id": "riem", "naam": "Riem", "soort": "riem", "beeld": "riem",
             "punten": [[500, 180], [700, 200], [900, 220]], "laag": "Riemen",
             "extra": {"man": "man", "breed": 20}},
        ]}
        def dolcheck():
            return [x for x in server.controles(doc) if "binnenboord" in x["tekst"]]
        self.assertTrue(dolcheck()[0]["ok"], dolcheck()[0]["tekst"])    # man in het midden, dol aan de rand
        doc["items"][1]["punten"] = [[700, 100], [780, 300]]            # hij zit aan de outside van zijn dol
        self.assertFalse(dolcheck()[0]["ok"])

    def test_extra_wisst_een_verwijzing(self):
        # een riem die in de dol rust, hoort bij geen hand: `man` mag weg
        self.w.doe(1, [{"wat": "nieuw", "id": "r", "naam": "Riem", "laag": "Riemen", "soort": "riem",
                        "punten": [[10, 10], [20, 20], [30, 30]], "beeld": "riem", "extra": {"man": "a"}}],
                   "agent")
        rev = self.w.doc(1)["rev"]
        self.w.doe(1, [{"wat": "extra", "id": "r", "extra": {"man": None}, "rev": rev}], "agent")
        self.assertIsNone(self.it("r")["extra"]["man"])
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "extra", "id": "r", "extra": {"man": 7}}], "agent")   # mag niet

    def test_slapen_van_de_speler_houdt_aanbod_van_de_agent(self):
        """Een sleepactie is een plek, geen keuze: het aanbod van de agent blijft staan."""
        self.w.doe(1, [{"wat": "nieuw", "id": "j", "naam": "Stuk J", "laag": "Boot", "soort": "punt",
                        "punten": [[3, 3]]}], "jij")
        rev = self.w.doc(1)["rev"]
        self.w.doe(1, [{"wat": "zet", "id": "j", "punten": [[9, 9]], "rev": rev}], "agent")
        self.assertEqual(self.it("j")["strijd"]["door"], "agent")
        rev = self.w.doc(1)["rev"]
        d = self.w.doe(1, [{"wat": "zet", "id": "j", "punten": [[5, 5]], "rev": rev}], "jij")
        self.assertEqual(self.it("j")["punten"], [[5, 5]])
        self.assertEqual(self.it("j")["strijd"]["punten"], [[9, 9]])
        self.assertIn("staat nog", d["log"][-1]["tekst"])
        # een aanbod dat van de speler zélf kwam, vervalt wél als hij hem daarna verzet
        self.w.doe(1, [{"wat": "nieuw", "id": "j2", "naam": "Stuk J2", "laag": "Boot", "soort": "punt",
                        "punten": [[1, 1]]}], "agent")
        oud = self.w.doc(1)["rev"]                       # de speler zag een oudere versie
        self.w.doe(1, [{"wat": "zet", "id": "j2", "punten": [[2, 2]], "rev": oud}, {"wat": "status",
                        "id": "j2", "status": "akkoord"}], "agent")
        self.w.doe(1, [{"wat": "zet", "id": "j2", "punten": [[7, 7]], "rev": oud}], "jij")
        self.assertEqual(self.it("j2")["strijd"]["door"], "jij")
        rev = self.w.doc(1)["rev"]
        self.w.doe(1, [{"wat": "zet", "id": "j2", "punten": [[4, 4]], "rev": rev}], "jij")
        self.assertNotIn("strijd", self.it("j2"))

    def test_delegeren_vraagt_om_een_chatopdracht(self):
        """Een aanbod van de agent mag de agent overnemen als de speler dat in de chat vraagt —
        het log zegt dan dat het verzoek uit de chat kwam, en alleen de agent heeft die actie."""
        rev = self.w.doc(1)["rev"]
        d = self.w.doe(1, [{"wat": "nieuw", "id": "j", "naam": "j", "laag": "Boot", "soort": "beeld",
                            "punten": [[10, 10], [20, 20]]}], "jij")
        basis = d["rev"]
        self.w.doe(1, [{"wat": "zet", "id": "j", "punten": [[30, 30], [40, 40]], "rev": basis}], "agent")
        d = self.w.doe(1, [{"wat": "delegeer", "id": "j", "rev": basis}], "agent")
        self.assertEqual(self.it("j")["punten"], [[30, 30], [40, 40]])
        self.assertEqual((self.it("j")["status"], self.it("j")["status_door"]), ("akkoord", "agent"))
        self.assertEqual(self.it("j")["herkomst"], "voorstel")   # de plek komt van de agent, ook voor het gereedschap
        self.assertEqual(d["log"][-1]["wie"], "agent")
        self.assertTrue("in de chat" in d["log"][-1]["tekst"])
        with self.assertRaises(server.Fout):          # de speler delegeert niet, die klikt
            self.w.doe(1, [{"wat": "delegeer", "id": "j", "rev": d["rev"]}], "jij")
        # een aanbod van de speler zelf laat de agent staan
        d2 = self.w.doe(1, [{"wat": "zet", "id": "j", "punten": [[5, 5], [15, 15]], "rev": d["rev"]}], "jij")
        with self.assertRaises(server.Fout):
            self.w.doe(1, [{"wat": "delegeer", "id": "j", "rev": d2["rev"]}], "agent")

    def test_verhouding_van_de_tekening(self):
        """Een stuk dat in een andere verhouding staat dan zijn tekening meet, is uitgerekte art."""
        tek = server.tekeningen()
        naam = next((k for k in ("queequeg-werp", "queequeg-staat", "riem") if k in tek), None)
        if not naam:
            self.skipTest("art/maten.json meet geen figuur")
        w, h = tek[naam]
        van = [{"wat": "nieuw", "id": "q", "naam": "Queequeg", "laag": "Bemanning", "soort": "beeld",
                "punten": [[10, 10], [10 + w, 10 + h]], "reden": "x", "beeld": naam}]
        self.w.doe(1, van, "agent")
        c = [x for x in server.controles(self.w.doc(1)) if x["id"] == "q" and "verhouding" in x["tekst"]]
        self.assertEqual(len(c), 1)
        self.assertTrue(c[0]["ok"])
        # dezelfde tekening in het vierkant van de hangende armen: 0,55 × zijn eigen breedte
        self.w.doe(1, [{"wat": "zet", "id": "q", "punten": [[10, 10], [10 + round(w * .55), 10 + h]],
                        "rev": self.w.doc(1)["rev"]}], "jij")
        c = [x for x in server.controles(self.w.doc(1)) if x["id"] == "q" and "verhouding" in x["tekst"]]
        self.assertFalse(c[0]["ok"])
        self.assertIn("0.55", c[0]["tekst"])

    def test_breedte_van_een_riem_volgt_zijn_tekening(self):
        """Een riem-achtig stuk meet zijn breedte aan de lengte, anders halveert het ijzer."""
        tek = server.tekeningen()
        if "riem" not in tek:
            self.skipTest("art/maten.json meet geen riem")
        w, h = tek["riem"]
        l = 600
        goed = round(l * w / h, 1)
        self.w.doe(1, [{"wat": "nieuw", "id": "riem-x", "naam": "Riem X", "laag": "Riemen",
                              "soort": "riem", "punten": [[100, 100], [100, 100 + l / 2], [100, 100 + l]],
                              "reden": "x", "beeld": "riem", "extra": {"breed": goed}}], "agent")
        c = [x for x in server.controles(self.w.doc(1)) if x["id"] == "riem-x" and "verhouding" in x["tekst"]]
        self.assertEqual(len(c), 1)
        self.assertTrue(c[0]["ok"])
        self.w.doe(1, [{"wat": "extra", "id": "riem-x", "extra": {"breed": round(goed / 2, 1)}}], "agent")
        c = [x for x in server.controles(self.w.doc(1)) if x["id"] == "riem-x" and "verhouding" in x["tekst"]]
        self.assertFalse(c[0]["ok"])

    def test_http(self):
        s = server.maak("127.0.0.1", 0, self.t.name + "/h", self.t.name + "/sleutel")
        threading.Thread(target=s.serve_forever, daemon=True).start()
        self.addCleanup(s.server_close)
        self.addCleanup(s.shutdown)
        url = f"http://127.0.0.1:{s.server_port}"

        def vraag(pad, body=None, methode=None, **kop):
            rq = urllib.request.Request(url + pad, None if body is None else json.dumps(body).encode(), kop,
                                        method=methode or ("POST" if body is not None else "GET"))
            try:
                with urllib.request.urlopen(rq, timeout=5) as r:
                    return r.status, r.headers, r.read()
            except urllib.error.HTTPError as f:
                return f.code, f.headers, f.read()
        self.assertIsNone(vraag("/")[1]["X-Frame-Options"])
        # een hoofd alleen: de previewomgeving polt de haven zo, en mag geen 501 zien
        for pad in ("/", "/roeicyclus.html", "/api/beeld?n=1"):
            code, kop, lijf = vraag(pad, methode="HEAD")
            self.assertEqual((code, lijf), (200, b""), f"HEAD {pad}")
            self.assertEqual(int(kop["Content-Length"]) > 0, True, f"HEAD {pad}: lengte ontbreekt")
        self.assertEqual(vraag("/art/../server.py")[0], 404)
        self.assertEqual(vraag("/api/beeld?n=8")[0], 400)
        nieuw = {"n": 1, "acties": [{"wat": "nieuw", "id": "v", "naam": "Vraag", "laag": "Vragen", "soort": "punt", "punten": [[1, 2]], "reden": "x"}]}
        self.assertEqual(vraag("/api/doe", nieuw, **{"Content-Type": "text/plain"})[0], 404)
        self.assertEqual(vraag("/api/doe", nieuw, **{"Content-Type": "application/json", "X-Agent-Sleutel": "fout"})[0], 403)
        self.assertEqual(vraag("/api/doe", nieuw, **{"Content-Type": "application/json"})[0], 200)
        self.assertEqual(json.loads(vraag("/api/beeld?n=1")[2])["items"][0]["herkomst"], "jij")
        # het proefspelen: de pagina wordt geleverd, en een beeld zonder boot geeft een reden, geen ramp
        self.assertEqual(vraag("/roeicyclus.html")[0], 200)
        self.assertEqual(vraag("/roeicyclus.js")[0], 200)
        voor = json.loads(vraag("/api/beeld?n=1")[2])["rev"]
        code, _, lijf = vraag("/api/roeicyclus?n=1")
        self.assertEqual((code, json.loads(lijf)["fout"]), (400, "Er staat geen boot in dit beeld"))
        self.assertEqual(json.loads(vraag("/api/beeld?n=1")[2])["rev"], voor, "proefspelen schrijft niets in het werk")


if __name__ == "__main__":
    unittest.main()
