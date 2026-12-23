"""De werparm: de doos volgt zijn heup, het ijzer volgt zijn vuist, de breedte volgt de art.

Deze tests meten met `art/maten.json` zoals die is — het zijn geen aannames over getallen, het zijn de
regels zelf. Verandert de art, dan veranderen de getallen mee en blijven de tests staan.
"""
import math
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import zet_riemen as z  # noqa: E402


class Test(unittest.TestCase):
    def setUp(self):
        self.stuk = {
            "queequeg": {"id": "queequeg", "naam": "Queequeg", "soort": "beeld", "beeld": "queequeg-staat",
                         "punten": [[650, 461.1], [715, 638.1]], "extra": {"bij": "boot", "heup": 0.56,
                                                                          "hand": [0.74, 0.3]}},
            "harpoen": {"id": "harpoen", "naam": "Harpoen", "soort": "riem", "beeld": "harpoen",
                        "punten": [[620.6, 548.4], [707.9, 526.5], [901.9, 477.9]],
                        "extra": {"man": "queequeg", "breed": 13}},
        }

    def test_werp_man_tekent_de_ermee_die_erbij_hoort(self):
        akt, nieuw = z.werp_man(4, self.stuk)
        self.assertEqual([a["wat"] for a in akt], ["plaatje", "zet", "extra"])
        self.assertEqual(akt[0]["beeld"], "queequeg-werp")
        self.assertEqual(nieuw["beeld"], "queequeg-werp")
        self.assertEqual(nieuw["extra"]["hand"], z.M["handpunt"]["queequeg-werp"])

    def test_werp_man_verplaatst_geen_heup(self):
        """Zijn heup blijft waar hij stond; alleen de doos wordt breder."""
        _, nieuw = z.werp_man(4, self.stuk)
        h = z.M["heuppunt"]

        def heup(p, naam):
            (x0, y0), (x1, y1) = p
            f = h[naam]
            return (x0 + f[0] * (x1 - x0), y0 + f[1] * (y1 - y0))

        (x0, y0), (x1, y1) = nieuw["punten"]
        hx, hy = heup(nieuw["punten"], "queequeg-werp")
        ox, oy = heup(self.stuk["queequeg"]["punten"], "queequeg-staat")
        self.assertLess(abs(hx - ox), .6)
        self.assertLess(abs(hy - oy), .6)
        self.assertEqual([round(x1 - x0), round(y1 - y0)], z.M["bemanning"]["queequeg-werp"])

    def test_harpoen_gaat_door_de_gemeten_vuist(self):
        _, nieuw = z.werp_man(4, self.stuk)
        b = {**self.stuk, "queequeg": {**self.stuk["queequeg"], **nieuw}}
        akt = z.harpoen(b, False)
        p = [a for a in akt if a["wat"] == "zet"][0]["punten"]
        (x0, y0), (x1, y1) = b["queequeg"]["punten"]
        f = z.M["handpunt"]["queequeg-werp"]
        fx, fy = x0 + f[0] * (x1 - x0), y0 + f[1] * (y1 - y0)
        (gx, gy), _, (bx, by) = p
        t = max(0, min(1, ((fx - gx) * (bx - gx) + (fy - gy) * (by - gy)) / ((bx - gx) ** 2 + (by - gy) ** 2)))
        self.assertLess(math.hypot(gx + t * (bx - gx) - fx, gy + t * (by - gy) - fy), .6)
        self.assertAlmostEqual(t, z.GREEP, places=2)

    def test_harpoen_behoudt_richting_en_lengte_van_de_speler(self):
        _, nieuw = z.werp_man(4, self.stuk)
        b = {**self.stuk, "queequeg": {**self.stuk["queequeg"], **nieuw}}
        p = [a for a in z.harpoen(b, False) if a["wat"] == "zet"][0]["punten"]
        oud, nieuw_ = self.stuk["harpoen"]["punten"], p
        l0 = math.hypot(oud[2][0] - oud[0][0], oud[2][1] - oud[0][1])
        l1 = math.hypot(nieuw_[2][0] - nieuw_[0][0], nieuw_[2][1] - nieuw_[0][1])
        self.assertAlmostEqual(l0, l1, places=0)
        self.assertAlmostEqual(math.atan2(oud[2][1] - oud[0][1], oud[2][0] - oud[0][0]),
                               math.atan2(nieuw_[2][1] - nieuw_[0][1], nieuw_[2][0] - nieuw_[0][0]), places=4)

    def test_harpoen_breedte_volgt_de_art(self):
        _, nieuw = z.werp_man(4, self.stuk)
        b = {**self.stuk, "queequeg": {**self.stuk["queequeg"], **nieuw}}
        ex = [a for a in z.harpoen(b, False) if a["wat"] == "extra"][0]["extra"]
        p = [a for a in z.harpoen(b, False) if a["wat"] == "zet"][0]["punten"]
        l = math.hypot(p[2][0] - p[0][0], p[2][1] - p[0][1])
        db, dl = z.M["benodigd"]["harpoen"]
        self.assertEqual(ex["breed"], round(l * db / dl, 1))
        self.assertGreater(ex["breed"], b["harpoen"]["extra"]["breed"])   # 13 halveerde het ijzer

    def test_roeiend_beeld_houdt_zijn_hand_riem(self):
        """Buiten beeld 4 is de werparm er niet: daar hangt zijn hand aan zijn riem."""
        for n in (1, 2, 3, 6, 7):
            self.assertEqual(z.werp_man(n, self.stuk), ([], None))

    def test_zonder_werparm_is_er_niets_te_hangen(self):
        """Een art zonder gemeten vuist levert geen verzonnen punt op."""
        m = z.M
        probeer = dict(m)
        probeer["handpunt"] = {k: v for k, v in m["handpunt"].items() if k != "queequeg-werp"}
        z.M = probeer
        try:
            _, nieuw = z.werp_man(4, self.stuk)
            b = {**self.stuk, "queequeg": {**self.stuk["queequeg"], **nieuw}}
            self.assertEqual(z.harpoen(b, False), [])
        finally:
            z.M = m



    def test_cyclus_draait_op_de_boot_van_de_speler(self):
        """De drie houdingen van de slag, op zijn box: zijn maat blijft, elke fase past erin."""
        doc = {"beeld": 1, "items": [
            {"id": "boot", "soort": "beeld", "laag": "Boot", "status": "akkoord", "beeld": "boot",
             "punten": [[-7.9, 452], [1368.1, 928.2]], "extra": {}},
            {"id": "horizon", "soort": "lijn", "laag": "Golven", "status": "akkoord", "punten": [[0, 279], [1365, 279]]},
            {"id": "golf-hoogste", "soort": "lijn", "laag": "Golven", "status": "later", "punten": [[0, 170], [1365, 150]]},
        ]}
        c = z.cyclus(doc)
        self.assertEqual([f["houding"] for f in c["fasen"]], list(z.FASEN))
        self.assertEqual([set(f["stukken"]) for f in c["fasen"]], [set(c["fasen"][0]["stukken"])] * 3)
        self.assertEqual({k: v["status"] for k, v in c["lijnen"].items()}, {"horizon": "akkoord", "golf-hoogste": "later"})
        for f in c["fasen"]:
            s = f["stukken"]
            self.assertEqual(s["boot"]["punten"], doc["items"][0]["punten"], "zijn boot blijft de zijne")
            for id_, _, _, _, dol, _, _ in z.sloep.MANNEN:
                man, riem = s[id_], s[f"riem-{id_}"]
                self.assertEqual(man["beeld"], f"{id_}-{f['houding']}")
                p = s[f"dol-{dol}"]["punten"]
                self.assertLess(math.hypot(riem["punten"][1][0] - (p[0][0] + p[-1][0]) / 2,
                                           riem["punten"][1][1] - (p[0][1] + p[-1][1]) / 2), 16,
                                f"de riem van {id_} ligt niet in zijn dol in {f['houding']}")
                (x0, y0), (x1, y1) = man["punten"]
                h = y1 - y0
                hand = man["extra"]["hand"]
                hx, hy = x0 + hand[0] * (x1 - x0), y0 + hand[1] * (y1 - y0)
                (gx, gy), (dx, dy) = riem["punten"][0], riem["punten"][1]
                t = max(0, min(1, ((hx - gx) * (dx - gx) + (hy - gy) * (dy - gy)) / max(1, (dx - gx) ** 2 + (dy - gy) ** 2)))
                self.assertLess(math.hypot(gx + t * (dx - gx) - hx, gy + t * (dy - gy) - hy) / h, .06,
                                f"{id_} houdt zijn riem niet in {f['houding']}")

    def test_cyclus_roeit_niet_waar_de_sloep_omligt(self):
        boot = {"id": "boot", "soort": "beeld", "laag": "Boot", "beeld": "boot",
                "punten": [[0, 400], [1365, 876]], "extra": {}}
        with self.assertRaises(KeyError):
            z.cyclus({"beeld": 5, "items": [boot]})
        with self.assertRaises(KeyError):
            z.cyclus({"beeld": 1, "items": []})

    def test_cyclus_werp_rolt_niet_terug_in_zijn_riem(self):
        """Beeld 4: Queequeg staat en werpt. De slag bouwt de anderen; zijn stukken blijven zoals ze staan."""
        doc = {"beeld": 4, "items": [
            {"id": "boot", "soort": "beeld", "laag": "Boot", "beeld": "boot", "status": "akkoord",
             "punten": [[-5, 470], [1371, 946.2]], "extra": {}},
            {"id": "queequeg", "soort": "beeld", "laag": "Bemanning", "beeld": "queequeg-werp", "status": "akkoord",
             "punten": [[630.8, 429.9], [729.3, 697.9]], "extra": {"hand": [0.727, 0.025]}},
            {"id": "riem-queequeg", "soort": "riem", "laag": "Riemen", "beeld": "riem", "status": "akkoord",
             "punten": [[763.3, 619.2], [1014.4, 654.5], [1325.0, 698.1]], "extra": {"man": None, "breed": 24.3}},
            {"id": "dol-queequeg", "soort": "beeld", "laag": "Riemen", "status": "akkoord",
             "punten": [[1003.4, 647.6], [1025.4, 661.3]], "extra": {}},
        ]}
        c = z.cyclus(doc)
        for f in c["fasen"]:
            self.assertNotIn("queequeg", f["stukken"], "de werpende man mag niet terug de riem in")
            self.assertIn("roeier-1", f["stukken"])
        self.assertEqual(set(c["meer"]), {"queequeg", "riem-queequeg", "dol-queequeg"})
        self.assertEqual(c["meer"]["queequeg"]["beeld"], "queequeg-werp")
        self.assertEqual(c["meer"]["riem-queequeg"]["punten"], doc["items"][2]["punten"])

    def test_een_verzette_boot_biedt_zijn_dollen_aan(self):
        """De dol van de speler die in beeld staat blijft staan — maar als de boot verzet is en de
        bouw eist hem meer dan 60 px op, dan krijgt hij een aanbod op de nieuwe rand (geen stilzwijgende
        verplaatsing en geen overgeslagen rood)."""
        it = {"id": "dol-queequeg", "punten": [[601.4, 628.6], [623.4, 642.2]]}
        a = {"id": "dol-queequeg", "punten": [[1007.1, 628.6], [1029.1, 642.2]]}
        self.assertGreater(z.verschoven(it, a), 60)
        b = {"id": "dol-queequeg", "punten": [[609.9, 632.0], [615.0, 639.0]]}
        self.assertLessEqual(z.verschoven(it, b), 60)

    def test_middelpunt_van_punt_en_doos(self):
        self.assertEqual(z.middelpunt([[10.0, 20.0]]), (10.0, 20.0))
        self.assertEqual(z.middelpunt([[0, 0], [4, 0], [4, 4]]), (8 / 3, 4 / 3))


if __name__ == "__main__":
    unittest.main()