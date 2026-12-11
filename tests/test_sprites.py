"""La tabla de tools/sprites.py: cada dibujo, en su casilla, elegido donde dice."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import sprites as S  # noqa: E402
import wiz_formatos as F  # noqa: E402

ROM = S.ROM


class Sprites(unittest.TestCase):
    def test_cada_dibujo_se_elige_donde_dice(self):
        for a, casilla, _c, es, _en, citas in S.TABLA:
            self.assertTrue(citas, hex(a))
            for byte, valor in citas:
                self.assertEqual(ROM[byte - 0x4000], valor, "%s: 0x%04X" % (es[:30], byte))

    def test_el_dibujo_esta_en_su_casilla(self):
        """Los de 0x9000 y 0x9400: la casilla es la que deja carga_sprites."""
        vram = F.sprites_vram(ROM)
        for a, casilla, *_ in S.TABLA:
            if 0x9000 <= a < 0x95C0:
                self.assertEqual(vram[casilla * 32:casilla * 32 + 32], ROM[a - 0x4000:a - 0x4000 + 32], hex(a))
            for byte, valor in _[-1]:
                if 0x6000 <= byte < 0x8000 and valor >= 0x28 and valor != 0x80:
                    if valor & 0x80 == 0 and casilla < 32 and a < 0xA000:
                        self.assertEqual(valor >> 2, casilla, "0x%04X" % byte)

    def test_todos_los_dibujos_de_la_rom(self):
        """46 de 0x9000-0x95BF y 25 de los bloques de 0xA84E-0xB9CB: 71 dibujos."""
        self.assertEqual(len(S.dibujos()), 32 + 14 + 8 + 4 + 8 + 2 + 1)


if __name__ == "__main__":
    unittest.main()
