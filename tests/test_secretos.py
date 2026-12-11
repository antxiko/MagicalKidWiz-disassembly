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


def puntos(g):
    """Los puntos de la pantalla: las cifras 0xC063 (decenas) a 0xC068, y el 0 de las unidades."""
    return int("".join(str(x) for x in reversed(g.mem[0xC063:0xC069]))) * 10


def sin_esperas(g):
    g.pc = g._pop()


CALLADO = {0x7A34: sin_esperas, 0x7A2C: sin_esperas, 0x6EC8: sin_esperas}     # espera, espera_larga, suena


class Puntos(unittest.TestCase):
    def test_cada_tipo_de_enemigo(self):
        """puntos_del_enemigo (0x5B51) con la tabla 0x8282: (centenas, decenas) por tipo."""
        vistos = []
        for t in range(8):
            g = Juego()
            g.mem[0xC14B] = 1
            g.mem[0xC200:0xC204] = bytes([2, 0x50, 0x50, t])
            g.iy = 0xC200
            g.llama(0x5B51)
            vistos.append(puntos(g))
        self.assertEqual(vistos, [100, 100, 300, 120, 150, 100, 200, 200])

    def test_cada_premio(self):
        """puntos_del_premio (0x56DC) con la tabla 0x7D49: (millares, centenas) por premio."""
        vistos = []
        for t in range(8):
            g = Juego()
            g.a = t
            g.llama(0x56DC)
            vistos.append(puntos(g))
        self.assertEqual(vistos, [100, 300, 500, 100, 100, 100, 100, 100])

    def octavo(self, centenas):
        """El octavo enemigo (de tipo 0, 100 puntos) con la cifra de las centenas de los puntos en `centenas`."""
        g = Juego()
        g.mem[0xC069], g.mem[0xC14B], g.mem[0xC14C], g.mem[0xC064] = 0, 7, 0, centenas
        g.mem[0xC200:0xC204] = bytes([2, 0x50, 0x50, 0])
        g.iy = 0xC200
        g.llama(0x5B51)
        return g.mem[0xC14C]

    def test_la_vida_del_octavo_solo_con_las_centenas_a_cero(self):
        self.assertEqual(self.octavo(9), 1)              # 900 + 100: las centenas pasan a 0 y cae la vida
        for c in range(9):
            self.assertEqual(self.octavo(c), 0, c)       # en los otros nueve casos, nada

    def test_el_dragon_da_5000(self):
        """bonus_del_dragon (0x6CC0): DRAGON DIED! y 500 sumas de 10 puntos, sin mirar el TIME."""
        for time in (0, 9):
            g = Juego()
            g.mem[0xC3E6:0xC3EB] = bytes([time] * 5)       # 0xC3E6: el TIME, 5 cifras
            g.llama(0x6CC0, dict(CALLADO))
            self.assertEqual(puntos(g), 5000)


class VidaDelObjeto9(unittest.TestCase):
    """usa_objeto9 (0x5126): en la zona 1, con la Y de Wiz a 0xFF y el jefe vivo, salta a 0x5B86 y cae la vida."""
    def vida(self, zona, y, jefe):
        g = Juego()
        g.mem[0xC069], g.mem[0xC0F3], g.mem[0xC14C] = zona, jefe, 0
        g.mem[0xC004:0xC007] = bytes([2, y, 0x60])
        g.ix = 0xC004
        g.llama(0x5126)
        return g.mem[0xC14C]

    def test_solo_con_la_y_0xff(self):
        self.assertEqual(self.vida(1, 0xFF, 2), 1)
        self.assertEqual(self.vida(1, 0x60, 2), 0)
        self.assertEqual(self.vida(1, 0xFF, 0), 0)
        self.assertEqual(self.vida(2, 0xFF, 2), 0)


class Maldiciones(unittest.TestCase):
    """La bala enemiga (0xC16B) contra Wiz (0x554C): el tipo 0 mata y los tipos 1-3 dejan un mal y un color."""
    def bala(self, tipo):
        g = Juego()
        g.mem[0xC004:0xC007] = bytes([2, 0x60, 0x60])
        g.mem[0xC00C], g.mem[0xC083] = 3, 0xFF
        g.mem[0xC16B:0xC170] = bytes([1, 0x70, 0x60, 0, tipo])
        g.llama(0x54E9, bios(vdp=0xA0))
        return g.mem[0xC004], g.mem[0xC151], g.mem[0xC14F], g.mem[0xC083], g.mem[0xC152]

    def test_cada_tipo(self):
        self.assertEqual(self.bala(0)[0], 8)                     # la muerte
        self.assertEqual(self.bala(1)[1:], (1, 0, 0xFF, 0x04))   # sin objetos, cuerpo azul oscuro
        self.assertEqual(self.bala(2)[1:], (0, 1, 0xFF, 0x07))   # sin salto, cuerpo azul claro
        self.assertEqual(self.bala(3)[1:], (0, 0, 1, 0x0D))      # paso lento, cuerpo magenta


class SegundaVuelta(unittest.TestCase):
    """0xC061 cambia de 0 a 1 en cada final de la partida (0x6AF8) y solo se pone a 0 al encender (0x4049); con 1,
    mueve_enemigos (0x6073) sale antes de mover, y de hacer nacer, a los cuatro enemigos."""
    def enemigos(self, c061):
        g = Juego()
        g.arranca()
        g.cuadros(40)
        pulsa(g, ["espacio"])
        assert g.hasta_pc(0x7328, 300) == 0x7328
        pulsa(g, [])
        g.mem[0xC061] = c061
        vistos = set()
        g.cuadros(600, lambda g: vistos.update(g.mem[0xC013 + 16 * k] for k in range(4)))   # el primero, hacia el 423
        return vistos - {0}

    def test_sin_enemigos_tras_acabar(self):
        self.assertTrue(self.enemigos(0))                # algun enemigo en algun cuadro
        self.assertEqual(self.enemigos(1), set())        # ninguno en ninguno


if __name__ == "__main__":
    unittest.main()
