"""Las pantallas DIBUJADAS desde la ROM (tools/pantallas.py) contra la VRAM del cartucho ejecutado (tools/wiz_run.py)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import pantallas as P  # noqa: E402
from wiz_run import Juego  # noqa: E402


def foto_en(g, pc, tope=600):
    """La VRAM en el momento en que el PC pasa por `pc`."""
    foto = []
    antes = g.vigila

    def v(p):
        if p == pc and not foto:
            foto.append(bytes(g.vdp.vram))
    g.vigila = v
    try:
        for _ in range(tope):
            g.un_cuadro()
            if foto:
                return foto[0]
    finally:
        g.vigila = antes
    raise AssertionError("no paso por 0x%04X" % pc)


def distintos(a, b, desde, hasta):
    return [hex(d) for d in range(desde, hasta) if a[d] != b[d]]


class Pantallas(unittest.TestCase):
    def test_titulo(self):
        g = Juego()
        g.arranca()
        cart = foto_en(g, 0x6FA5)                      # tras la primera vuelta del titulo (colores y la M)
        nuestra = P.vram_titulo()
        for desde, hasta in ((0x0000, 0x1800), (0x1800, 0x1B00), (0x2000, 0x3800), (0x3800, 0x4000)):
            self.assertEqual(distintos(cart, nuestra, desde, hasta), [], hex(desde))
        self.assertEqual(bytes(g.vdp.regs[:8]), P.REGS)


def recorte(g):
    """La zona del mapa en la pantalla del cartucho: filas 2-20, columnas 2-29, sin sprites."""
    import vdp
    im = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1, con_sprites=False)
    return im.crop((16, 16, 240, 168))


def con_graficos():
    g = Juego()
    g.vdp.regs[:8] = P.REGS
    g.llama(0x726F)                                   # carga_graficos
    return g


class Mapas(unittest.TestCase):
    """Las imagenes de tools/mapas.py contra la pantalla que pintan las rutinas del cartucho, pixel a pixel."""

    def igual(self, g, nuestra, que):
        a, b = recorte(g).convert("RGB"), nuestra.convert("RGB")
        self.assertEqual(a.size, b.size)
        self.assertEqual(a.tobytes(), b.tobytes(), que)

    def jefe(self, g, zona):
        g.mem[0xC069] = zona
        g.mem[0xC0F1], g.mem[0xC0F2] = 0, 1
        g.mem[0xC077] = g.mem[0xC078] = 1               # los jefes anteriores vencidos (si no, color 0)
        g.llama(0x42E2)                                 # arranca_el_jefe
        g.llama(0x6DB4)                                 # pinta_jefe

    def test_las_salas(self):
        import mapas
        pat, col = mapas.F.tercio(mapas.ROM)
        for n in range(10):
            g = con_graficos()
            g.mem[0xC003] = 0
            g.llama(0x7354)
            g.mem[0xC06A], g.mem[0xC06C] = n, 1
            g.llama(0x7596)                             # pinta_sala, que acaba con pinta_mapa
            p2, c2 = bytearray(pat), bytearray(col)
            pp, cc = mapas.F.paredes(mapas.ROM, n)
            p2[0x610:0x628], c2[0x610:0x628] = pp, cc
            m = mapas.F.sala_montada(mapas.ROM, n)
            sobre = None
            if n == 9:
                self.jefe(g, 2)
                sobre = mapas.con_jefe(m, 0x70)
            self.igual(g, mapas.pinta(m, p2, c2, sobre), "sala %d" % n)

    def test_zonas_1_y_4_con_su_jefe(self):
        import mapas
        pat, col = mapas.F.tercio(mapas.ROM)
        for entra, zona, color, fn in ((0x5431, 1, 0xC0, mapas.F.zona1_montada), (0x5485, 4, 0xD0, mapas.F.zona4)):
            g = con_graficos()
            g.mem[0xC003] = 0
            g.llama(0x7354)
            g.llama(entra)
            g.llama(0x4813)                             # pinta_mapa
            self.jefe(g, zona)
            m = fn(mapas.ROM)
            self.igual(g, mapas.pinta(m, pat, col, mapas.con_jefe(m, color)), "zona %d" % zona)

    def test_exterior_al_empezar_cada_ronda(self):
        """empieza_ronda + entra_zona0: las columnas 2-29 del exterior en pantalla."""
        import mapas
        pat, col = mapas.F.tercio(mapas.ROM)
        for ronda in range(3):
            g = con_graficos()
            g.mem[0xC003] = ronda
            g.llama(0x7354)
            g.llama(0x752E)
            cols = mapas.F.exterior_montado(mapas.ROM, ronda)[0]
            filas = [bytes(c[f] for c in cols[:32]) for f in range(19)]
            self.igual(g, mapas.pinta(filas, pat, col), "ronda %d" % (ronda + 1))

    def test_salida(self):
        import mapas
        pat, col = mapas.F.tercio(mapas.ROM)
        g = con_graficos()
        g.llama(0x5485)
        g.mem[0xC0D2], g.mem[0xC0D3], g.mem[0xC0D4] = 0x18, 0x36, 0xBB
        g.mem[0xC069], g.mem[0xC0DE], g.mem[0xC006] = 5, 0, 0xF0
        for _ in range(24):
            g.llama(0x68E7)
        g.llama(0x4813)
        p2, c2 = bytearray(pat), bytearray(col)
        p2[0x180:0x1E0] = mapas.F._r(mapas.ROM, 0xBF2E, 0x60)
        c2[0x180:0x1E0] = mapas.F._r(mapas.ROM, 0xBF8E, 0x60)
        self.igual(g, mapas.pinta(mapas.F.salida_montada(mapas.ROM), p2, c2), "salida")


if __name__ == "__main__":
    unittest.main()
