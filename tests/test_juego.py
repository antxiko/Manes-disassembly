"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_tecla_e(self):
        for n, fin in enumerate(("muere", "muere", None, "muere")):
            p = J.Partida(n)
            for _ in range(5):
                if not p.fin:
                    p.una("e")
            self.assertEqual(p.fin, fin, n + 1)

    def test_el_hielo_se_acaba_con_las_teclas(self):
        p = J.Partida(2)
        p.plano()
        for _ in range(100):
            p.juega()
            if p.fin:
                break
        self.assertEqual((p.fin, p.yo()[0]), ("hecho", 68))

    def test_la_ruta_del_agua(self):
        p = J.Partida(1)
        with open(os.path.join(RAIZ, "tools", "ruta_del_agua.json")) as f:
            js = json.load(f)
        for o in js:
            p.una(*o)
        while not p.fin:
            p.una("abajo")
        self.assertEqual(p.fin, "hecho")


if __name__ == "__main__":
    unittest.main()
