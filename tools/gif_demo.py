#!/usr/bin/env python3
"""La demostracion del cartucho en GIF, JUGADA en nuestro emulador (tools/wiz_run.py: el Z80 en Python con el
cartucho entero; nada de openMSX). Sin tocar ninguna tecla el titulo cuenta 0x80 vueltas (0xC001) y la
partida empieza en demostracion (0xC000 = 1): Wiz anda solo a la derecha desde el cuadro 0x3C (demo_anda,
0x7227) y salta al azar (boton_de_salto, 0x7199), sin sonido (0xC09A = 0).

Una imagen cada 2 cuadros (30 por segundo), con sprites, a tamano real.

Uso: gif_demo.py salida.gif [cuadros]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import vdp  # noqa: E402
from wiz_run import Juego  # noqa: E402


def graba(salida, cuadros=1500):
    g = Juego()
    g.arranca()
    assert g.hasta_pc(0x404D, 100)                  # titulo_y_partida
    while not (g.mem[0xC000] == 1 and g.mem[0xC004]):
        g.un_cuadro()
        assert g.cuadro < 3000
    inicio = g.cuadro
    gif = vdp.Gif()
    for k in range(cuadros):
        g.un_cuadro()
        if k % 2 == 0:
            gif.pon(vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1), 2)
        if g.mem[0xC000] != 1:                       # la demostracion se acabo: vuelve al titulo
            break
    gif.guarda(salida)
    return inicio, g.cuadro - inicio, len(gif)


if __name__ == "__main__":
    print(graba(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 1500))
