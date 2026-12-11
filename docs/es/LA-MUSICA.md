# La música

Nueve músicas, tocadas por el propio motor de sonido del cartucho en nuestro emulador y pasadas a MP3 con un
AY-3-8910 escrito en Python (`tools/musica.py` y `tools/motor_musica.py`). Los efectos de sonido no están. Las que
vuelven a empezar se oyen una vez entera y se apagan en 8 segundos más.

| | música | cuándo | duración | |
|---|---|---|---|---|
| 0x8749 | Exterior | la zona 0 (música 1 de la tabla 0x873D) | 864 cuadros, 14,4 s, y vuelta | <audio controls preload="none" src="../audio/01_exterior.mp3"></audio> |
| 0x8B1D | Las salas | la zona 2 (música 2) | la misma | <audio controls preload="none" src="../audio/02_salas.mp3"></audio> |
| 0x8B24 | La torre | la zona 3 (música 3) | la misma | <audio controls preload="none" src="../audio/03_zona3.mp3"></audio> |
| 0x8F8D | El enemigo grande | mientras vuela (música 4, `pide_enemigo_grande_ya`, 0x454D) | 84 cuadros, 1,4 s, y vuelta | <audio controls preload="none" src="../audio/04_enemigo_grande.mp3"></audio> |
| 0x8673 | El dragón | al ponerse en marcha (música 5, `arranca_el_jefe`, 0x42E2) | 448 cuadros, 7,5 s, y vuelta | <audio controls preload="none" src="../audio/05_jefe.mp3"></audio> |
| 0x8B4D | READY | antes de jugar, en cada entrada (0x409C) | 271 cuadros, 4,5 s | <audio controls preload="none" src="../audio/06_ready.mp3"></audio> |
| 0x8E59 | GAME OVER | sin vidas (0x41B2) | 77 cuadros, 1,3 s | <audio controls preload="none" src="../audio/08_game_over.mp3"></audio> |
| 0x8D2B | El final | tras los 100.000 puntos de la tercera ronda (0x6ABB) | 513 cuadros, 8,6 s, y vuelta | <audio controls preload="none" src="../audio/09_final.mp3"></audio> |
| 0x86BD | Ronda acabada | al llegar a la princesa (0x4E55) | 513 cuadros, 8,6 s | <audio controls preload="none" src="../audio/10_ronda_acabada.mp3"></audio> |

**Las salas y la torre no tienen música propia.** Las cabeceras de 0x8B1D y 0x8B24 son 7 bytes: los tres canales
apuntan a la misma lista, la segunda o la tercera de la música del exterior (0x8B88 y 0x89E6). Suenan las tres
voces al unísono, la misma nota en los tres canales.

## Cómo se coteja

Las nueve se tocaron también en openMSX con el propio cartucho (`tools/omsx_psg.tcl`, un Philips VG-8020 sin
ventana, pidiendo cada música con `suena`) y los registros del PSG escritos cuadro a cuadro se compararon con los de
nuestro motor (`tools/coteja_psg.py`, `make coteja-psg`): ningún registro distinto en 6.350 cuadros.
`tests/test_musica.py` vuelve a comparar con lo grabado (`tests/datos/psg_openmsx.txt`).

## El motor

`suena` (0x6EC8) pone en marcha una música o un efecto: el primer byte dice si es música (0xFF) o efecto (0x00), y
le siguen las direcciones de las listas de los tres canales. Un efecto guarda lo que tocaba el canal y lo devuelve
al acabar. Cada cuadro, la interrupción llama a `toca_sonido` (0x6DFF), y `toca_canal` (0x6E16) lee el byte
siguiente cuando acaba la nota: 0x0_ es un silencio, 0xF_ una orden, y el resto una nota, con la octava en la cifra
alta y la nota en la baja (los periodos, en 0x95CE). En la demostración la música va callada (0xC09A = 0).
