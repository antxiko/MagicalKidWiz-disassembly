#!/usr/bin/env python3
"""Los mapas de la web, DIBUJADOS desde la ROM (tools/wiz_formatos.py y tools/pantallas.py), a 8 puntos por
casilla. tests/test_formatos.py coteja cada rejilla con la que monta el cartucho ejecutado, y
tests/test_pantallas.py las imagenes con la pantalla que pintan sus rutinas, pixel a pixel.

  exterior   la zona 0 de cada ronda: las 768 columnas de sus 96 tramos (exterior_montado). Los bloques y los
             cofres van en la fila que el cartucho elige al azar: aqui, la de arriba de las dos (bloques en
             la fila 4, cofres en la 7). Entera (6144 x 152) y en 6 tiras de 128 columnas.
  salas      las 10 salas montadas como pinta_sala (dibujo, cofre, plataforma, puertas de la ronda 1), con
             las paredes de su grupo (0xC2-0xC4); la sala 9 con el jefe de la zona 2.
  zona1/4    los dibujos de 0xB9CC (con la puerta de la sala 0x0A) y 0xB8A2, con su jefe.
  salida     la zona 4 cuando acaban de entrar las 24 columnas de 0xBB36 (salida_montada).
  zona3      las 200 filas de la subida, de arriba abajo como se ve, con cada plataforma de 0x7CBC en su
             fila de entrada y su columna de salida (cuatro 0xA1).
Se ve lo que sale en la pantalla: las columnas 2-29 del mapa (28 casillas).

El jefe: pinta_jefe (0x6DB4) pone el bloque de 6 x 6 de 0x8337 en la fila 0x0E, columna 0x13 de la pantalla
(fila 12 del mapa); arranca_el_jefe (0x42E2) carga los patrones de su cara (0x9946) en los caracteres 0x60-0x9B
de los tercios 2 y 3 con el color de la zona (0x8266): zona 1 0xC0, zona 2 0x70, zona 4 0xD0.

Uso: mapas.py <carpeta>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import pantallas as P  # noqa: E402
import wiz_formatos as F  # noqa: E402

ROM = P.ROM


def visible(m):
    return [bytes(f[2:30]) for f in m]


def con_jefe(m, color):
    """El jefe (primer dibujo de 0x8337) sobre el mapa, y las casillas de su cara."""
    blq = F._r(ROM, 0x8337, 2 + 36)
    filas, ancho = blq[0], blq[1]
    for f in range(filas):
        for c in range(ancho):
            m[12 + f][0x13 + c] = blq[2 + f * ancho + c]
    cara = F._r(ROM, 0x9946, 0x1E0)
    sobre = {0x60 + k: (cara[k * 8:k * 8 + 8], bytes([color]) * 8) for k in range(60)}
    return sobre


def pinta(m, pat, col, sobre=None):
    return P.casillas(visible(m), pat, col, sobre=sobre)


def exterior(carpeta, pat, col):
    for ronda in range(3):
        cols, _b, _c = F.exterior_montado(ROM, ronda)
        filas = [bytes(c[f] for c in cols) for f in range(19)]
        im = P.casillas(filas, pat, col)
        P.guarda(im, carpeta, "exterior_ronda%d" % (ronda + 1), escala=1)
        for k in range(6):
            P.guarda(im.crop((k * 1024, 0, (k + 1) * 1024, 152)), carpeta,
                     "exterior_ronda%d_%d" % (ronda + 1, k + 1), escala=1)


def salas(carpeta, pat, col):
    for n in range(10):
        p2, c2 = bytearray(pat), bytearray(col)
        pp, cc = F.paredes(ROM, n)
        p2[0x610:0x628], c2[0x610:0x628] = pp, cc
        m = F.sala_montada(ROM, n)
        sobre = con_jefe(m, 0x70) if n == 9 else None
        P.guarda(pinta(m, p2, c2, sobre), carpeta, "sala_%d" % n)


def zonas(carpeta, pat, col):
    m = F.zona1_montada(ROM)
    P.guarda(pinta(m, pat, col, con_jefe(m, 0xC0)), carpeta, "zona1")
    m = F.zona4(ROM)
    P.guarda(pinta(m, pat, col, con_jefe(m, 0xD0)), carpeta, "zona4")
    p2, c2 = bytearray(pat), bytearray(col)          # copia_salida: 0xBF2E/0xBF8E en los caracteres 0x30-0x3B
    p2[0x180:0x1E0] = F._r(ROM, 0xBF2E, 0x60)
    c2[0x180:0x1E0] = F._r(ROM, 0xBF8E, 0x60)
    P.guarda(pinta(F.salida_montada(ROM), p2, c2), carpeta, "salida")
    filas = [bytearray(f) for f in F.zona3_filas(ROM)]
    for altura, _est, _f, c, _a, _b in F.plataformas_zona3(ROM):
        filas[altura - 1][c:c + 4] = bytes([0xA1]) * 4
    filas = filas[::-1]
    P.guarda(pinta(filas, pat, col), carpeta, "zona3", escala=1)


if __name__ == "__main__":
    carpeta = sys.argv[1]
    os.makedirs(carpeta, exist_ok=True)
    pat, col = F.tercio(ROM)
    exterior(carpeta, pat, col)
    salas(carpeta, pat, col)
    zonas(carpeta, pat, col)
