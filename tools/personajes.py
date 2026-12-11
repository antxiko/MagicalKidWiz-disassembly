#!/usr/bin/env python3
"""Los personajes montados como los pone el VDP, DIBUJADOS desde la ROM: cada rutina de pintar pasada a Python.

Cada funcion devuelve, para un estado del objeto, las capas que escribe la rutina del cartucho en la tabla de
atributos: [(dy, dx, byte de dibujo, color)], de la de arriba (el sprite de numero mas bajo) a la de abajo, con
dy y dx sobre la Y y la X del objeto. tests/test_personajes.py hace correr cada rutina en nuestro Z80
(tools/wiz_run.py) para todos los estados y compara lo que deja en la VRAM con lo de aqui.

  wiz          pinta_wiz (0x6647): el sombrero (color 0x0B) y el cuerpo 15 puntos mas abajo (dibujo + 4, color
               0xC152); el dibujo, segun el estado y la cuenta; el bit 0 del estado, mirando al otro lado (| 0x80)
  invencible   pinta_wiz_invencible (0x675A): dos parejas en el mismo sitio, que cambian cada 4 cuadros
  enemigo      pinta_enemigo (0x6546): un sprite; el dibujo segun el estado y el tipo, y el color del tipo (0x825E)
  grande       pinta_enemigo_grande (0x64AB): una pareja negra encima de otra de color, en el mismo sitio
  objeto5      pinta_objeto5 (0x442B)
  bola         la bola del jefe (pinta_bola_jefe, 0x6DA3, y el objeto 5 en el estado 4): dos sprites, 0x0A y 0x06
  cruza        pinta_objeto_que_cruza (0x5D84): dos sprites, uno a 14 puntos del otro
  disparo      pinta_disparo (0x4615); bala, pinta_bala_enemiga (0x465E); premio, pinta_premio (0x4BBD)

Los dibujos de las casillas salen de las cargas de tools/sprites.py (CARGAS): la normal y las que cambian algunas
casillas (Wiz invencible, el enemigo grande, la zona 3 y el premio).

Uso: personajes.py <carpeta>   (personajes/<nombre>.png y _x3.png)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import pantallas as P  # noqa: E402
import vdp  # noqa: E402
import wiz_formatos as F  # noqa: E402

ROM = P.ROM


def r(a, n=1):
    return ROM[a - 0x4000:a - 0x4000 + n]


COLOR_TIPO = r(0x825E, 8)          # el color de cada tipo de enemigo
MUERE = r(0x826B, 8)               # el dibujo al morir
CAE = r(0x8273, 8)                 # el dibujo al caer
TIPO5 = r(0x8279, 5)               # los dibujos del tipo 5
COLOR_BALA = r(0x829A, 5)          # el color de la bala, y del cuerpo de Wiz tras ella
COLOR_PREMIO = r(0x7D41, 8)


def casillas(carga="normal", premio=None):
    """Los 0x800 bytes de dibujos de sprite (0x3800) con una carga."""
    v = bytearray(F.sprites_vram(ROM))

    def pon(n, a, espejo=False):
        d = r(a, 32)
        v[n * 32:n * 32 + 32] = d
        if espejo:
            v[(n + 32) * 32:(n + 32) * 32 + 32] = F.espejo(d)
    if carga == "invencible":
        for k in range(8):
            pon(k, 0xA84E + 32 * k)
    elif carga == "grande":
        for k in range(4):
            pon(18 + k, 0xA94E + 32 * k, True)
    elif carga == "zona3":
        pon(10, 0xB862, True)
        pon(11, 0xB882, True)
        pon(13, 0xB9AC, True)
    if premio is not None:
        pon(58, 0xA9CE + 32 * premio)
    return bytes(v)


# ---------------------------------------------------------------- las rutinas de pintar, pasadas a Python

def wiz(estado, cuenta=0, andando=0, cuerpo=0x06):
    """pinta_wiz: estado 2 de pie o andando, 4 saltando, 6 cayendo, 8 muerto (bit 0: el sentido; el 9 pinta la
    caida mirando al otro lado); cuenta (ix+5)."""
    if estado == 8:
        if cuenta >= 0x10:
            h = 0x68
        elif cuenta >= 0x0A:
            h = 0x70
        elif cuenta:
            h = 0x78
        else:
            return [(0, 0, 0x70, 0x0B)]                  # al final, solo el sombrero
        return [(0, 0, h, 0x0B), (15, 0, h + 4, cuerpo)]
    t = (estado & 6) - 2
    if t == 0:
        h = 0x08 if andando and cuenta & 8 else 0x00
    elif t == 2:
        h = 0x10 if cuenta < 0x0A else (0x18 if cuenta < 0x1E else 0x20)
    else:
        h = 0x18
    if estado & 1:
        h |= 0x80
    return [(0, 0, h, 0x0B), (15, 0, h + 4, cuerpo)]


def invencible(cuadro):
    """pinta_wiz_invencible: con el bit 2 de la cuenta de cuadros, los dibujos 0x10 mas alla."""
    b = 0x10 if cuadro & 4 else 0
    return [(0, 0, b, 0x0B), (16, 0, b + 4, 0x0B), (0, 0, b + 8, 0x06), (16, 0, b + 0x0C, 0x06)]


def enemigo(tipo, estado, cuenta=0, extra=0, wiz_x=None, x=0):
    """pinta_enemigo: estado 1 muriendo, 2-3 andando, 4-5 subiendo, 6-7 cayendo, 8-9 saltando (0x0A, el atrapado:
    fuera; lo pinta pinta_atrapado junto a Wiz)."""
    c = COLOR_TIPO[tipo]
    e = estado & 0x0F
    if e == 1:
        d = MUERE[tipo]
        if tipo == 4:
            d |= 0x80 if estado & 0x10 else 0
        elif tipo < 4 and wiz_x is not None and x < wiz_x:
            d |= 0x80
        return [(0, 0, d, c)]
    if e in (2, 3):
        b = 0x80 if e == 3 else 0
        if tipo == 3:
            return [(0, 0, 0x58, c)]
        if tipo == 2:
            return [(0, 0, (0x40 if cuenta & 4 else 0x44) | b, c)]
        if tipo == 4:
            return [(0, 0, 0xF0, c)]
        if tipo == 5:
            k = cuenta & 7
            return [] if k < 3 else [(0, 0, TIPO5[k - 3], c)]
        if tipo == 6:
            return [(0, 0, 0x54 if extra else 0x50, c)]
        return [(0, 0, (0x2C if cuenta & 4 else 0x28) | b, c)]
    if e in (4, 5):
        return [(0, 0, 0x5C if tipo == 3 else 0x38, c)]
    if e in (6, 7):
        return [(0, 0, CAE[tipo], c)]
    if e in (8, 9):
        return [(0, 0, 0x40, c)]
    return []


def grande(estado, mira=0):
    """pinta_enemigo_grande: estados 1-4 vivo, 5 muriendo; mira (ix+3) <> 0: los dibujos | 0x80."""
    b = 0x80 if mira else 0
    abajo = 0x0E if estado == 5 else 0x06
    return [(0, 0, 0x48 | b, 0x01), (16, 0, 0x4C | b, 0x01), (0, 0, 0x50 | b, abajo), (16, 0, 0x54 | b, 0x0F)]


def bola():
    return [(0, 0, 0xD8, 0x0A), (0, 0, 0xDC, 0x06)]


def objeto5(estado, sentido_wiz=0):
    """pinta_objeto5: 1 junto a Wiz, 2-3 persiguiendo (bit 0: el sentido), 4 la bola, 5 el dibujo 0xBC."""
    if estado == 1:
        return [(0, 0, 0xE4 if sentido_wiz & 1 else 0xE0, 0x07)]
    if estado in (2, 3):
        return [(0, 0, 0xBC if estado & 1 else 0x3C, 0x07)]
    if estado == 4:
        return bola()
    if estado == 5:
        return [(0, 0, 0xBC, 0x07)]
    return []


def cruza():
    return [(0, 0, 0x48, 0x0E), (0, 14, 0x4C, 0x0E)]


def disparo(estado, tipo=0, paso=0):
    """pinta_disparo: estado 1 en vuelo (tipo 0 el normal, 1 el del objeto 1, 5 el del objeto 9), 2 apagandose."""
    if estado == 2:
        return [(0, 0, 0xFC, 0x0B)] if paso else []
    if tipo == 0:
        return [(0, 0, 0xF4, 0x04)]
    if tipo == 1:
        return [(0, 0, 0xB0 if paso & 0x80 else 0x30, 0x04)]
    return [(0, 0, 0xEC, 0x07)]


def bala(tipo):
    return [(0, 0, 0xF8 if tipo else 0xF4, COLOR_BALA[tipo])]


def premio(k):
    return [(0, 0, 0xE8, COLOR_PREMIO[k])]


# ---------------------------------------------------------------- las laminas de la web

def cuadro(capas, tabla):
    """Una imagen RGBA del tamano justo con las capas pintadas, la de abajo primero."""
    from PIL import Image
    y0 = min(c[0] for c in capas)
    x0 = min(c[1] for c in capas)
    alto = max(c[0] for c in capas) - y0 + 16
    ancho = max(c[1] for c in capas) - x0 + 16
    im = Image.new("RGBA", (ancho, alto), (0, 0, 0, 0))
    for dy, dx, d, color in reversed(capas):
        n = d // 4
        spr = tabla[n * 32:n * 32 + 32]
        tinta = vdp.PALETA[color] + (255,)
        for y in range(16):
            for x in range(16):
                if color and spr[y + (16 if x >= 8 else 0)] & (0x80 >> (x & 7)):
                    im.putpixel((dx - x0 + x, dy - y0 + y), tinta)
    return im


def tira(cuadros):
    """Los cuadros uno junto a otro, alineados abajo, con 4 puntos entre ellos, sobre el negro del juego."""
    from PIL import Image
    ims = [cuadro(c, t) for c, t in cuadros]
    alto = max(i.height for i in ims) + 8
    ancho = sum(i.width for i in ims) + 4 * (len(ims) + 1)
    out = Image.new("RGBA", (ancho, alto), vdp.PALETA[1] + (255,))
    x = 4
    for i in ims:
        out.alpha_composite(i, (x, alto - 4 - i.height))
        x += i.width + 4
    return out.convert("RGB")


def unicos(lista):
    vistos, out = set(), []
    for capas, tabla in lista:
        k = (tuple(capas), tabla)
        if capas and k not in vistos:
            vistos.add(k)
            out.append((capas, tabla))
    return out


def personajes():
    """{nombre: [(capas, tabla de dibujos)]}, en el orden de la pagina."""
    N, I, G, Z = casillas(), casillas("invencible"), casillas("grande"), casillas("zona3")
    out = {}
    out["wiz"] = unicos([(wiz(2), N), (wiz(2, 8, 1), N), (wiz(4, 0), N), (wiz(4, 0x0A), N), (wiz(4, 0x1E), N),
                         (wiz(8, 0x18), N), (wiz(8, 0x0C), N), (wiz(8, 5), N), (wiz(8, 0), N)])
    out["wiz_maldito"] = [(wiz(2, cuerpo=COLOR_BALA[k]), N) for k in (1, 2, 3)]
    out["wiz_invencible"] = [(invencible(0), I), (invencible(4), I)]
    for t in range(8):
        cs = [(enemigo(t, 2, c, x), N) for c in (0, 4) for x in (0, 1)] + [(enemigo(t, 2, k), N) for k in range(3, 8)]
        cs += [(enemigo(t, 1), N), (enemigo(t, 4), N), (enemigo(t, 6), N), (enemigo(t, 8), N)]
        out["enemigo_%d" % t] = unicos(cs)
    out["enemigos_zona3"] = unicos([(enemigo(t, e, c), Z) for t in (0, 1, 7) for e in (2, 1) for c in (0, 4)])
    out["grande"] = [(grande(1), G), (grande(1, 1), G), (grande(5), G)]
    out["objeto5"] = [(objeto5(1), N), (objeto5(1, 1), N), (objeto5(2), N), (objeto5(3), N)]
    out["bola"] = [(bola(), N)]
    out["cruza"] = [(cruza(), N)]
    out["disparos"] = [(disparo(1, 0), N), (disparo(1, 1), N), (disparo(1, 5), N), (disparo(2, 0, 3), N)]
    out["balas"] = [(bala(k), N) for k in range(5)]
    out["premios"] = [(premio(k), casillas(premio=k)) for k in range(8)]
    out["marcador"] = [([(0, 0, 0x64, 0x0B)], N), ([(0, 0, 0x60, 0x08)], N)]
    return out


if __name__ == "__main__":
    carpeta = os.path.join(sys.argv[1], "personajes")
    os.makedirs(carpeta, exist_ok=True)
    for nombre, cs in personajes().items():
        P.guarda(tira(cs), carpeta, nombre, escala=3)
        print(nombre, len(cs))
