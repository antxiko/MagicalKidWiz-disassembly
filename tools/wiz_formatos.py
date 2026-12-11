"""Los formatos de datos del cartucho, leidos del codigo. Nada esta comprimido.

Graficos (SCREEN 2):
  tercio(rom)          0x727C carga_tercio, igual en los tres tercios: los 256 patrones de 0x9646 (0x800);
                       los colores de los caracteres 0x00-0x5F a 0xF0 y encima 0x9E46 (0x1B0, caracteres 0x0A-0x3F) y 0x9FF6
                       (0x300, caracteres 0xA0-0xFF).
  sprites_vram(rom)    0x72B3 carga_sprites: 0x9000 (32 dibujos) a 0x3800; los 18 primeros al reves
                       (cada media columna volteada y cambiadas de lado) a 0x3C00; 0x9400 (14) a 0x3E40.
  paredes(rom, sala)   0x75F6: los caracteres 0xC2-0xC4 de las salas (0xB832 / 0xB84A, 8 bytes por
                       grupo de salas: 0-2, 3-5, 6-9).

Mapas (19 filas x 32 columnas en RAM, 0xC179; se ven las columnas 2-29 en la fila 2 de la pantalla):
  tramos_ronda(rom, r) 0x7A46 + r x 0xC1: parejas (tramo 0-8, bits) hasta 0xFF.
  columnas_tramo(rom,t) 0xA2F6 + t x 0x98: 8 columnas de 19 casillas, de arriba abajo.
  exterior(rom, r)     las columnas de la zona 0 seguidas, una por cada tramo de la lista (0x46E5).
  dibujo(rom, a, base) 0x765A pinta_dibujo: 19 filas de 14 bytes, el nibble alto a la izquierda; la casilla
                       es nibble + base y el nibble 0 deja lo que habia. Salas: 0xAACE + n x 0x10A, base
                       0xC2; zona 1: 0xB9CC, base 0x9F; zona 4: 0xB8A2, base 0xCC.
  zona3_filas(rom, a)  0x787D sube_zona3: la lista de 0x7C89 (bloque, enemigo) hasta 0xFF; cada bloque,
                       8 filas de 16 bytes desde 0xB532 + bloque x 0x80, la fila 0 la primera que entra
                       (por arriba: la torre se lee de abajo arriba); nibble + 0x9F, el 0 es 0x40.
  salida(rom)          0x4E6C: 24 columnas de 19 casillas desde 0xBB36, enteras.

Textos:
  textos(rom, a)       0x73A6 pinta_textos: (columna, fila, longitud, letras) hasta 0xFF. Las letras: ASCII
                       en mayusculas, 0x00-0x09 las cifras, 0x40 el espacio, 0x5C (c), 0x5D guion, 0x5E !,
                       0x5F punto.
"""

ORG = 0x4000
VACIA = 0x40


def _r(rom, a, n=1):
    return rom[a - ORG:a - ORG + n]


# --- graficos -------------------------------------------------------------------------------------

def tercio(rom):
    pat = bytes(_r(rom, 0x9646, 0x800))
    col = bytearray(0x800)                    # 0x300-0x4FF (caracteres 0x60-0x9F): no los toca
    col[0x000:0x300] = bytes([0xF0]) * 0x300
    col[0x050:0x200] = _r(rom, 0x9E46, 0x1B0)
    col[0x500:0x800] = _r(rom, 0x9FF6, 0x300)
    return pat, bytes(col)


def voltea(x):
    return int(f"{x:08b}"[::-1], 2)


def espejo(spr):
    """Un dibujo de 16x16 (32 bytes: columna izquierda y derecha) volteado de izquierda a derecha."""
    return bytes(voltea(x) for x in spr[16:32]) + bytes(voltea(x) for x in spr[0:16])


def sprites_vram(rom):
    """Los 0x800 bytes de 0x3800-0x3FFF tras carga_sprites."""
    base = _r(rom, 0x9000, 0x400)
    out = bytearray(base)
    for n in range(18):
        out += espejo(base[n * 32:n * 32 + 32])
    out += _r(rom, 0x9400, 0x1C0)
    return bytes(out)


def grupo_pared(sala):
    return 0 if sala < 3 else 1 if sala < 6 else 2


