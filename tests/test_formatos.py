"""Los formatos de tools/wiz_formatos.py contra el codigo del cartucho ejecutado (tools/wiz_run.py).

Cada prueba hace correr la rutina del cartucho que usa el dato (llama) y compara lo que deja en la VRAM o en
el mapa de RAM (0xC179, 19 x 32) con lo que sale del decodificador.
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import wiz_formatos as F  # noqa: E402
from wiz_run import Juego  # noqa: E402

ROM = open(os.path.join(RAIZ, "wiz.rom"), "rb").read()
SIN_BF = {0x469F: lambda g: setattr(g, "pc", g._pop())}   # casillas_bf es al azar: fuera


def mapa(g):
    return [bytes(g.mem[0xC179 + f * 32:0xC179 + f * 32 + 32]) for f in range(19)]


def columna(g, c):
    return bytes(g.mem[0xC179 + f * 32 + c] for f in range(19))


class Graficos(unittest.TestCase):
    def test_tercio(self):
        g = Juego()
        pat, col = F.tercio(ROM)
        for d in (0x00, 0x08, 0x10):
            g.de = d << 8
            g.llama(0x727C)
            a = d << 8
            self.assertEqual(bytes(g.vdp.vram[a:a + 0x800]), pat)
            self.assertEqual(bytes(g.vdp.vram[0x2000 + a:0x2800 + a]), col)

    def test_sprites(self):
        g = Juego()
        g.llama(0x72B3)
        self.assertEqual(bytes(g.vdp.vram[0x3800:0x4000]), F.sprites_vram(ROM))

    def test_paredes(self):
        for sala in range(10):
            g = Juego()
            g.mem[0xC06A] = sala
            g.llama(0x75F6)
            p, c = F.paredes(ROM, sala)
            for t in range(3):
                a = 0x610 + t * 0x800
                self.assertEqual(bytes(g.vdp.vram[a:a + 24]), p)
                self.assertEqual(bytes(g.vdp.vram[0x2000 + a:0x2000 + a + 24]), c)


class Mapas(unittest.TestCase):
    def test_exterior_de_las_tres_rondas(self):
        """empieza_ronda + entra_zona0 y luego desplaza_mapa columna a columna hasta el final de la lista."""
        for ronda in range(3):
            g = Juego()
            g.mem[0xC003] = ronda
            g.llama(0x7354)
            g.llama(0x752E)
            n = len(F.tramos_ronda(ROM, ronda)) * 8
            self.assertEqual(n, 768)
            vistas = {k: columna(g, k) for k in range(32)}
            filas_b, filas_c = [], []
            for k in range(32, n):
                g.mem[0xC162] = 1
                g.llama(0x46E5, SIN_BF)
                if g.mem[0xC0D6] and g.mem[0xC5C8] == 0x1F:
                    filas_b.append(g.mem[0xC5C7])
                if g.mem[0xC0D8] and g.mem[0xC61A] == 0x1E:
                    filas_c.append(g.mem[0xC619])
                vistas[k - 1] = columna(g, 30)
                vistas[k] = columna(g, 31)
            cols, bloques, cofres = F.exterior_montado(ROM, ronda, lambda i: filas_b[i], lambda i: filas_c[i])
            self.assertEqual(len(bloques), len(filas_b))
            self.assertEqual(len(cofres), len(filas_c))
            self.assertTrue(set(filas_b) <= {4, 13} and set(filas_c) <= {7, 16})
            for k in range(n):
                self.assertEqual(vistas[k], cols[k], "ronda %d columna %d" % (ronda + 1, k))

    def test_las_10_salas(self):
        for n in range(10):
            g = Juego()
            g.llama(0x7A1D)                                   # borra_mapa
            g.hl, g.a = 0xAACE + n * 0x10A, 0xC2
            g.llama(0x765A)                                   # pinta_dibujo
            self.assertEqual(mapa(g), [bytes(f) for f in F.sala(ROM, n)], "sala %d" % n)

    def test_las_salas_montadas(self):
        """pinta_sala (0x7596) entera: dibujo, cofre, plataforma y puertas, en las tres rondas."""
        for ronda in range(3):
            for n in range(10):
                g = Juego()
                g.mem[0xC003] = ronda
                g.llama(0x7354)
                g.mem[0xC06A] = n
                g.mem[0xC06C] = 1
                g.llama(0x7596)
                self.assertEqual(mapa(g), [bytes(f) for f in F.sala_montada(ROM, n, ronda)],
                                 "ronda %d sala %d" % (ronda + 1, n))

    def test_zonas_1_y_4(self):
        for a, base, fn in ((0xB9CC, 0x9F, F.zona1), (0xB8A2, 0xCC, F.zona4)):
            g = Juego()
            g.llama(0x7A1D)
            g.hl, g.a = a, base
            g.llama(0x765A)
            self.assertEqual(mapa(g), [bytes(f) for f in fn(ROM)])

    def test_zona3(self):
        """entra_zona3 mete 19 filas; luego cada sube_zona3 una mas por arriba, hasta el final de la lista."""
        filas = F.zona3_filas(ROM)
        self.assertEqual(len(filas), 25 * 8)
        g = Juego()
        g.llama(0x77D4)
        m = mapa(g)
        for f in range(19):
            self.assertEqual(m[f], filas[18 - f])
        for k in range(19, len(filas)):
            g.llama(0x787D)
            self.assertEqual(mapa(g)[0], filas[k], "fila %d" % k)
        g.llama(0x787D)
        self.assertEqual(mapa(g)[0], bytes([0x40] * 32))      # el 0xFF de la lista: en blanco

    def test_salida(self):
        g = Juego()
        g.llama(0x5485)                                       # entra_zona4
        g.mem[0xC0D2] = 0x18
        g.mem[0xC0D3], g.mem[0xC0D4] = 0x36, 0xBB
        g.mem[0xC069] = 5
        g.mem[0xC0DE] = 0
        g.mem[0xC006] = 0xF0
        for _ in range(24):
            g.llama(0x68E7)
        self.assertEqual(g.mem[0xC0D2], 0)
        self.assertEqual(mapa(g), [bytes(f) for f in F.salida_montada(ROM)])


class Textos(unittest.TestCase):
    def test_listas_de_textos(self):
        for a in (0x849F, 0x84C2, 0x858C, 0x85CA, 0x860D):
            g = Juego()
            g.vdp.vram[0x1800:0x1B00] = bytes([0x40]) * 0x300
            g.hl = a
            g.llama(0x73A6)
            for col, fila, t in F.textos(ROM, a):
                d = 0x1800 + fila * 32 + col
                self.assertEqual(bytes(g.vdp.vram[d:d + len(t)]), t)

    def test_lo_que_dicen(self):
        dice = [F.texto(t) for a in (0x858C, 0x85CA, 0x860D) for _c, _f, t in F.textos(ROM, a)]
        self.assertEqual(dice, ["  PUSH SPACE KEY", "(c)1986 SONY CORP.", "(c)1986 SEIBU KAIHATSU",
                                "SORRY!  I'M NOT", "REALLY A PRINCESS.", "TRY NEXT ROUND!",
                                "SORRY!", "RETURN TO EARTH!"])


class Enemigos(unittest.TestCase):
    def test_enemigos_de_las_salas(self):
        for n in range(10):
            g = Juego()
            g.mem[0xC06A] = n
            g.llama(0x768E)
            for k, e in enumerate(F.enemigos_sala(ROM, n)):
                self.assertEqual(tuple(g.mem[0xC013 + 16 * k:0xC017 + 16 * k]), e)


if __name__ == "__main__":
    unittest.main()
