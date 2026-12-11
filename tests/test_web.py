"""Lo que tiene que cumplir la web (docs/): las cifras de contenido_web son las del listado de ahora, la portada las
lleva, las dos lenguas tienen las mismas paginas, todo lo que enlazan existe, no se nombra otro juego de la serie, las
tablas generadas son las de la ROM, cada rutina citada lleva su direccion y estan las musicas."""
import glob
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(RAIZ, "docs")
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import contenido_web as C  # noqa: E402

OTROS_JUEGOS = (
    "Tennis", "Pitfall", "Temptations", "Stardust", "Ale Hop", "Colt 36", "Antarctic", "Athletic Land",
    "Monkey Academy", "F-1 Spirit", "Pippols", "Time Pilot", "Frogger", "Super Cobra", "Billiards", "Mahjong",
    "Hyper Rally", "Nemesis", "Demonia", "Cabbage", "Hole in One", "Casio World Open", "3D Golf", "Konami's Baseball",
    "Yie Ar Kung-Fu", "King's Valley", "Sky Jaguar", "Mopi Ranger", "War in Middle Earth", "Ping Pong", "Road Fighter",
    "Hyper Sports", "Hyper Olympic", "Goonies", "Knightmare", "Twin Bee", "Circus Charlie", "Comic Bakery",
    "Magical Tree", "King Kong", "Vampire Killer", "Q*bert", "Quarth", "Metal Gear", "Space Manbow", "Salamander",
    "Parodius", "Usas", "Galious", "Goemon", "Hinotori", "Shalom", "Rastan", "Dunk Shot", "Pennant", "Game Master",
    "Synthesizer", "Majutsushi", "Pooyan", "Malaya", "Bosconian", "Alcazar", "Higemaru", "Golvellius", "Snatcher",
    "Lupin", "Elevator Action", "Pony Canyon", "Quinpl", "Nyancle", "Gryzor", "Contra", "Choro", "Crusader",
    "Trueno", "Tetris", "Mutan Zone", "Nuclear Bowls", "Bit2", "Vaxol", "Heart Soft", "Eggerland", "Puyo", "Gorby",
    "Pipeline", "HAL",
)


def lee(ruta):
    with open(ruta, encoding="utf-8") as f:
        return f.read()


def paginas():
    return glob.glob(os.path.join(DOCS, "*.md")) + glob.glob(os.path.join(DOCS, "es", "*.md"))


def mil(n, sep):
    return f"{n:,}".replace(",", sep)