def paredes(rom, sala):
    """(patrones, colores) de los caracteres 0xC2-0xC4 en la sala: el mismo dibujo de 8 bytes las 3 veces."""
    g = grupo_pared(sala) * 8
    p = bytes(_r(rom, 0xB832 + g, 8))
    c = bytes(_r(rom, 0xB84A + g, 8))
    return p * 3, c * 3


# --- mapas ----------------------------------------------------------------------------------------

def tramos_ronda(rom, ronda):
    a = 0x7A46 + ronda * 0xC1
    out = []
    while _r(rom, a)[0] != 0xFF:
        out.append((_r(rom, a)[0], _r(rom, a + 1)[0]))
        a += 2
    return out


def columnas_tramo(rom, t):
    a = 0xA2F6 + t * 0x98
    return [bytes(_r(rom, a + c * 19, 19)) for c in range(8)]


def exterior(rom, ronda):
    cols = []
    for t, _bits in tramos_ronda(rom, ronda):
        cols += columnas_tramo(rom, t)
    return cols


def exterior_montado(rom, ronda, fila_bloque=None, fila_cofre=None):
    """La zona 0 tal como la va metiendo desplaza_izquierda (0x46FA), con los bloques y los cofres.

    Por cada columna que entra, en el orden del cartucho:
      cofre_izquierda (0x4946): el cofre en pantalla cuenta 31 columnas (0xC61A de 0x1E a 0) y se va.
      prepara_bloque (0x48C4): con un bloque en marcha (0xC0D6) que aun no ha pasado ((0xC5C8 + 7) & 0xFF
        < 0x27) no hace nada; si no, con el bit 6 del tramo empieza uno: 0xC5C8 = 0x20, la fila al azar
        (4 o 0x0D, fila_bloque(n)).
      la columna (0 transparente) y, con el bloque en marcha, 0xC5C8 - 1; si queda en 0x18-0x1F, la columna
        0x1F - 0xC5C8 del bloque (0x7D59, 5 casillas de arriba abajo, 0 transparente).
      pon_cofre (0x4987): sin cofre en pantalla y con el bit 7 del tramo (que se borra), el cofre 0xE0-0xE3
        en la columna anterior y esta, filas 7-8 o 16-17 al azar (fila_cofre(n)).
    Devuelve (columnas de 19, [(columna, fila) de cada bloque], [(columna, fila) de cada cofre]).
    """
    fila_bloque = fila_bloque or (lambda n: 4)
    fila_cofre = fila_cofre or (lambda n: 7)
    lista = [list(p) for p in tramos_ronda(rom, ronda)]
    cols = []
    bloques, cofres = [], []
    en_bloque, c5c8 = False, 0
    cofre, c61a = False, 0
    for t, par in enumerate(lista):
        for c in range(8):
            k = len(cols)
            if cofre:
                c61a = (c61a - 1) & 0xFF
                if c61a == 0xFF:
                    cofre = False
            if not (en_bloque and (c5c8 + 7) & 0xFF < 0x27):
                en_bloque = False
                if par[1] & 0x40:
                    en_bloque, c5c8 = True, 0x20
                    bloques.append((k, fila_bloque(len(bloques))))
            col = bytearray(columnas_tramo(rom, par[0])[c])
            if en_bloque:
                c5c8 = (c5c8 - 1) & 0xFF
                if 0x18 <= c5c8 < 0x20:
                    a = 0x1F - c5c8
                    f0 = bloques[-1][1]
                    for i, x in enumerate(_r(rom, 0x7D59 + a * 5, 5)):
                        if x:
                            col[f0 + i] = x
            cols.append(col)
            if not cofre and par[1] & 0x80:
                par[1] ^= 0x80
                f = fila_cofre(len(cofres))
                cofres.append((k - 1, f))
                cofre, c61a = True, 0x1E
                cols[k - 1][f], cols[k][f] = 0xE0, 0xE1
                cols[k - 1][f + 1], cols[k][f + 1] = 0xE2, 0xE3
    return [bytes(c) for c in cols], bloques, cofres


def mapa_vacio():
    return [bytearray([VACIA] * 32) for _ in range(19)]


