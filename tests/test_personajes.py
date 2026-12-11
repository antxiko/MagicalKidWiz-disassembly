"""Los personajes de la web (tools/personajes.py) contra las rutinas de pintar del cartucho ejecutadas en nuestro Z80
(tools/wiz_run.py): para cada estado se pone el objeto en la RAM, se llama a la rutina y se lee la tabla de
atributos (0x1B00) y los dibujos (0x3800) que deja."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from wiz_run import Juego  # noqa: E402
import personajes as PJ  # noqa: E402

Y, X = 0x50, 0x60


def sat(g, slot, n):
    a = 0x1B00 + slot * 4
    return [tuple(g.vdp.vram[a + 4 * k:a + 4 * k + 4]) for k in range(n)]


def esperado(capas):
    return [(Y + dy, X + dx, d, c) for dy, dx, d, c in capas]


class Personajes(unittest.TestCase):
    def test_wiz(self):
        """pinta_wiz (0x6647): sprites 8 y 9."""
        for estado in range(2, 10):
            for cuenta in (0, 5, 8, 0x0A, 0x0C, 0x10, 0x1E):
                for andando in (0, 1):
                    for cuerpo in (0x06, 0x04, 0x0D):
                        g = Juego()
                        g.mem[0xC004:0xC00D] = bytes([estado, Y, X, andando, 0, cuenta, 0, 0, 3])
                        g.mem[0xC069], g.mem[0xC113], g.mem[0xC152] = 0, 0, cuerpo
                        g.llama(0x6647)
                        capas = PJ.wiz(estado, cuenta, andando, cuerpo)
                        vistos = sat(g, 8, 2)
                        caso = (estado, cuenta, andando, cuerpo)
                        if len(capas) == 1:                  # al final de la muerte: el sombrero solo
                            self.assertEqual(vistos[0][:3], esperado(capas)[0][:3], caso)
                            self.assertEqual(vistos[1][0], 0xD1, caso)
                        else:
                            self.assertEqual(vistos, esperado(capas), caso)

    def test_wiz_invencible(self):
        for cuadro in (0, 4):
            g = Juego()
            g.mem[0xC004:0xC00D] = bytes([2, Y, X, 0, 0, 0, 0, 0, 3])
            g.mem[0xC069], g.mem[0xC113], g.mem[0xC0DE] = 0, 1, cuadro
            g.llama(0x6647)
            self.assertEqual(sat(g, 8, 4), esperado(PJ.invencible(cuadro)))

    def test_enemigos(self):
        """pinta_enemigo (0x6546) con IX en el primer enemigo y su sprite en 0x1B30."""
        for tipo in range(8):
            for estado in range(1, 10):
                for cuenta in range(8):
                    for extra in (0, 1):
                        for wiz_x in (X - 8, X + 8):
                            g = Juego()
                            g.mem[0xC006] = wiz_x
                            g.mem[0xC013:0xC020] = bytes([estado, Y, X, tipo, 0, cuenta, 0, 0, 0, 0, extra, 0x30, 0])
                            g.ix = 0xC013
                            g.llama(0x6546)
                            capas = PJ.enemigo(tipo, estado, cuenta, extra, wiz_x, X)
                            caso = (tipo, estado, cuenta, extra, wiz_x)
                            visto = sat(g, 12, 1)[0]
                            if capas:
                                self.assertEqual([visto], esperado(capas), caso)
                            else:
                                self.assertEqual(visto[0], 0xD1, caso)

    def test_enemigo_grande(self):
        for estado in (1, 2, 3, 4, 5):
            for mira in (0, 1):
                g = Juego()
                g.mem[0xC0FB:0xC0FF] = bytes([estado, Y, X, mira])
                g.llama(0x64AB)
                self.assertEqual(sat(g, 25, 4), esperado(PJ.grande(estado, mira)), (estado, mira))

    def test_objeto5_y_bola(self):
        for estado in range(1, 6):
            for sentido in (2, 3):
                g = Juego()
                g.mem[0xC004] = sentido
                g.mem[0xC105:0xC108] = bytes([estado, Y, X])
                g.llama(0x442B)
                capas = PJ.objeto5(estado, sentido)
                self.assertEqual(sat(g, 2, len(capas)), esperado(capas), (estado, sentido))
        g = Juego()
        g.mem[0xC11D:0xC120] = bytes([1, Y, X])
        g.llama(0x6DA3)
        self.assertEqual(sat(g, 6, 2), esperado(PJ.bola()))

    def test_objeto_que_cruza(self):
        g = Juego()
        g.mem[0xC101:0xC104] = bytes([1, Y, X])
        g.llama(0x5D84)
        self.assertEqual(sat(g, 4, 2), esperado(PJ.cruza()))

    def test_disparos_y_balas(self):
        for estado, tipo, paso in ((1, 0, 4), (1, 1, 3), (1, 1, 0xFD), (1, 5, 2), (2, 0, 3)):
            g = Juego()
            g.mem[0xC165:0xC16B] = bytes([estado, Y, X, paso, 0, tipo])
            g.llama(0x4615)
            self.assertEqual(sat(g, 0, 1), esperado(PJ.disparo(estado, tipo, paso)), (estado, tipo, paso))
        for tipo in range(5):
            g = Juego()
            g.mem[0xC16B:0xC170] = bytes([1, Y, X, 0, tipo])
            g.llama(0x465E)
            self.assertEqual(sat(g, 1, 1), esperado(PJ.bala(tipo)), tipo)

    def test_premios(self):
        """pinta_premio (0x4BBD): el dibujo de 0xA9CE en la casilla 58 y el sprite 0xE8 con el color de 0xC0E8."""
        for k in range(8):
            g = Juego()
            g.mem[0xC0E5], g.mem[0xC0E9], g.mem[0xC0E8] = 1, k, PJ.COLOR_PREMIO[k]
            g.mem[0xC0E6], g.mem[0xC0E7] = Y, X
            g.llama(0x4BBD)
            self.assertEqual(sat(g, 24, 1), esperado(PJ.premio(k)), k)
            self.assertEqual(bytes(g.vdp.vram[0x3F40:0x3F60]), PJ.casillas(premio=k)[58 * 32:59 * 32], k)

    def test_cargas(self):
        """Las casillas de cada carga, contra la VRAM que dejan las rutinas que las cargan."""
        g = Juego()
        g.llama(0x72B3)                                      # carga_sprites
        self.assertEqual(bytes(g.vdp.vram[0x3800:0x4000]), PJ.casillas())
        for carga, rutina, ram in (("invencible", 0x523D, {}),          # usa_objeto5
                                   ("grande", 0x45A2, {}),              # pide_enemigo_grande
                                   ("zona3", 0x43C6, {0xC148: 1})):     # carga_sprites_pedidos, zona 3
            g = Juego()
            g.llama(0x72B3)
            for a, v in ram.items():
                g.mem[a] = v
            g.llama(rutina)
            self.assertEqual(bytes(g.vdp.vram[0x3800:0x4000]), PJ.casillas(carga), carga)


if __name__ == "__main__":
    unittest.main()
