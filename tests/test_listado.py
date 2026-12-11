"""Lo que se afirma de la ROM, comprobado contra sus bytes.

Corre con la ROM delante y sin ella: cuando no esta, la imagen se rehace desde
las filas defb del listado, que si viaja con el repositorio. Sin la ROM solo
se comprueba lo que cae en datos.
"""

import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))

ROM = os.path.join(RAIZ, "wiz.rom")
ASM = os.path.join(RAIZ, "src", "wiz.asm")
NOTAS = os.path.join(RAIZ, "src", "wiz.notes")
ENTRADAS = os.path.join(RAIZ, "src", "wiz.entries")
ORG = 0x4000
TAM = 32768

FILA = re.compile(r"^\s+def(b|w)\s+([0-9a-fA-F,h ]+)\s*;\s*([0-9a-f]{4})")


def imagen_desde_el_listado():
    img = bytearray(TAM)
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = FILA.match(ln)
            if not m:
                continue
            ancho, cuerpo, dirr = m.group(1), m.group(2), int(m.group(3), 16)
            p = dirr - ORG
            for tok in cuerpo.split(","):
                tok = tok.strip().rstrip("h")
                if not tok:
                    continue
                v = int(tok, 16)
                if ancho == "b":
                    img[p] = v
                    p += 1
                else:
                    img[p] = v & 0xFF
                    img[p + 1] = v >> 8
                    p += 2
    return bytes(img)


_CACHE = []


def lee():
    if not _CACHE:
        if os.path.exists(ROM):
            _CACHE.append(open(ROM, "rb").read())
        else:
            _CACHE.append(imagen_desde_el_listado())
    return _CACHE[0]


def trozo(a, n):
    return lee()[a - ORG:a - ORG + n]


def palabra(a):
    t = trozo(a, 2)
    return t[0] | t[1] << 8


def con_rom():
    """Lo que solo esta en el codigo: se lee de la ROM (en la raiz; sin ella, de las filas del listado)."""
    return lambda f: f


class Cabecera(unittest.TestCase):
    def test_ab_e_init_en_0x4010(self):
        self.assertEqual(trozo(0x4000, 4), bytes([0x41, 0x42, 0x10, 0x40]))

    @con_rom()
    def test_h_timi_es_un_jp_a_0x4a9a(self):
        # ld a,0xC3 / ld hl,0x4A9A / ld (0xFDA0),hl / ld (0xFD9F),a
        self.assertEqual(trozo(0x4032, 11), bytes([0x3E, 0xC3, 0x21, 0x9A, 0x4A, 0x22, 0xA0, 0xFD, 0x32, 0x9F, 0xFD]))

    @con_rom()
    def test_escrituras_en_la_rom(self):
        # ld (0x401C),a / ld (0x6FEB),a / ld (0x40A3),a: escriben en el cartucho, no hacen nada
        self.assertEqual(trozo(0x4014, 3), bytes([0x32, 0x1C, 0x40]))
        self.assertEqual(trozo(0x6F51, 3), bytes([0x32, 0xEB, 0x6F]))
        self.assertEqual(trozo(0x7046, 3), bytes([0x32, 0xA3, 0x40]))


def texto(a, n):
    tr = {0x40: " ", 0x5D: "-", 0x5F: ".", 0x5E: "!", 0x5B: "'"}
    return "".join(tr.get(c, chr(c)) for c in trozo(a, n))


class Datos(unittest.TestCase):
    def test_textos(self):
        self.assertEqual(texto(0x84C5, 9), "GAME OVER")
        self.assertEqual(texto(0x862B, 6), "READY!")
        self.assertIn("SEIBU KAIHATSU", texto(0x858C, 0x3E))
        self.assertIn("SONY CORP.", texto(0x858C, 0x3E))
        self.assertIn("REALLY A PRINCESS.", texto(0x85CA, 0x3A))
        self.assertIn("RETURN TO EARTH!", texto(0x860D, 0x1D))
        self.assertIn("DRAGON DIED!", texto(0x8502, 0x21))

    def test_creditos(self):
        ptr = [palabra(0x6BA8 + 2 * i) for i in range(16)]
        self.assertEqual(ptr[0], 0x6BC8)
        n = trozo(ptr[0], 1)[0]
        self.assertEqual(texto(ptr[0] + 1, n), " WIZARD-WIZ HAS COME TO")

    def test_listas_de_tramos(self):
        # 3 rondas de 0xC1 bytes; cada una acaba en 0xFF y usa los tramos 0-8 (9 en 0xA2F6, 0x98 bytes)
        for k in range(3):
            lista = trozo(0x7A46 + k * 0xC1, 0xC1)
            self.assertEqual(lista[-1], 0xFF)
            self.assertLessEqual(max(lista[0:-1:2]), 8)
        self.assertEqual(0xA2F6 + 9 * 0x98, 0xA84E)

    def test_truco_de_la_palanca(self):
        self.assertEqual(list(trozo(0x81F1, 6)), [5, 5, 3, 1, 1, 7])

    def test_time_de_salida(self):
        self.assertEqual(list(trozo(0x8646, 5)), [0, 0, 0, 0, 1])

    def test_salas(self):
        self.assertEqual(0xAACE + 10 * 0x10A, 0xB532)
        self.assertEqual(0x7D81 + 10 * 16, 0x7E21)

    def test_musicas_de_las_zonas(self):
        self.assertEqual([palabra(0x873D + 2 * i) for i in range(6)],
                         [0x864D, 0x8749, 0x8B1D, 0x8B24, 0x8F8D, 0x8673])
        self.assertEqual(trozo(0x8749, 7), bytes([0xFF, 0x50, 0x87, 0x8B, 0x88, 0xE6, 0x89]))
        self.assertEqual(trozo(0x8B1D, 7), bytes([0xFF, 0x8B, 0x88, 0x8B, 0x88, 0x8B, 0x88]))


class LoMuerto(unittest.TestCase):
    def test_codigo_y_datos_sin_puntero(self):
        r = lee()
        for a in (0x4BA4, 0x7059, 0x718C, 0x8604, 0x8642, 0x8B2B, 0x963E):
            self.assertEqual(r.find(bytes([a & 0xFF, a >> 8])), -1, hex(a))
        # 0x3E 0x7A solo aparece a caballo de dos instrucciones: jr 0x59A2 (18 3E) / ld a,d (7A)
        self.assertEqual(r.find(bytes([0x3E, 0x7A])), 0x5963 - ORG)
        self.assertEqual(trozo(0x5962, 3), bytes([0x18, 0x3E, 0x7A]))
        self.assertEqual(r.find(bytes([0x3E, 0x7A]), 0x5964 - ORG), -1)


class ElListado(unittest.TestCase):
    def test_densidad_y_flojas(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        m = re.search(r"(\d+) instrucciones, (\d+) comentarios", salida)
        self.assertGreaterEqual(int(m.group(2)) * 100, 40 * int(m.group(1)))
        self.assertIn("---- 0 rutinas por debajo del 10 %", salida)

    def test_ningun_call_sin_nombre(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "sin_bautizar.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        self.assertTrue(salida.startswith("0 rutinas sin bautizar"), salida[:200])

    def test_cada_comentario_en_su_instruccion(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "valida_c.py"), ASM, NOTAS],
            capture_output=True, text=True, check=True).stdout
        self.assertIn("0 fuera de sitio, 0 repetidos", salida)


if __name__ == "__main__":
    unittest.main()
