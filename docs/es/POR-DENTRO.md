# Por dentro

## Rehacer la ROM

La ROM no se distribuye. Con la tuya en la raíz como `wiz.rom` (32.768 bytes, sha1
`087afebb16bfd96f465fb0d004326d55452bdd81`):

```
make listado verify test
```

`make listado` genera `src/wiz.asm` a partir del recorrido del código y de las notas de `src/mano/`; `make verify` lo
ensambla con pasmo y comprueba que sale la ROM byte a byte; `make sanity` comprueba que no queda ni un byte sin
explicar. `make imagenes`, `make musica` y `make web` rehacen todo lo de esta web.

## Las cifras

14.650 bytes de código y 18.118 de datos, que suman los 32.768 del cartucho. 812 rutinas con nombre, 6.881
instrucciones, 2.804 con comentario: 40,7 %.

## El cartucho en la memoria

32 KB sin mapper, de 0x4000 a 0xBFFF. La cabecera ("AB" e INIT = 0x4010) está en 0x4000. INIT no vuelve: pone la
pila en 0xF300, copia la ranura del cartucho de la página 1 a la página 2 para tener los 32 KB a la vista
(`pagina2_cartucho`, 0x41F3), prepara el sonido y SCREEN 2 y escribe en H.TIMI un salto directo a
`interrupcion` (0x4A9A).

## El cuadro de juego

El trabajo se reparte en dos sitios:

- **La interrupción** (`interrupcion`, 0x4A9A), 60 veces por segundo: la cuenta de cuadros (0xC0DE) y, si la
  partida está en marcha, los movimientos: el objeto 5, el objeto que cruza, Wiz, el disparo, la bala enemiga, la
  bola del dragón y **uno solo de los cuatro enemigos en cada cuadro** (`mueve_enemigos`, 0x6073). El sonido
  (`toca_sonido`, 0x6DFF) suena siempre.
- **El bucle** (`bucle_del_juego`, 0x40A2) espera a la interrupción y hace el resto: pinta los sprites y el
  marcador, lee los botones y la pausa, mira los choques, la torre, las plataformas, la salida, el puente, el dragón y
  el TIME, y desplaza el mapa.

Los choques con los enemigos no se calculan siempre: `choques_de_sprites` (0x54E9) solo los mira si el VDP marca que
dos sprites se tocan (el bit 5 del registro de estado).

## La RAM

| dirección | qué |
|---|---|
| 0xC000 | la demostración en curso |
| 0xC003 | la ronda (0-2) |
| 0xC004 | Wiz: estado, Y, X... |
| 0xC00C | las vidas |
| 0xC013 | los cuatro enemigos, 16 bytes cada uno |
| 0xC05B | la M del truco |
| 0xC061 | cambia en cada final del juego ([Curiosidades](CURIOSIDADES.html)) |
| 0xC063-0xC068 | los puntos, una cifra por byte, de las decenas a las centenas de millar |
| 0xC069 | la zona (0-8) |
| 0xC077, 0xC078 | los dragones 1 y 2 vencidos |
| 0xC08F-0xC098 | cuántos hay de cada objeto (0-9); 0xC097, las llaves |
| 0xC0CE | los disparos hechos (el premio de los bloques) |
| 0xC0DE | la cuenta de cuadros, 16 bits |
| 0xC14F-0xC151 | los males: sin salto, el TIME a 4 veces, sin objetos |
| 0xC16B | la bala enemiga |
| 0xC17B | el mapa de la pantalla en RAM: 19 filas por 28 columnas (`pinta_mapa`, 0x4813) |
| 0xC3E6 | el TIME, 5 cifras |

Los nombres de la RAM que usa el listado están en `tools/wiz_datos.py`.

## Los formatos

Cada formato tiene su decodificador en `tools/` (`wiz_formatos.py`, `sprites.py`, `motor_musica.py`) y su prueba
en `tests/`, que compara lo
decodificado con lo que dejan las rutinas del cartucho corriendo en nuestro emulador:

- **El exterior**: cada ronda es una lista de 96 tramos (0x7A46) y cada tramo, 8 columnas de 19 casillas (0xA2F6);
  se monta como lo hace `desplaza_izquierda` (0x46FA), con los bloques y los cofres.
- **Las salas, la zona 1 y la zona 4**: un dibujo cada una sobre un mapa vacío; las puertas, en una tabla por
  ronda ([Las rondas](LAS-RONDAS.html)).
- **La torre**: filas de bloques que entran de abajo arriba (0x7C89) y cuatro plataformas (0x7CBC).
- **Los textos**: columna, fila y letras hasta 0xFF, con el alfabeto propio del juego.
- **Los sprites**: 64 dibujos de 16x16 cargados por `carga_sprites` (0x72B3) y cambiados según la zona
  ([Los dibujos](LOS-DIBUJOS.html)).
- **La música**: una cabecera de 7 bytes (0xFF y las listas de los tres canales) y una lista de bytes por canal ([La música](LA-MUSICA.html)).

## Las herramientas

| | qué hace |
|---|---|
| `tools/wiz_run.py` | el cartucho en un Z80 escrito en Python, con un VDP y la BIOS justa: los tests, el GIF y las comprobaciones |
| `tools/mapas.py`, `tools/pantallas.py` | los mapas y las pantallas, desde la ROM |
| `tools/sprites.py`, `tools/personajes.py` | los dibujos y los personajes, con las rutinas que los colocan traducidas a Python |
| `tools/gif_demo.py` | la demostración, jugada por el cartucho en `wiz_run` |
| `tools/gif_juego.py` | los enemigos y los dragones, jugados por el cartucho: una partida de verdad con la ronda y el sitio escritos en la RAM al entrar |
| `tools/musica.py`, `tools/motor_musica.py` | las músicas, con el motor del cartucho y un AY-3-8910 en Python |
| `tools/coteja_psg.py`, `tools/omsx_psg.tcl` | el cotejo de la música con openMSX |
| `tools/check_citas.py` | que cada rutina citada en estas páginas lleve su dirección de verdad |

## Preguntas abiertas

- **La Y 0xFF en la zona 1.** `usa_objeto9` (0x5126) da una vida extra si la Y de Wiz es 0xFF con el dragón vivo
  ([Secretos](SECRETOS.html)). Haciendo correr la rutina se comprueba que pasa con esa Y, pero no se ha comprobado si
  Wiz puede llegar a tenerla jugando.
