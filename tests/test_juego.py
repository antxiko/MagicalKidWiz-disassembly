"""Las escenas de tools/gif_juego.py: con el tramo que se dice entrando por la derecha nacen enemigos de su tipo, y
mientras hay un enemigo grande (0xC0F0) no nace ninguno."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
import gif_juego as G  # noqa: E402


def tipos(ronda, prepara, cuadros):
    g = G.empieza(ronda, prepara)
    vistos = set()
    g.cuadros(cuadros, lambda g: vistos.update(g.mem[0xC016 + 16 * i] for i in range(4) if g.mem[0xC013 + 16 * i]))
    return g, vistos


class Escenas(unittest.TestCase):
    def test_el_tipo_6_en_su_tramo(self):
        g, vistos = tipos(0, G.exterior(68), 500)
        self.assertEqual(G.tramo_que_entra(g), 68)
        self.assertEqual(vistos, {6})

    def test_con_el_enemigo_grande_no_nace_ninguno(self):
        g, vistos = tipos(0, G.exterior(64), 500)          # el tramo 64 de la ronda 1 lleva el bit 4
        self.assertEqual(g.mem[0xC0F0], 1)
        self.assertEqual(vistos, set())


if __name__ == "__main__":
    unittest.main()
