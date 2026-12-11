#!/usr/bin/env python3
"""Las musicas de tools/musica.py (el motor del cartucho en tools/motor_musica.py) contra el PSG de openMSX.

tools/omsx_psg.tcl deja el cartucho en el titulo con el sonido encendido y, en vueltas fijas de la interrupcion,
llama a prepara_sonido (0x74B0) y a suena (0x6EC8) con HL = la pieza; apunta los registros 0-13 del PSG despues
de cada toca_sonido (0x4ADF) en work/omsx/psg.txt.

Aqui cada pieza se ejecuta sola con el motor (prepara_sonido, suena y un toca_sonido por cuadro, sin cuadros
previos) y se compara, vuelta a vuelta, el estado de los 14 registros con el de openMSX en su tramo.

Uso: coteja_psg.py [--omsx]   (--omsx lanza antes openMSX sin ventana, Philips VG-8020)
"""
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import motor_musica as M  # noqa: E402
import musica  # noqa: E402

# (direccion de la pieza, vueltas que se miran): mas de una vuelta en las que se repiten
PLAN = [(0x8749, 1000), (0x8B1D, 1000), (0x8B24, 1000), (0x8F8D, 300), (0x8673, 600), (0x8B4D, 300),
        (0x8E1F, 150), (0x8E59, 250), (0x8D2B, 1100), (0x86BD, 650)]
OPENMSX = "C:/Program Files/openMSX/openmsx.exe"


def tramos():
    n, out = 10, []
    for d, largo in PLAN:
        out.append((n, d, largo))
        n += largo
    return out, n


def escribe_plan():
    t, total = tramos()
    with open(os.path.join(AQUI, "omsx_psg_plan.tcl"), "w", newline="\n") as f:
        f.write("# Generado por tools/coteja_psg.py: la vuelta en que se pide cada pieza y su direccion\n")
        f.write("set ::pide [dict create %s]\n" % " ".join("%d %d" % (n, d) for n, d, _ in t))
        f.write("set ::total %d\n" % total)


def lanza_openmsx():
    escribe_plan()
    os.makedirs(os.path.join(RAIZ, "work", "omsx"), exist_ok=True)
    subprocess.run([OPENMSX, "-machine", "Philips_VG_8020", "-cart", "wiz.rom",
                    "-script", "tools/omsx_psg.tcl"], cwd=RAIZ, check=False, timeout=900)


def motor(d, largo):
    """El estado de los registros 0-13 tras cada cuadro del motor, con la pieza de la direccion d."""
    cfg = dict(musica.CFG)
    cfg["regs_pide_de"] = {0: {"hl": d}}
    cfg["cuadros_previos"] = 0
    rom = open(os.path.join(RAIZ, cfg["rom"]), "rb").read()
    z = M.arranca(cfg, rom, 0)
    regs = list(z.maq.psg[:14])
    for r, v in z.previas:
        regs[r & 15] = v
    out = []
    for i in range(largo):
        for r, v in M.cuadro(z):
            regs[r & 15] = v
        out.append(list(regs))
    return out


def coteja(ruta=None):
    """[(direccion, vueltas cotejadas, [(vuelta, registro, openMSX, motor)])]."""
    ruta = ruta or os.path.join(RAIZ, "work", "omsx", "psg.txt")
    filas = {}
    for ln in open(ruta):
        x = list(map(int, ln.split()))
        filas[x[0]] = x[1:]
    out = []
    for n, d, largo in tramos()[0]:
        nuestro = motor(d, largo)
        mal = [(i, r, filas[n + i][r], nuestro[i][r]) for i in range(largo) if n + i in filas
               for r in range(14) if filas[n + i][r] != nuestro[i][r]]
        out.append((d, sum(1 for i in range(largo) if n + i in filas), mal))
    return out


def main(argv):
    if "--omsx" in argv:
        lanza_openmsx()
    total = tramos()[1]
    malas = 0
    vistas = 0
    for d, vis, mal in coteja():
        vistas += vis
        malas += len(mal)
        print("0x%04X: %4d vueltas cotejadas, %d registros distintos%s" % (
            d, vis, len(mal), "" if not mal else "  p. ej. vuelta %d R%d openMSX %d motor %d" % mal[0]))
    print("total: %d vueltas, %d registros distintos" % (vistas, malas))
    return 1 if malas or vistas < total - 10 else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
