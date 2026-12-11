#!/usr/bin/env python3
"""Los dibujos de sprite de la ROM y quien pone cada uno en pantalla, DIBUJADOS desde la ROM.

Los sprites son de 16 x 16: el byte de dibujo del SAT es el patron (multiplo de 4), y el dibujo esta en la casilla
patron / 4 de 0x3800. carga_sprites (0x72B3) deja: 0x9000 en las casillas 0-31, los 18 primeros vueltos en las
32-49 (por eso "dibujo | 0x80" es el mismo mirando al otro lado) y 0x9400 en las 50-63. Luego se cambian segun la
escena (carga_sprites_pedidos, 0x4347, y otras): ver CARGAS.

TABLA: (direccion del dibujo en la ROM, casilla de la VRAM, color, quien es, quien en, [(byte, valor)]): cada
(byte, valor) es el sitio del codigo o de una tabla donde se elige ese dibujo (el operando de un ld a,n, un
add a,n o una entrada de tabla). tests/test_sprites.py comprueba que en la ROM esos bytes valen eso.

Uso: sprites.py <carpeta>   (sprites.png y sprites_x3.png)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import pantallas as P  # noqa: E402
import vdp  # noqa: E402

ROM = P.ROM

CARGAS = [
    (0x72B3, "carga_sprites", "0x9000 -> 0-31, espejos -> 32-49, 0x9400 -> 50-63", "0x9000 -> 0-31, mirrors -> 32-49, 0x9400 -> 50-63"),
    (0x523D, "usa_objeto5", "0xA84E (8) -> 0-7: Wiz invencible", "0xA84E (8) -> 0-7: invincible Wiz"),
    (0x4375, "carga_sprites_pedidos", "0x9000 (8) -> 0-7 y espejos: Wiz otra vez", "0x9000 (8) -> 0-7 and mirrors: Wiz again"),
    (0x45A2, "pide_enemigo_grande", "0xA94E (4) -> 18-21 y espejos", "0xA94E (4) -> 18-21 and mirrors"),
    (0x4352, "carga_sprites_pedidos", "0x9240 -> 18-21 y 0x9400 -> 50-53: lo de antes", "0x9240 -> 18-21 and 0x9400 -> 50-53: back as before"),
    (0x43CF, "carga_sprites_pedidos", "zona 3: 0xB862 -> 10-11 y 0xB9AC -> 13, con espejos", "zone 3: 0xB862 -> 10-11 and 0xB9AC -> 13, with mirrors"),
    (0x439A, "carga_sprites_pedidos", "fuera de la zona 3: 0x9140 -> 10-11 y 0x91A0 -> 13", "outside zone 3: 0x9140 -> 10-11 and 0x91A0 -> 13"),
    (0x4BC8, "pinta_premio", "0xA9CE + premio x 32 -> 58", "0xA9CE + prize x 32 -> 58"),
]

W = "pinta_wiz (0x6647)"
E = "pinta_enemigo (0x6546)"
TABLA = [
    (0x9000, 0, 0x0B, "el sombrero de Wiz de pie y andando, paso 1 (" + W + ")", "Wiz's hat standing and walking, step 1 (" + W + ")", [(0x669B, 0x00)]),
    (0x9020, 1, None, "su cuerpo (dibujo + 4, 15 puntos mas abajo, color 0xC152)", "his body (drawing + 4, 15 pixels lower, colour 0xC152)", [(0x66E0, 0x04)]),
    (0x9040, 2, 0x0B, "el sombrero de Wiz andando, paso 2", "Wiz's hat walking, step 2", [(0x669F, 0x08)]),
    (0x9060, 3, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x9080, 4, 0x0B, "el sombrero de Wiz saltando, al principio (cuenta < 0x0A)", "Wiz's hat jumping, at the start (count < 0x0A)", [(0x66C4, 0x10)]),
    (0x90A0, 5, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x90C0, 6, 0x0B, "el sombrero de Wiz saltando (cuenta 0x0A-0x1D) y cayendo", "Wiz's hat jumping (count 0x0A-0x1D) and falling", [(0x66AD, 0x18), (0x66C0, 0x18)]),
    (0x90E0, 7, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x9100, 8, 0x0B, "el sombrero de Wiz al final del salto (cuenta >= 0x1E)", "Wiz's hat at the end of the jump (count >= 0x1E)", [(0x66BC, 0x20)]),
    (0x9120, 9, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x9140, 10, None, "enemigos de tipo 0, 1 y 7 andando, paso 1, y los de tipo 0 y 1 cayendo (" + E + ")", "enemy types 0, 1 and 7 walking, step 1, and types 0 and 1 falling (" + E + ")", [(0x65CB, 0x28), (0x8273, 0x28)]),
    (0x9160, 11, None, "los mismos, paso 2", "the same, step 2", [(0x65CF, 0x04)]),
    (0x9180, 12, 0x04, "el disparo del objeto 1 (pinta_disparo, 0x4615)", "item 1's shot (pinta_disparo, 0x4615)", [(0x4650, 0x30)]),
    (0x91A0, 13, None, "un enemigo muerto (tabla 0x826B, tipos 0-4 y 7)", "a dead enemy (table 0x826B, types 0-4 and 7)", [(0x826B, 0x34)]),
    (0x91C0, 14, 0x0D, "el enemigo atrapado junto a Wiz (pinta_atrapado, 0x6741); los enemigos subiendo (estados 4-5, salvo el tipo 3) y el de tipo 4 cayendo", "the enemy caught next to Wiz (pinta_atrapado, 0x6741); enemies going up (states 4-5, except type 3) and type 4 falling", [(0x674C, 0x38), (0x6612, 0x38), (0x8277, 0x38)]),
    (0x91E0, 15, 0x07, "el objeto 5 que sigue a los enemigos (pinta_objeto5, 0x442B)", "item 5 chasing the enemies (pinta_objeto5, 0x442B)", [(0x444B, 0x3C)]),
    (0x9200, 16, None, "enemigo de tipo 2 andando, paso 1, y cayendo; cualquier enemigo saltando (estados 8-9)", "enemy type 2 walking, step 1, and falling; any enemy jumping (states 8-9)", [(0x6589, 0x40), (0x8275, 0x40), (0x6624, 0x40)]),
    (0x9220, 17, None, "el mismo, paso 2", "the same, step 2", [(0x65CF, 0x04)]),
    (0x9240, 18, 0x0E, "el objeto que cruza, izquierda (pinta_objeto_que_cruza, 0x5D84)", "the crossing item, left (pinta_objeto_que_cruza, 0x5D84)", [(0x5D93, 0x48)]),
    (0x9260, 19, 0x0E, "el objeto que cruza, derecha", "the crossing item, right", [(0x5DA8, 0x4C)]),
    (0x9280, 20, None, "enemigo de tipo 6 (sube y baja con la tabla 0x821E)", "enemy type 6 (moves up and down with table 0x821E)", [(0x65BD, 0x50)]),
    (0x92A0, 21, None, "el mismo, el otro dibujo", "the same, the other drawing", [(0x65C2, 0x04)]),
    (0x92C0, 22, None, "enemigo de tipo 3 andando y cayendo", "enemy type 3 walking and falling", [(0x657B, 0x58), (0x8276, 0x58)]),
    (0x92E0, 23, None, "enemigo de tipo 3 subiendo (estados 4-5)", "enemy type 3 going up (states 4-5)", [(0x660E, 0x5C)]),
    (0x9300, 24, 0x08, "el cursor del objeto elegido (pinta_cursor_objeto, 0x450A)", "the chosen-item cursor (pinta_cursor_objeto, 0x450A)", [(0x4526, 0x60)]),
    (0x9320, 25, 0x0B, "las vidas (pinta_vidas, 0x715A) y la vida extra que cae (0x42C1)", "the lives (pinta_vidas, 0x715A) and the falling extra life (0x42C1)", [(0x717C, 0x64), (0x42D0, 0x64)]),
    (0x9340, 26, 0x0B, "el sombrero de Wiz muerto, cuenta >= 0x10", "dead Wiz's hat, count >= 0x10", [(0x6705, 0x68)]),
    (0x9360, 27, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x9380, 28, 0x0B, "el sombrero de Wiz muerto, cuenta 0x0A-0x0F y al final", "dead Wiz's hat, count 0x0A-0x0F and at the end", [(0x6701, 0x70), (0x6709, 0x70)]),
    (0x93A0, 29, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x93C0, 30, 0x0B, "el sombrero de Wiz muerto, cuenta 1-9", "dead Wiz's hat, count 1-9", [(0x66FD, 0x78)]),
    (0x93E0, 31, None, "su cuerpo", "his body", [(0x66E0, 0x04)]),
    (0x9400, 50, None, "enemigo de tipo 5, dibujos 1-4 (tabla 0x8279)", "enemy type 5, drawings 1-4 (table 0x8279)", [(0x8279, 0xC8)]),
    (0x9420, 51, None, "", "", [(0x827A, 0xCC)]),
    (0x9440, 52, None, "", "", [(0x827B, 0xD0)]),
    (0x9460, 53, None, "", "", [(0x827C, 0xD4)]),
    (0x9480, 54, 0x0A, "la bola del jefe (pinta_bola_jefe, 0x6DA3) y el objeto 5 en estado 3", "the boss's ball (pinta_bola_jefe, 0x6DA3) and item 5 in state 3", [(0x4472, 0xD8)]),
    (0x94A0, 55, 0x06, "su otra mitad", "its other half", [(0x4479, 0xDC)]),
    (0x94C0, 56, 0x07, "el objeto 5 junto a Wiz, a un lado", "item 5 next to Wiz, one side", [(0x4464, 0xE0)]),
    (0x94E0, 57, 0x07, "al otro lado", "the other side", [(0x4468, 0x04)]),
    (0x9500, 58, None, "la casilla del premio (pinta_premio la llena desde 0xA9CE)", "the prize slot (pinta_premio fills it from 0xA9CE)", [(0x4BEC, 0xE8)]),
    (0x9520, 59, 0x07, "el disparo del objeto 9 (tipo 5)", "item 9's shot (type 5)", [(0x4649, 0xEC)]),
    (0x9540, 60, None, "enemigo de tipo 4 (el que se puede atrapar)", "enemy type 4 (the one that can be caught)", [(0x6593, 0xF0)]),
    (0x9560, 61, 0x04, "el disparo de Wiz y la bala de los enemigos", "Wiz's shot and the enemies' bullet", [(0x4642, 0xF4), (0x4677, 0xF4)]),
    (0x9580, 62, None, "la bala de tipo 1-4: las maldiciones y la que deja quieto (color 0x829A)", "the type 1-4 bullet: the curses and the one that freezes (colour 0x829A)", [(0x4673, 0xF8)]),
    (0x95A0, 63, 0x0B, "el disparo que se apaga (cuenta de 0xC168)", "the shot fading out (0xC168 count)", [(0x4632, 0xFC)]),
    (0xA84E, 0, 0x0B, "Wiz invencible, 8 dibujos en las casillas 0-7 (pinta_wiz_invencible, 0x675A: 4 de 16 x 16, dos parejas que se alternan cada 4 cuadros)", "invincible Wiz, 8 drawings in slots 0-7 (pinta_wiz_invencible, 0x675A: four 16 x 16, two sets swapping every 4 frames)", [(0x523E, 0x4E)]),
    (0xA94E, 18, None, "el enemigo grande, 4 dibujos en 18-21 (pinta_enemigo_grande, 0x64AB: dos capas de dos de alto en el mismo sitio, la de 18-19 en negro)", "the big enemy, 4 drawings in 18-21 (pinta_enemigo_grande, 0x64AB: two layers two high in the same place, the 18-19 one in black)", [(0x64D8, 0x48)]),
    (0xA9CE, 58, None, "los 8 premios de los bloques, uno cada vez en la casilla 58", "the 8 prizes from the blocks, one at a time in slot 58", [(0x4BC9, 0xCE)]),
    (0xB862, 10, None, "en la zona 3, los enemigos de tipo 0, 1 y 7", "in zone 3, enemy types 0, 1 and 7", [(0x43D0, 0x62)]),
    (0xB9AC, 13, None, "en la zona 3, el enemigo muerto", "in zone 3, the dead enemy", [(0x43E6, 0xAC)]),
]
GRUPO = {0xA84E: 8, 0xA94E: 4, 0xA9CE: 8, 0xB862: 2}       # dibujos seguidos de una misma entrada


def dibujos():
    """[(direccion, casilla, color, es, en)] uno por dibujo de 16 x 16."""
    out = []
    for a, s, color, es, en, _c in TABLA:
        for k in range(GRUPO.get(a, 1)):
            out.append((a + 32 * k, s + k if a != 0xA9CE else s, color, es if k == 0 else "", en if k == 0 else ""))
    return out


def lamina(color_por_defecto=0x0F):
    """Todos los dibujos, 16 por fila, con 4 puntos de separacion, en su color (blanco si depende del tipo)."""
    from PIL import Image
    d = dibujos()
    im = Image.new("RGB", (16 * 20 + 4, ((len(d) + 15) // 16) * 20 + 4), (24, 24, 24))
    for i, (a, _s, color, _e, _n) in enumerate(d):
        spr = ROM[a - 0x4000:a - 0x4000 + 32]
        x0, y0 = 4 + (i % 16) * 20, 4 + (i // 16) * 20
        tinta = vdp.PALETA[color if color is not None else color_por_defecto]
        for y in range(16):
            for x in range(16):
                if spr[y + (16 if x >= 8 else 0)] & (0x80 >> (x & 7)):
                    im.putpixel((x0 + x, y0 + y), tinta)
    return im


def tabla_md(idioma="es"):
    """La tabla de la web: un renglon por entrada de TABLA, en el orden de la lamina."""
    es = idioma == "es"
    out = ["| %s | %s | %s | %s |" % (("n", "ROM", "casilla", "quien") if es else ("n", "ROM", "slot", "who")),
           "|---|---|---|---|"]
    n = 0
    for a, s, _color, t_es, t_en, _c in TABLA:
        k = GRUPO.get(a, 1)
        num = str(n) if k == 1 else "%d-%d" % (n, n + k - 1)
        out.append("| %s | 0x%04X | %d | %s |" % (num, a, s, (t_es if es else t_en) or "-"))
        n += k
    return "\n".join(out)


if __name__ == "__main__":
    carpeta = sys.argv[1]
    os.makedirs(carpeta, exist_ok=True)
    P.guarda(lamina(), carpeta, "sprites", escala=3)