def dibujo(rom, a, base, mapa=None):
    m = mapa if mapa is not None else mapa_vacio()
    for f in range(19):
        for b in range(14):
            x = _r(rom, a + f * 14 + b)[0]
            hi, lo = x >> 4, x & 15
            if hi:
                m[f][2 + 2 * b] = (hi + base) & 0xFF
            if lo:
                m[f][3 + 2 * b] = (lo + base) & 0xFF
    return m


def sala(rom, n, mapa=None):
    return dibujo(rom, 0xAACE + n * 0x10A, 0xC2, mapa)


def sala_montada(rom, n, ronda=0):
    """La sala n como la deja pinta_sala (0x7596) en el mapa: el dibujo; el cofre de 0x811C (hay, columna,
    fila: 0xE0-0xE3 en 2x2); la plataforma de 0x813A (estado, fila, columna, extremos: tres 0xC2, pon_tres);
    y las puertas de la ronda (columna, fila, ...: 0xB0-0xB5 en 2 de ancho por 3 de alto, pinta_puerta)."""
    m = sala(rom, n)
    hay, c, f = _r(rom, 0x811C + 3 * n, 3)
    if hay:
        m[f][c], m[f][c + 1], m[f + 1][c], m[f + 1][c + 1] = 0xE0, 0xE1, 0xE2, 0xE3
    est, f, c = _r(rom, 0x813A + 5 * n, 3)
    if est:
        m[f][c:c + 3] = bytes([0xC2]) * 3
    for c, f, *_ in puertas_ronda(rom, ronda)[n]:
        for k in range(6):
            m[f + k // 2][c + k % 2] = 0xB0 + k
    return m


def plataformas_zona3(rom):
    """Las plataformas de la zona 3 (0x7CBC, 6 bytes: altura, estado, fila, columna, extremos) hasta 0xFF.
    busca_plataforma (0x5F8A) la apunta cuando la cuenta de filas 0xC125 llega a la altura, en la fila que
    entra; mueve_una_plataforma (0x5FF0) la pinta con cuatro 0xA1 y la lleva de un extremo a otro."""
    a, out = 0x7CBC, []
    while _r(rom, a)[0] != 0xFF:
        out.append(tuple(_r(rom, a, 6)))
        a += 6
    return out


def zona1(rom, mapa=None):
    return dibujo(rom, 0xB9CC, 0x9F, mapa)


def zona1_montada(rom, ronda=0):
    """La zona 1 como la deja entra_zona1 (0x5431): el dibujo y las puertas de la sala 0x0A de la ronda."""
    m = zona1(rom)
    for c, f, *_ in puertas_ronda(rom, ronda)[10]:
        for k in range(6):
            m[f + k // 2][c + k % 2] = 0xB0 + k
    return m


def zona4(rom, mapa=None):
    return dibujo(rom, 0xB8A2, 0xCC, mapa)


def lista_zona3(rom, a=0x7C89):
    out = []
    while _r(rom, a)[0] != 0xFF:
        out.append((_r(rom, a)[0], _r(rom, a + 1)[0]))
        a += 2
    return out


def fila_zona3(rom, bloque, fila):
    a = 0xB532 + bloque * 0x80 + fila * 0x10
    out = bytearray()
    for x in _r(rom, a, 16):
        for n in (x >> 4, x & 15):
            out.append(n + 0x9F if n else VACIA)
    return bytes(out)


def zona3_filas(rom, a=0x7C89):
    """Las filas de la torre en el orden en que entran (de abajo arriba)."""
    return [fila_zona3(rom, b, f) for b, _e in lista_zona3(rom, a) for f in range(8)]


def salida(rom):
    return [bytes(_r(rom, 0xBB36 + c * 19, 19)) for c in range(24)]


def corre_izquierda(m):
    """El ldir de 0x25F bytes de 0xC17A a 0xC179: cada fila pasa una casilla a la izquierda y la columna 31
    se queda con la columna 0 de la fila de abajo (la ultima casilla no cambia)."""
    plano = bytearray(b"".join(bytes(f) for f in m))
    plano[0:0x25F] = plano[1:0x260]
    return [bytearray(plano[f * 32:f * 32 + 32]) for f in range(19)]


def salida_montada(rom, pasos=24):
    """La zona 4 cuando entra la salida (0x68E7 mueve_salida): en cada paso el mapa corre a la izquierda y la
    columna siguiente de 0xBB36 entra en la columna 29 (mete_columna: el 0 deja lo que habia)."""
    m = zona4(rom)
    for c, col in enumerate(salida(rom)[:pasos]):
        m = corre_izquierda(m)
        for f, x in enumerate(col):
            if x:
                m[f][29] = x
    return m


# --- textos ---------------------------------------------------------------------------------------

LETRA = {0x40: " ", 0x5B: "'", 0x5C: "(c)", 0x5D: "-", 0x5E: "!", 0x5F: "."}


def letra(x):
    if x < 10:
        return str(x)
    if x in LETRA:
        return LETRA[x]
    return chr(x)


def texto(bs):
    return "".join(letra(x) for x in bs)


def textos(rom, a):
    """[(columna, fila, bytes)] hasta 0xFF."""
    out = []
    while _r(rom, a)[0] != 0xFF:
        col, fila, n = _r(rom, a, 3)
        out.append((col, fila, bytes(_r(rom, a + 3, n))))
        a += 3 + n
    return out


# --- enemigos y salas -----------------------------------------------------------------------------

def enemigos_sala(rom, n):
    """Los 4 enemigos de la sala: (estado, Y, X, tipo)."""
    a = 0x7D81 + n * 16
    return [tuple(_r(rom, a + 4 * k, 4)) for k in range(4)]


def puertas_ronda(rom, ronda):
    """{sala: [(columna, fila, destino, puerta de llegada, numero)]}: 0x7E21 + ronda x 0xFB."""
    a = 0x7E21 + ronda * 0xFB
    out = {}
    for s in range(11):                       # la 10 (0x0A) es la zona 1 (entra_zona1, 0x5431)
        lst = []
        while _r(rom, a)[0] != 0xFF:
            lst.append(tuple(_r(rom, a, 5)))
            a += 5
        a += 1
        out[s] = lst
    return out


def objetos(rom):
    """Los dibujos del marcador (0x82AF): 11 bloques de (ancho 2, alto 2, 4 casillas por filas), los de los
    objetos 0-9 (pinta_objetos, 0x4486, los pone desde la columna 8 de la fila 0x15, de 2 en 2) y uno mas; y el
    hueco de un objeto que no hay (0x82F1). Devuelve (bloques, hueco), cada bloque [[a, b], [c, d]]."""
    def bloque(a):
        an, al = _r(rom, a, 2)
        cs = _r(rom, a + 2, an * al)
        return [list(cs[f * an:(f + 1) * an]) for f in range(al)]
    return [bloque(0x82AF + 6 * k) for k in range(11)], bloque(0x82F1)


def tabla_puertas(rom, idioma="es"):
    """La tabla en markdown de las puertas de dentro: cada puerta (sala, numero, columna y fila de la pantalla) y a
    donde lleva en cada ronda (puerta_de_dentro, 0x5385: el destino 0xF0 es el exterior, 0xE0 la torre; si no,
    la puerta de ese numero en la sala que dice)."""
    P = [puertas_ronda(rom, r) for r in range(3)]
    nombre = {}
    for s_, lst in P[0].items():
        for c, f, _d, _l, n in lst:
            nombre[n] = s_
    es = idioma == "es"
    sala = (lambda s_: "zona 1" if s_ == 10 else "sala %d" % s_) if es else \
           (lambda s_: "zone 1" if s_ == 10 else "room %d" % s_)
    out = ["| %s | %s | %s 1 | %s 2 | %s 3 |" % (("puerta", "en", "ronda", "ronda", "ronda") if es else
                                                ("door", "at", "round", "round", "round")),
           "|---|---|---|---|---|"]
    for s_ in range(11):
        for k, (c, f, *_r2, n) in enumerate(P[0][s_]):
            dest = []
            for r in range(3):
                _c, _f, d, ll, _n = P[r][s_][k]
                if ll == 0xF0:
                    dest.append("exterior" if es else "outside")
                elif ll == 0xE0:
                    dest.append("torre" if es else "tower")
                else:
                    dest.append("%s, %s 0x%02X" % (sala(nombre.get(ll, d)), "puerta" if es else "door", ll))
            out.append("| %s, 0x%02X | %d, %d | %s |" % (sala(s_), n, c, f, " | ".join(dest)))
    return "\n".join(out)

