"""Las musicas del motor (tools/musica.py) contra el PSG de openMSX.

tests/datos/psg_openmsx.txt es la salida de tools/omsx_psg.tcl (python tools/coteja_psg.py --omsx, Philips
VG-8020): el cartucho de verdad, en el titulo con el sonido encendido, pidiendo cada pieza con prepara_sonido y
suena. Cada pieza se toca aqui con el motor del cartucho y se compara vuelta a vuelta (14 registros).
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja_psg  # noqa: E402
import musica  # noqa: E402


class Musica(unittest.TestCase):
    def test_igual_que_openmsx(self):
        res = coteja_psg.coteja(os.path.join(RAIZ, "tests", "datos", "psg_openmsx.txt"))
        self.assertEqual(len(res), 10)
        for d, vistas, malas in res:
            largo = dict(coteja_psg.PLAN)[d]
            self.assertEqual(vistas, largo, hex(d))
            self.assertEqual(malas, [], hex(d))

    def test_las_piezas_publicadas_estan_cotejadas(self):
        cotejadas = {d for d, _ in coteja_psg.PLAN}
        for _n, d, *_ in musica.PIEZAS:
            self.assertIn(d, cotejadas)


if __name__ == "__main__":
    unittest.main()
