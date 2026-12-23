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