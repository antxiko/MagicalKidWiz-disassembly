# Magical Kid Wiz - desensamblado
#
# El orden de las cosas: trazar el flujo -> generar el listado -> comprobar que
# vuelve a dar la ROM byte a byte -> las comprobaciones que el reensamblado NO
# cubre.
#
# La ROM no se distribuye: hace falta en la raiz como wiz.rom, y
# `make comprueba` verifica su sha256.

JUEGO    = wiz
ROM      = $(JUEGO).rom
SHA      = 729b829d15d05507a48f65e227a5a212121c0c8b866d8d934af97934323c055a
SRC      = src
WORK     = work
ORG      = 0x4000
TITULO   = Magical Kid Wiz - Sony (1986) - MSX - ROM de 32 KB en 0x4000

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Magical Kid Wiz (Sony, 1986) para MSX, 32768 bytes."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     shasum -a 256 $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | shasum -a 256 -c -

# El trazado sigue el flujo desde los puntos de entrada. Los que no se pueden
# deducir estaticamente -destinos de saltos indirectos- estan declarados en el
# .entries, cada uno con su justificacion.
$(WORK)/$(JUEGO).trace.json: $(ROM) $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).nocode
	python3 tools/z80trace.py $(ROM) $(ORG) $(SRC)/$(JUEGO).entries \
	        $(WORK)/$(JUEGO) $(SRC)/$(JUEGO).nocode

trace: $(WORK)/$(JUEGO).trace.json

listado: $(WORK)/$(JUEGO).trace.json $(SRC)/$(JUEGO).notes
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json \
	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"

# Las notas: lo escrito a mano (src/mano/*.mano, juntas en src/wiz.mano) mas lo que tools/anota.py anota solo
# (variables, campos de objeto, llamadas con nombre y parametros). Hace falta el listado de antes.
notas: $(WORK)/$(JUEGO).trace.json $(wildcard $(SRC)/mano/*.mano)
	cat $(SRC)/mano/*.mano > $(SRC)/$(JUEGO).mano
	cp $(SRC)/$(JUEGO).mano $(SRC)/$(JUEGO).notes
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json 	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"
	python3 tools/anota.py --escribe
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json 	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"

# La prueba que decide si el desensamblado es fiable: el listado da la ROM.
verify: $(SRC)/$(JUEGO).asm $(ROM)
	@sh tools/verify_build.sh $(SRC)/$(JUEGO).asm $(ROM) $(ORG)

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como
# codigo. El binario sale identico igual, porque los bytes no cambian; lo unico
# que cambia es lo que decimos de ellos.
sanity: $(WORK)/$(JUEGO).trace.json
	@echo "=================================================================="
	@echo " ningun byte declarado como datos puede salir como codigo"
	@echo "=================================================================="
	@python3 tools/check_trace.py $(WORK)/$(JUEGO).trace.json $(SRC)/$(JUEGO).nocode
	@python3 tools/check_datos_como_codigo.py $(WORK) $(SRC)
	@echo "=================================================================="
	@echo " ningun punto de entrada puede caer dentro de una zona de datos"
	@echo "=================================================================="
	@python3 tools/check_entradas.py $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).notes \
	        $(SRC)/$(JUEGO).nocode
	@echo "=================================================================="
	@echo " ni un byte del cartucho sin asignar"
	@echo "=================================================================="
	@python3 tools/presupuesto.py $(WORK) $(SRC)

densidad:
	@python3 tools/densidad.py $(SRC)/$(JUEGO).asm

PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe

test:
	@echo "=================================================================="
	@echo " Tests"
	@echo "=================================================================="
	@$(PYIMG) -m unittest discover -s tests -v

clean:
	rm -rf $(WORK)/$(JUEGO).trace.json $(WORK)/$(JUEGO).blocks

.PHONY: all comprueba notas trace listado verify sanity test densidad clean

# ---------------------------------------------------------------------------
# Lo que sale de ejecutar la ROM, y la web
# ---------------------------------------------------------------------------
# Necesitan PIL, numpy y lameenc: el python de Programs.

imagenes:
	$(PYIMG) tools/pantallas.py docs/imagenes
	$(PYIMG) tools/mapas.py docs/imagenes
	$(PYIMG) tools/sprites.py docs/imagenes
	$(PYIMG) tools/personajes.py docs/imagenes
	$(PYIMG) tools/gif_demo.py docs/imagenes/demo.gif 3000
	$(PYIMG) tools/gif_juego.py docs/imagenes/juego

musica:
	$(PYIMG) tools/musica.py todas docs/audio

# Las musicas contra el PSG de openMSX (sin ventana): tests/datos/psg_openmsx.txt
coteja-psg:
	$(PYIMG) tools/coteja_psg.py --omsx

# La web: en el repositorio solo van las paginas en markdown; GitHub Pages las
# convierte con Jekyll (tools/jekyll.py escribe su configuracion y plantillas).
# La portada la monta make_web.py con lo de tools/contenido_web.py.
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	$(PYIMG) tools/jekyll.py docs
	$(PYIMG) tools/make_web.py docs/imagenes docs/index.html en
	$(PYIMG) tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	$(PYIMG) tools/check_enlaces.py $(WORK)/_site

.PHONY: imagenes musica coteja-psg web
