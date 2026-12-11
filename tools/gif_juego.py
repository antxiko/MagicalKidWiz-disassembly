#!/usr/bin/env python3
"""Escenas de la partida en GIF, JUGADAS por el cartucho en nuestro emulador (tools/wiz_run.py; nada de openMSX).

Cada escena empieza una partida de verdad desde el titulo y, cuando el cartucho llega a `empieza_vida` (0x4065),
que entra en la zona guardada en la RAM, se le escribe la zona, la ronda, la sala o el tramo del exterior. A partir
de ahi todo lo hace el cartucho: la entrada, el READY, los enemigos que nacen, el dragon y sus bolas. Con la M del
truco puesta (0xC05B = 1) los enemigos no matan a Wiz, para que la escena no se corte.

El tipo de enemigo que nace lo elige `tipo_de_enemigo` (0x6494): en el exterior, los bits 0-2 del tramo que entra
por la derecha (el byte siguiente al puntero 0xC3D9); en la torre, el de la lista de alturas; en las demas zonas,
el numero de la zona.

Una imagen cada 2 cuadros, a tamano real, desde que acaba el READY.

Uso: gif_juego.py <carpeta>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import vdp  # noqa: E402
import wiz_formatos as W  # noqa: E402
from wiz_run import Juego, pulsa  # noqa: E402

LISTA = 0xC3ED        # la lista de tramos del exterior de la ronda en RAM


def _pon16(g, a, v):
    g.mem[a], g.mem[a + 1] = v & 0xFF, v >> 8


def _rd16(g, a):
    return g.mem[a] | g.mem[a + 1] << 8


def empieza(ronda, prepara):
    """Una partida desde el titulo; en empieza_vida (0x4065), la M, la ronda y lo que escriba `prepara`."""
    g = Juego()
    g.arranca()
    g.cuadros(40)
    pulsa(g, ["espacio"])
    hecho = []

    def v(pc):
        if pc == 0x4065 and not hecho:
            hecho.append(1)
            g.mem[0xC05B] = 1
            g.mem[0xC003] = ronda
            a = 0x7A46 + ronda * 0xC1 - 0x4000       # la lista de la ronda, como la copia 0x73B2 al empezarla
            g.mem[LISTA:LISTA + 0xC1] = g.rom[a:a + 0xC1]
            prepara(g)
    g.vigila = v
    while not hecho:
        g.un_cuadro()
        assert g.cuadro < 2000
    g.vigila = None
    pulsa(g, [])
    while not _rd16(g, 0xC15E):          # entra_en_escena pone el READY (0xC15E)...
        g.un_cuadro()
    while _rd16(g, 0xC15E):              # ...y se espera a que acabe
        g.un_cuadro()
    return g


def exterior(tramo):
    """El exterior con el tramo `tramo` como el que entra por la derecha (entra_zona0, 0x752E, pone el
    puntero 4 tramos atras del guardado y luego mete las 28 columnas de la pantalla)."""
    def prepara(g):
        g.mem[0xC069] = 0
        _pon16(g, 0xC3D9, LISTA + 2 * tramo)
        _pon16(g, 0xC3DC, tramo)
    return prepara


def zona(z, sala=0, puerta=1, vencidos=(0, 0)):
    def prepara(g):
        g.mem[0xC069] = z
        g.mem[0xC06A] = sala
        g.mem[0xC06C] = puerta
        g.mem[0xC077], g.mem[0xC078] = vencidos
    return prepara


def tramo_que_entra(g):
    """byte_del_tramo lee el byte siguiente al puntero 0xC3D9: los bits del tramo al que apunta."""
    return (_rd16(g, 0xC3D9) - LISTA) // 2


def graba(g, salida, cuadros, cada=2, teclas=()):
    gif = vdp.Gif()
    vistos = set()
    for k in range(cuadros):
        if teclas:
            pulsa(g, teclas(k))
        g.un_cuadro()
        vistos.update(g.mem[0xC016 + 16 * i] for i in range(4) if g.mem[0xC013 + 16 * i])
        if k % cada == 0:
            gif.pon(vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1), cada)
    gif.guarda(salida)
    return vistos, len(gif)


def primer_tramo(rom, ronda, tipo, bit=None):
    """El primer tramo de la ronda con ese tipo de enemigo y otro igual detras, sin el enemigo grande (o con ese bit)."""
    t = W.tramos_ronda(rom, ronda)
    for i in range(1, len(t) - 1):
        if bit is not None:
            if t[i][1] & bit:
                return i
        elif all(t[j][1] & 7 == tipo and not t[j][1] & 0x10 for j in (i, i + 1)):   # sin enemigo grande (0xC0F0)
            return i
    return None


def escenas(rom):
    """(nombre, ronda, prepara, cuadros): una por cosa distinta."""
    out = []
    for tipo in range(7):
        for ronda in range(3):
            i = primer_tramo(rom, ronda, tipo)
            if i is not None:
                out.append(("enemigo_%d" % tipo, ronda, exterior(i), 900))
                break
    out.append(("enemigo_7", 1, zona(3), 900))       # la torre de la ronda 2: en la 1 solo nacen pasada la altura 0x50
    i = primer_tramo(rom, 0, None, bit=0x10)
    out.append(("enemigo_grande", 0, exterior(i), 900))
    out.append(("dragon_1", 0, zona(1), 900))
    out.append(("dragon_2", 0, zona(2, sala=9, puerta=0x2C, vencidos=(1, 0)), 900))
    out.append(("dragon_3", 0, zona(4, vencidos=(1, 1)), 900))
    return out


if __name__ == "__main__":
    carpeta = sys.argv[1]
    solo = sys.argv[2:]
    os.makedirs(carpeta, exist_ok=True)
    with open(os.path.join(os.path.dirname(AQUI), "wiz.rom"), "rb") as f:
        rom = f.read()
    for nombre, ronda, prepara, cuadros in escenas(rom):
        if solo and nombre not in solo:
            continue
        g = empieza(ronda, prepara)
        tramo = tramo_que_entra(g) if g.mem[0xC069] == 0 else None
        vistos, n = graba(g, os.path.join(carpeta, nombre + ".gif"), cuadros)
        print(nombre, "ronda", ronda + 1, "zona", g.mem[0xC069], "tramo", tramo, "tipos vistos", sorted(vistos), "imagenes", n)
