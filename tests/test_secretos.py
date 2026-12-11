"""Los secretos de la web, comprobados haciendo correr las rutinas del cartucho (tools/wiz_run.py)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from wiz_run import Juego, pulsa  # noqa: E402


def vuelve(g, a):
    g.a = a
    g.pc = g._pop()


def bios(trig=None, stick=None, vdp=None):
    """Ganchos para GTTRIG (0x00D8), GTSTCK (0x00D5) y RDVDP (0x013E): trig/stick = {puerto: valor}."""
    gan = {}
    if trig is not None:
        gan[0x00D8] = lambda g: vuelve(g, trig.get(g.a, 0))
    if stick is not None:
        gan[0x00D5] = lambda g: vuelve(g, stick.get(g.a, 0))
    if vdp is not None:
        gan[0x013E] = lambda g: vuelve(g, vdp)
    return gan


class TrucoDeLaPalanca(unittest.TestCase):
    def test_seis_direcciones_encienden_la_m(self):
        g = Juego()
        for d in (5, 5, 3, 1, 1, 7):                     # abajo, abajo, derecha, arriba, arriba, izquierda
            g.llama(0x700A, bios(stick={1: d}))
            g.llama(0x700A, bios(stick={1: 0}))
        self.assertEqual(g.mem[0xC05B], 1)
        g.llama(0x7046)                                  # pinta_m
        self.assertEqual(g.vdp.vram[0x1801], 0x4D)       # la M en la fila 0, columna 1

    def test_una_direccion_mal_vuelve_a_empezar(self):
        g = Juego()
        for d in (5, 5, 3, 1, 3, 7):
            g.llama(0x700A, bios(stick={1: d}))
            g.llama(0x700A, bios(stick={1: 0}))
        self.assertEqual(g.mem[0xC05B], 0)

    def choque(self, m):
        """Wiz de pie y un enemigo de tipo 0 en el mismo sitio, con el VDP marcando choque de sprites."""
        g = Juego()
        g.mem[0xC05B] = m
        g.mem[0xC004:0xC007] = bytes([2, 0x60, 0x60])
        g.mem[0xC00C] = 3
        g.mem[0xC013:0xC017] = bytes([2, 0x70, 0x60, 0])   # cerca_wiz: Y de Wiz + 16
        g.llama(0x54E9, bios(vdp=0xA0))
        return g.mem[0xC004]

    def test_con_la_m_los_enemigos_no_le_hacen_nada(self):
        self.assertEqual(self.choque(0), 8)              # sin la M: estado 8, la muerte
        self.assertEqual(self.choque(1), 2)              # con la M: sigue de pie

    def test_con_la_m_el_boton_b_elige_la_ronda(self):
        g = Juego()
        g.mem[0xC05B] = 1
        vistas = []
        for _ in range(4):
            g.sp = 0xF380
            g.hasta(0x6FA8, 0x6FCA, bios(trig={3: 0xFF}))
            vistas.append((g.mem[0xC003], g.vdp.vram[0x1802]))
        self.assertEqual(vistas, [(1, 2), (2, 3), (0, 1), (1, 2)])


class Truco150(unittest.TestCase):
    def test_15_vidas_y_un_objeto_de_cada(self):
        g = Juego()
        g.arranca()
        g.cuadros(40)                                    # el titulo
        pulsa(g, ["espacio"])
        g.teclas[0] &= ~0x23 & 0xFF                      # 1, 5 y 0: fila 0, bits 1, 5 y 0
        marca = []
        g.vigila = lambda pc: marca.append(g.mem[0xC0D5]) if pc == 0x7335 else None
        assert g.hasta_pc(0x7328, 300) == 0x7328        # nueva_partida
        g.cuadros(2)
        self.assertEqual(marca[:1], [1])                 # 0x7335 lee C0D5 = 1 (luego la RAM se borra)
        self.assertEqual(g.mem[0xC00C], 15)
        base = [g.rom[0x82A4 - 0x4000 + k] for k in range(10)]
        self.assertEqual(list(g.mem[0xC08F:0xC097]), [b + 1 for b in base[:8]])

    def test_sin_el_truco_3_vidas(self):
        g = Juego()
        g.arranca()
        g.cuadros(40)
        pulsa(g, ["espacio"])
        assert g.hasta_pc(0x7328, 300) == 0x7328
        g.cuadros(2)
        self.assertEqual(g.mem[0xC00C], 3)


class Mando2(unittest.TestCase):
    """mando_2_de_prueba (0x4203), en cada cuadro de la partida (0x40F0): espacio o boton 1, el boton A de la
    palanca 2 (GTTRIG 2) y una direccion de la palanca 2 (GTSTCK 2)."""

    def mando(self, d, prepara=None):
        g = Juego()
        g.mem[0xC004:0xC007] = bytes([2, 0x60, 0x60])
        if prepara:
            prepara(g)
        g.llama(0x4203, bios(trig={0: 0xFF, 2: 0xFF}, stick={2: d}))
        return g

    def test_arriba_el_time_de_nuevo(self):
        g = self.mando(1, lambda g: g.mem.__setitem__(slice(0xC3E6, 0xC3EB), bytes(5)))
        self.assertEqual(list(g.mem[0xC3E6:0xC3EB]), [0, 0, 0, 0, 1])

    def test_derecha_un_objeto_de_cada(self):
        g = self.mando(3)
        self.assertEqual(list(g.mem[0xC08F:0xC097]), [1] * 8)

    def test_abajo_la_vida_extra(self):
        g = self.mando(5)
        self.assertEqual(g.mem[0xC14C], 1)

    def test_izquierda_la_muerte(self):
        g = self.mando(7)
        self.assertEqual(g.mem[0xC004], 8)

    def test_sin_el_boton_de_la_palanca_2_nada(self):
        g = Juego()
        g.mem[0xC004:0xC007] = bytes([2, 0x60, 0x60])
        g.llama(0x4203, bios(trig={0: 0xFF}, stick={2: 7}))
        self.assertEqual(g.mem[0xC004], 2)


class JefeSinColor(unittest.TestCase):
    """arranca_el_jefe (0x42E2): en la zona 2 la cara toma su color solo con el jefe 1 vencido (0xC077), y en la
    zona 4 solo con los dos (0xC077 y 0xC078); si no, el color 0."""

    def cara(self, zona, j1, j2):
        g = Juego()
        g.mem[0xC069], g.mem[0xC0F2] = zona, 1
        g.mem[0xC077], g.mem[0xC078] = j1, j2
        g.llama(0x42E2)
        return g.mem[0xC146], set(g.vdp.vram[0x2B00:0x2B00 + 0x1E0]) | set(g.vdp.vram[0x3300:0x3300 + 0x1E0])

    def test_colores(self):
        self.assertEqual(self.cara(1, 0, 0), (0xC0, {0xC0}))
        self.assertEqual(self.cara(2, 1, 0), (0x70, {0x70}))
        self.assertEqual(self.cara(2, 0, 0), (0x00, {0x00}))
        self.assertEqual(self.cara(4, 1, 1), (0xD0, {0xD0}))
        self.assertEqual(self.cara(4, 1, 0), (0x00, {0x00}))
        self.assertEqual(self.cara(4, 0, 1), (0x00, {0x00}))


if __name__ == "__main__":
    unittest.main()
