#!/usr/bin/env python3
"""Las pantallas y los mapas, DIBUJADOS desde la ROM con los formatos de tools/wiz_formatos.py: aqui no corre
el Z80. Se monta la VRAM (patrones, colores y nombres) con los pasos del cartucho y se pinta con tools/vdp.py.
tests/test_pantallas.py coteja cada VRAM con la que deja el cartucho ejecutado (tools/wiz_run.py).

  REGS        los registros del VDP: INIGRP (SCREEN 2) y luego R1 = 0xE2 (sprites de 16x16) y R7 = 1 (borde
              negro), 0x725A prepara_pantalla.
  vram_juego  la VRAM de la partida: carga_graficos (0x726F) y carga_sprites (0x72B3).
  vram_titulo prepara_titulo (0x6F49): la pantalla en blanco; pinta_titulo (0x6B05): los 0x230 bytes de 0xBCFE
              en los caracteres 0x60-0xA5 de los tres tercios, con los colores por filas de 0x8523 (una pareja
              tope, color; el tope cuenta caracteres de 8 bytes); los textos de 0x858C, el nombre de 0x852D
              (5 filas de 18) en la columna 6 fila 5, y la primera vuelta del bucle del titulo (0x6F7A): el
              color 0x8589[0] en los 0xB8 bytes de 0x2300 y 0x2B00 y la M (0x7046: un espacio sin el truco).
  casillas    una rejilla de casillas (filas de codigos) pintada con los patrones y colores de un tercio:
              los mapas de la web, a 8 puntos por casilla.

Uso: pantallas.py <carpeta>   (titulo.png y titulo_x2.png)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import vdp  # noqa: E402
import wiz_formatos as F  # noqa: E402

ROM = open(os.path.join(os.path.dirname(AQUI), "wiz.rom"), "rb").read()
REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x01])


def vram_juego(rom=ROM):
    v = bytearray(0x4000)
    pat, col = F.tercio(rom)
    for t in range(3):
        v[t * 0x800:t * 0x800 + 0x800] = pat
        v[0x2000 + t * 0x800:0x2800 + t * 0x800] = col
    v[0x3800:0x4000] = F.sprites_vram(rom)
    v[0x1800:0x1B00] = bytes([F.VACIA]) * 0x300
    for s in range(32):
        v[0x1B00 + s * 4] = 0xD1
    return v


def pon_texto(v, col, fila, t):
    d = 0x1800 + fila * 32 + col
    v[d:d + len(t)] = t


def vram_titulo(rom=ROM):
    v = vram_juego(rom)
    pat = F._r(rom, 0xBCFE, 0x230)
    tabla = F._r(rom, 0x8523, 10)
    for t in range(3):
        a = 0x300 + t * 0x800
        v[a:a + 0x230] = pat
        cuenta, ix = 0, 0
        c = 0x30                                   # el byte bajo de BC, que baja desde 0x230
        for k in range(0x230):
            if c & 7 == 0:
                cuenta += 1
            if cuenta >= tabla[ix]:
                ix += 2
            v[0x2000 + a + k] = tabla[ix + 1]
            c = (c - 1) & 0xFF
    for col, fila, t in F.textos(rom, 0x858C):
        pon_texto(v, col, fila, t)
    bloque = F._r(rom, 0x852D, 2 + 5 * 18)
    filas, ancho = bloque[0], bloque[1]
    for f in range(filas):
        pon_texto(v, 6, 5 + f, bloque[2 + f * ancho:2 + (f + 1) * ancho])
    color = F._r(rom, 0x8589)[0]
    for a in (0x2300, 0x2B00):
        v[a:a + 0xB8] = bytes([color]) * 0xB8
    pon_texto(v, 1, 2, bytes([F.VACIA]))
    return v


def imagen(v, escala=1):
    return vdp.imagen(bytes(v), REGS, escala=escala)


def casillas(filas, pat, col, fondo=1, sobre=None):
    """Una imagen de len(filas[0]) x len(filas) casillas. sobre: {codigo: (8 bytes de patron, 8 de color)}."""
    from PIL import Image
    alto, ancho = len(filas), len(filas[0])
    im = Image.new("P", (ancho * 8, alto * 8))
    pal = []
    for c in vdp.PALETA:
        pal += list(c)
    im.putpalette(pal + [0] * (768 - len(pal)))
    px = bytearray(ancho * 8 * alto * 8)
    cache = {}
    for f, fila in enumerate(filas):
        for c, n in enumerate(fila):
            if n not in cache:
                p, k = (sobre or {}).get(n, (pat[n * 8:n * 8 + 8], col[n * 8:n * 8 + 8]))
                blq = []
                for y in range(8):
                    tinta, tras = k[y] >> 4, k[y] & 15
                    blq.append(bytes((tinta if p[y] & (0x80 >> b) else tras) or fondo for b in range(8)))
                cache[n] = blq
            for y, linea in enumerate(cache[n]):
                o = (f * 8 + y) * ancho * 8 + c * 8
                px[o:o + 8] = linea
    im.putdata(px)
    return im


def guarda(im, carpeta, nombre, escala=2):
    """La real (1:1) y la ampliada para la pagina."""
    from PIL import Image
    im.save(os.path.join(carpeta, nombre + ".png"))
    if escala > 1:
        im.resize((im.width * escala, im.height * escala), Image.NEAREST).save(
            os.path.join(carpeta, "%s_x%d.png" % (nombre, escala)))


def objetos(rom=ROM):
    """Los diez objetos del marcador (del 0 al 9) uno junto a otro, como los pone pinta_objetos, y el hueco."""
    bloques, hueco = F.objetos(rom)
    filas = [[], []]
    for b in bloques[:10] + [[[F.VACIA] * 2] * 2, hueco]:
        for f in range(2):
            filas[f] += b[f]
    pat, col = F.tercio(rom)
    return casillas(filas, pat, col)


if __name__ == "__main__":
    carpeta = sys.argv[1]
    os.makedirs(carpeta, exist_ok=True)
    guarda(imagen(vram_titulo()), carpeta, "titulo")
    guarda(objetos(), carpeta, "objetos", escala=3)
