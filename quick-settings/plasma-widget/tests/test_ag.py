"""ag.py'nin saf yardımcıları / pure helpers of ag.py (libnm gerekmez / no libnm needed).

Çalıştır / run:  python3 -m unittest discover -s quick-settings/plasma-widget/tests
"""
import importlib.util
import unittest
from pathlib import Path

_yol = Path(__file__).resolve().parent.parent / "contents" / "code" / "ag.py"
_spec = importlib.util.spec_from_file_location("ag", _yol)
ag = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ag)

# libnm'deki değerler / the values in libnm
SABIT = {"KEY_MGMT_802_1X": 0x200, "KEY_MGMT_SAE": 0x400, "KEY_MGMT_PSK": 0x100,
         "KEY_MGMT_OWE": 0x800, "PRIVACY": 0x1}


def nokta(ssid, sinyal, guv="psk"):
    return {"ssid": ssid, "sinyal": sinyal, "guvenlik": guv}


class Guvenlik(unittest.TestCase):
    def test_turler(self):
        self.assertEqual(ag.guvenlik(0, 0, 0, SABIT), "acik")
        self.assertEqual(ag.guvenlik(1, 0, 0, SABIT), "wep")
        self.assertEqual(ag.guvenlik(1, 0x100, 0x100, SABIT), "psk")
        self.assertEqual(ag.guvenlik(1, 0, 0x400, SABIT), "sae")
        self.assertEqual(ag.guvenlik(0, 0, 0x800, SABIT), "owe")

    def test_kurumsal_once_gelir(self):
        # WPA2/WPA3 Enterprise karışık bayrakla da kurumsal sayılır / mixed flags still count as enterprise
        self.assertEqual(ag.guvenlik(1, 0x200, 0x300, SABIT), "kurumsal")

    def test_gecis_modu_sae(self):
        # WPA2/WPA3 geçiş modu: SAE seçilir (parolası aynıdır) / transition mode picks SAE
        self.assertEqual(ag.guvenlik(1, 0, 0x500, SABIT), "sae")


class Birlestir(unittest.TestCase):
    def test_ayni_ssid_en_gucluyu_tutar(self):
        a = ag.birlestir([nokta("Ev", 40), nokta("Ev", 90), nokta("Ev", 70)], None, set())
        self.assertEqual(len(a), 1)
        self.assertEqual(a[0]["sinyal"], 90)

    def test_gizli_aglar_atlanir(self):
        self.assertEqual(ag.birlestir([nokta("", 99)], None, set()), [])

    def test_siralama(self):
        a = ag.birlestir(
            [nokta("Zayif", 20), nokta("Guclu", 95), nokta("Kayitli", 30), nokta("Bagli", 10)],
            "Bagli", {"Kayitli", "Bagli"},
        )
        self.assertEqual([x["ssid"] for x in a], ["Bagli", "Kayitli", "Guclu", "Zayif"])
        self.assertTrue(a[0]["bagli"])
        self.assertTrue(a[1]["kayitli"])
        self.assertFalse(a[2]["kayitli"])

    def test_ayni_cubukta_ada_gore(self):
        # 52 ile 70 aynı çubuk: sinyal oynasa da sıra değişmez / same bar count keeps the order stable
        a = ag.birlestir([nokta("b", 70), nokta("A", 52)], None, set())
        self.assertEqual([x["ssid"] for x in a], ["A", "b"])

    def test_seviye(self):
        self.assertEqual([ag.seviye(s) for s in (0, 1, 24, 25, 49, 50, 74, 75, 100)], [0, 1, 1, 2, 2, 3, 3, 4, 4])


class Parola(unittest.TestCase):
    def test_turkce_ve_tirnak(self):
        p = "çğ'\"$ü ş;`x"
        self.assertEqual(ag.parola_coz(p.encode().hex()), p)

    def test_bozuk(self):
        self.assertIsNone(ag.parola_coz("zz"))
        self.assertIsNone(ag.parola_coz("ff"))  # geçersiz UTF-8 / invalid UTF-8


if __name__ == "__main__":
    unittest.main()