class TestWeb(unittest.TestCase):
    def test_las_cifras_son_las_del_listado(self):
        """densidad.py sobre el listado de ahora: si cambia y no se rehace contenido_web, esto falla."""
        out = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"),
                              os.path.join(RAIZ, "src", "wiz.asm")], capture_output=True, text=True).stdout
        self.assertIn("0 rutinas por debajo del 10 %%, de %d" % C.RUTINAS, out)
        self.assertIn("%d instrucciones, %d comentarios" % (C.INSTRUCCIONES, C.COMENTARIOS), out)
        self.assertGreaterEqual(100.0 * C.COMENTARIOS / C.INSTRUCCIONES, 40.0)

    def test_la_suma_de_bytes_da_el_cartucho(self):
        self.assertEqual(C.CODIGO + C.DATOS, 32768)
        if not os.path.exists(os.path.join(RAIZ, "work", "wiz.trace.json")):
            self.skipTest("sin work/wiz.trace.json (make trace)")
        out = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "presupuesto.py"),
                              os.path.join(RAIZ, "work"), os.path.join(RAIZ, "src")],
                             capture_output=True, text=True).stdout
        self.assertRegex(out, r"codigo trazado\s+%d\b" % C.CODIGO)
        self.assertRegex(out, r"datos identificados\s+%d\b" % C.DATOS)

    def test_la_portada_lleva_las_cifras(self):
        en, es = os.path.join(DOCS, "index.html"), os.path.join(DOCS, "es", "index.html")
        if not os.path.exists(en):
            self.skipTest("sin docs/index.html (make web)")
        en, es = lee(en), lee(es)
        for v in (mil(C.RUTINAS, ","), mil(C.CODIGO, ","), mil(C.DATOS, ","), C.densidad("en") + "%"):
            self.assertIn("<b>%s</b>" % v, en)
        for v in (mil(C.RUTINAS, "."), mil(C.CODIGO, "."), mil(C.DATOS, "."), C.densidad("es") + " %"):
            self.assertIn("<b>%s</b>" % v, es)

    def test_las_cifras_de_las_paginas(self):
        for p, sep, dec in ((os.path.join(DOCS, "UNDER-THE-HOOD.md"), ",", C.densidad("en") + " %"),
                            (os.path.join(DOCS, "es", "POR-DENTRO.md"), ".", C.densidad("es") + " %")):
            t = lee(p)
            for v in (mil(C.CODIGO, sep), mil(C.DATOS, sep), "%d" % C.RUTINAS, mil(C.INSTRUCCIONES, sep),
                      mil(C.COMENTARIOS, sep), dec):
                self.assertIn(v, t, "%s: %s" % (p, v))

    def test_las_dos_lenguas_tienen_las_mismas_paginas(self):
        en = sorted(os.path.basename(p) for p in glob.glob(os.path.join(DOCS, "*.md")))
        es = sorted(os.path.basename(p) for p in glob.glob(os.path.join(DOCS, "es", "*.md")))
        self.assertEqual(len(en), len(es))
        self.assertEqual(len(en), sum(len(b) for b in C.PAGINAS))
        for bloque in C.PAGINAS:
            for en_p, es_p, *_ in bloque:
                self.assertIn(en_p.replace(".html", ".md"), en)
                self.assertIn(es_p.replace(".html", ".md"), es)

    def test_lo_enlazado_existe(self):
        for p in paginas():
            base = os.path.dirname(p)
            for m in re.finditer(r"\]\(([^)#]+)\)|src=\"([^\"]+)\"", lee(p)):
                u = m.group(1) or m.group(2)
                if u.startswith("http"):
                    continue
                if u.endswith(".html"):
                    u = u[:-5] + ".md"
                self.assertTrue(os.path.exists(os.path.normpath(os.path.join(base, u))), "%s -> %s" % (p, u))

    def test_no_se_nombra_otro_juego_de_la_serie(self):
        fuera = [os.path.join(RAIZ, f) for f in ("README.md", "README.es.md", "LICENSE", "AVISO-LEGAL.md",
                                                 "LEGAL-NOTICE.md", ".recomp.json")]
        fuera += [os.path.join(RAIZ, "tools", f) for f in ("contenido_web.py", "make_web.py", "jekyll.py",
                                                            "estilo_web.py")]
        fuera += [p for p in (os.path.join(DOCS, "index.html"), os.path.join(DOCS, "es", "index.html"))
                  if os.path.exists(p)]
        for p in paginas() + fuera:
            t = lee(p)
            for j in OTROS_JUEGOS:
                self.assertIsNone(re.search(r"\b%s\b" % re.escape(j), t), "%s nombra a %s" % (p, j))

    def test_cada_imagen_reducida_tiene_su_real(self):
        import struct

        def tam(ruta):
            with open(ruta, "rb") as f:
                return struct.unpack(">II", f.read(24)[16:24])      # la cabecera IHDR del PNG
        for p in glob.glob(os.path.join(DOCS, "imagenes", "**", "*_x[23].png"), recursive=True):
            k = int(p[-5])
            (aw, ah), (bw, bh) = tam(p[:-7] + ".png"), tam(p)
            self.assertEqual((bw, bh), (k * aw, k * ah), p)

    def test_las_tablas_son_las_de_la_rom(self):
        import sprites
        import wiz_formatos as W
        rom = open(os.path.join(RAIZ, "wiz.rom"), "rb").read()
        for idioma, rondas, dibujos in (("en", "THE-ROUNDS.md", "THE-SPRITES.md"),
                                        ("es", "es/LAS-RONDAS.md", "es/LOS-DIBUJOS.md")):
            self.assertIn(W.tabla_puertas(rom, idioma).strip(), lee(os.path.join(DOCS, rondas)))
            self.assertIn(sprites.tabla_md(idioma).strip(), lee(os.path.join(DOCS, dibujos)))

    def test_cada_rutina_citada_lleva_su_direccion(self):
        import check_citas
        self.assertEqual(check_citas.malas(), [])

    def test_los_gif_jugados_estan_en_las_dos_lenguas(self):
        gifs = sorted(os.path.basename(p) for p in glob.glob(os.path.join(DOCS, "imagenes", "juego", "*.gif")))
        self.assertEqual(len(gifs), 12)
        for g in gifs:
            for p in (os.path.join(DOCS, "THE-SPRITES.md"), os.path.join(DOCS, "es", "LOS-DIBUJOS.md")):
                self.assertIn("juego/" + g, lee(p))

    def test_las_musicas_estan(self):
        import musica
        for _, _, f, *_ in musica.PIEZAS:
            self.assertTrue(os.path.exists(os.path.join(DOCS, "audio", f)), f)
            for p in (os.path.join(DOCS, "THE-MUSIC.md"), os.path.join(DOCS, "es", "LA-MUSICA.md")):
                self.assertIn(f, lee(p))


if __name__ == "__main__":
    unittest.main()
