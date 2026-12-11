#!/usr/bin/env python3
"""Cada cita de rutina de las paginas (`nombre`, 0xXXXX) contra el listado: la etiqueta tiene que existir y estar en
esa direccion. Las paginas se escriben a mano; esto evita que una direccion se copie mal.

Uso: check_citas.py   (lee docs/*.md y docs/es/*.md; sale con 1 si alguna no cuadra)
"""
import glob
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def etiquetas():
    """{nombre: direccion} de src/wiz.asm: la etiqueta y la direccion de la instruccion que la sigue."""
    out, pend = {}, []
    for linea in open(os.path.join(RAIZ, "src", "wiz.asm"), encoding="utf-8"):
        m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):", linea)
        if m:
            pend.append(m.group(1))
            continue
        m = re.search(r";([0-9a-f]{4})\b", linea)
        if m and pend and not linea.lstrip().startswith(";"):
            for n in pend:
                out[n] = int(m.group(1), 16)
            pend = []
    return out


def citas():
    """[(pagina, nombre, direccion)] de las formas `nombre`, 0xXXXX y `nombre` (0xXXXX)."""
    out = []
    for p in glob.glob(os.path.join(RAIZ, "docs", "*.md")) + glob.glob(os.path.join(RAIZ, "docs", "es", "*.md")):
        t = open(p, encoding="utf-8").read()
        for m in re.finditer(r"`([a-z][a-z0-9_]*)`,?\s+\(?0x([0-9A-F]{4})", t):
            out.append((os.path.relpath(p, RAIZ), m.group(1), int(m.group(2), 16)))
    return out


def malas():
    e = etiquetas()
    return [(p, n, a, e.get(n)) for p, n, a in citas() if e.get(n) != a]


if __name__ == "__main__":
    m = malas()
    for p, n, a, bien in m:
        print("%s: `%s`, 0x%04X -> %s" % (p, n, a, "no existe" if bien is None else "0x%04X" % bien))
    print("%d citas, %d mal" % (len(citas()), len(m)))
    sys.exit(1 if m else 0)
