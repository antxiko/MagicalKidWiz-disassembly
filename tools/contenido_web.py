#!/usr/bin/env python3
"""EL CONTENIDO de la web de esta ROM: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Todas las cifras de aqui estan medidas sobre esta ROM, con las herramientas
de tools/: CODIGO y DATOS los imprime tools/presupuesto.py (make sanity), sobre
los 32 KB del cartucho; INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py
(make densidad: "de N" rutinas, "N instrucciones, M comentarios"). tests/test_web.py
las vuelve a medir y falla si no cuadran.
"""

NOMBRE = "Magical Kid Wiz"
EDITOR = "Sony"
ANIO = 1986
REPOSITORIO = "https://github.com/antxiko/MagicalKidWiz-disassembly"
SHA1 = "087afebb16bfd96f465fb0d004326d55452bdd81"

CODIGO = 14650
DATOS = 18118
RUTINAS = 812
INSTRUCCIONES = 6881
COMENTARIOS = 2804


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Magical Kid Wiz</em> lo public&oacute; Sony en 1986 para MSX, en un cartucho de 32 KB programado por "
          "Seibu Kaihatsu. Todos los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de "
          "preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la ROM no se distribuye.",
    "en": "<em>Magical Kid Wiz</em> was published by Sony in 1986 for MSX, on a 32 KB cartridge programmed by Seibu "
          "Kaihatsu. All rights in the game remain with their holders. This is preservation, study and documentation "
          "work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Magical Kid Wiz - desensamblado comentado",
        claim="Wiz, un ni&ntilde;o mago, cruza tres rondas: 768 columnas de exterior que se desplazan, diez salas "
              "unidas por puertas que cambian de destino en cada ronda, una torre que sube con la pantalla y tres "
              "dragones, dos de ellos invisibles si no se vencen en orden. Al final de las dos primeras le espera "
              "una princesa que no lo es. Todas las im&aacute;genes las dibuja nuestro c&oacute;digo desde la ROM.",
        ficha=["Sony / Seibu Kaihatsu - <b>(c) 1986</b>",
               "Cartucho de <b>32 KB</b> sin mapper (cabecera en 0x4000)",
               "<b>MSX</b>", "Volcado <b>087afebb...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen la dibuja <b>nuestro propio c&oacute;digo desde la "
              "ROM</b>, y la demostraci&oacute;n la juega el cartucho en un Z80 escrito en Python; las pruebas hacen "
              "correr las rutinas del juego y comparan lo que dejan con lo dibujado. Las m&uacute;sicas, "
              "cotejadas con el PSG de openMSX.",
    ),
    "en": dict(
        titulo="Magical Kid Wiz - commented disassembly",
        claim="Wiz, a boy wizard, crosses three rounds: 768 columns of scrolling outdoors, ten rooms joined by doors "
              "that lead somewhere else in each round, a tower that climbs with the screen and three dragons, two "
              "of them invisible unless beaten in order. At the end of the first two a princess waits who is not one. Every picture "
              "is drawn from the ROM by our own code.",
        ficha=["Sony / Seibu Kaihatsu - <b>(c) 1986</b>",
               "<b>32 KB</b> cartridge, no mapper (header at 0x4000)",
               "<b>MSX</b>", "Dump <b>087afebb...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture is drawn <b>from the ROM by our own code</b>, "
              "and the demo is played by the cartridge on a Z80 written in Python; the tests run the game's "
              "routines and compare what they leave with what we draw. The music, checked against openMSX's PSG.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the controls, the zones of a round, the ten items, the prizes, the curses, lives and points",
      "los mandos, las zonas de una ronda, los diez objetos, los premios, las maldiciones, vidas y puntos"),
     ("THE-ROUNDS.html", "LAS-RONDAS.html", "The rounds", "Las rondas",
      "the three outdoor maps, the ten rooms, the tower, the dragon's hall and the exit, drawn from the ROM at 1:1",
      "los tres exteriores, las diez salas, la torre, la sala del drag&oacute;n y la salida, dibujados desde la ROM a 1:1"),
     ("THE-SPRITES.html", "LOS-DIBUJOS.html", "The sprites", "Los dibujos",
      "every sprite drawing of the ROM and the routine that puts it on screen",
      "todos los dibujos de sprite de la ROM y la rutina que pone cada uno en pantalla"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "nine tunes in MP3 and the sound engine", "nueve m&uacute;sicas en MP3 y el motor de sonido")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "invisible dragons, a princess who is not, tunes in unison, an extra life that depends on the score",
      "dragones invisibles, una princesa que no lo es, m&uacute;sicas al un&iacute;sono, una vida extra que "
      "depende de los puntos"),
     ("SECRETS.html", "SECRETOS.html", "Secrets and bugs", "Secretos y fallos",
      "the joystick cheat, 1-5-0 on the title, the test joystick and what the code does not quite do",
      "el truco de la palanca, el 1-5-0 del t&iacute;tulo, la palanca de pruebas y lo que el c&oacute;digo no "
      "acaba de hacer")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the interrupt, the map in RAM, the data formats, the tools and the open questions",
      "rehacer la ROM, la interrupci&oacute;n, el mapa en RAM, los formatos, las herramientas y las preguntas "
      "abiertas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "titulo.png"
