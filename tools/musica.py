#!/usr/bin/env python3
"""Las musicas de Magical Kid Wiz, tocadas por el motor del propio cartucho (tools/motor_musica.py).

suena (0x6EC8, HL = la pieza) pide; toca_sonido (0x6DFF) es el motor de cada cuadro, que la interrupcion
(0x4ADC) llama una vez por cuadro. Antes, prepara_sonido (0x74B0) escribe los 14 registros del PSG (0x95C0) y
deja los tres canales callados (0x865B), como el arranque. 0xC09A (el sonido encendido) se pone a 0xFF: en la
demostracion el juego lo deja a 0 y no suena nada.

La pieza: un byte (0xFF musica, que vuelve a empezar; 0x00 efecto, que se acaba y devuelve el canal a la musica
que tenia) y la lista de cada uno de los tres canales. Cotejado con openMSX por tools/coteja_psg.py.

Uso: musica.py barrido 1 10 | registros N | mp3 N fichero | todas carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motor_musica as M  # noqa: E402

# (numero, direccion, fichero, es, en)
PIEZAS = [
    (1, 0x8749, "01_exterior.mp3", "El exterior (zona 0)", "Outside (zone 0)"),
    (2, 0x8B1D, "02_salas.mp3", "Las salas", "The rooms"),
    (3, 0x8B24, "03_zona3.mp3", "La zona 3", "Zone 3"),
    (4, 0x8F8D, "04_enemigo_grande.mp3", "El enemigo grande", "The big enemy"),
    (5, 0x8673, "05_jefe.mp3", "El jefe", "The boss"),
    (6, 0x8B4D, "06_ready.mp3", "READY", "READY"),
    (8, 0x8E59, "08_game_over.mp3", "GAME OVER", "GAME OVER"),
    (9, 0x8D2B, "09_final.mp3", "El final", "The ending"),
    (10, 0x86BD, "10_ronda_acabada.mp3", "Ronda acabada", "Round cleared"),
]
DIRECCION = {n: d for n, d, *_ in PIEZAS}
# 0x8E1F (al morir y al irse volando) no entra: es un efecto de 9 cuadros (8 notas que bajan en los tres canales a la vez).
# Las que se acaban (READY, GAME OVER y la ronda acabada) se cortan en el cuadro en que cierran el ultimo canal;
# despues el canal vuelve a la lista callada (0x8654: 0x80 cuadros sin sonido y vuelta).
FIN = {6: 271, 8: 77, 10: 513}

CFG = {
    "rom": "wiz.rom",
    "org": 0x4000,
    "frame": 0x6DFF,
    "pide": 0x6EC8,
    "regs_pide_de": {n: {"hl": d} for n, d, *_ in PIEZAS},
    "init": [(0x74B0, {})],
    "ram0": [(0xC09A, 0xFF)],
    "ram": (0xC09B, 0xC0CB),
    "hz": 60,
    "maquina": "Sony_HB-75P",
    "bucle": {n: (f, None) for n, f in FIN.items()},
    "piezas": [(n, f, es) for n, _d, f, es, _en in PIEZAS],
}

if __name__ == "__main__":
    sys.exit(M.main(CFG, sys.argv[1:]))
