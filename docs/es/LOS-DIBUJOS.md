# Los dibujos

Todo lo que se mueve es un sprite de 16 x 16. Wiz son dos, el sombrero y el cuerpo; el enemigo grande, cuatro en
dos capas. Aquí están montados como los pone el VDP, con las capas, los colores y los dibujos que elige cada rutina
de pintar, pasadas a Python en `tools/personajes.py`. Cada cuadro es un estado distinto; los repetidos no salen.
`tests/test_personajes.py` hace correr cada rutina del cartucho en nuestro Z80 para todos los estados (más de 2.000
casos) y comprueba que la tabla de atributos y los dibujos que deja son estos.

Debajo de cada uno, un GIF jugado por el cartucho en nuestro emulador (`tools/gif_juego.py`): se empieza una partida
de verdad y, al llegar a `empieza_vida` (0x4065), se escribe en la RAM la ronda y el sitio; el resto lo hace el
cartucho. Wiz lleva la M del truco ([Secretos](SECRETOS.html)) para que no lo maten y se queda quieto. El tipo de
enemigo que nace lo elige `tipo_de_enemigo` (0x6494): en el exterior, el del tramo que entra por la derecha; en la
torre, el de su lista; y no nace ninguno mientras hay un enemigo grande o un dragón (0xC0F0).

Los dibujos están en la ROM en 0x9000 y 0x9400, y `carga_sprites` (0x72B3) los copia a la VRAM con los 18
primeros vueltos del revés (el dibujo | 0x80 es el mismo mirando al otro lado). Algunas escenas cambian casillas:
Wiz invencible (0xA84E), el enemigo grande (0xA94E), la torre (0xB862 y 0xB9AC) y el premio (0xA9CE).

## Wiz

[![](../imagenes/personajes/wiz_x3.png)](../imagenes/personajes/wiz.png)

`pinta_wiz` (0x6647): el sombrero en amarillo (0x0B) y el cuerpo 15 puntos más abajo, con el dibujo siguiente y el
color de 0xC152. De pie, andando, saltando (tres dibujos según la cuenta del salto, 0x0A y 0x1E), y la muerte en
tres pasos hasta que solo queda el sombrero.

[![](../imagenes/personajes/wiz_maldito_x3.png)](../imagenes/personajes/wiz_maldito.png)

Con una maldición, la túnica cambia de color: sin objetos, sin salto o con el paso lento (0x829A).

[![](../imagenes/personajes/wiz_invencible_x3.png)](../imagenes/personajes/wiz_invencible.png)

Con la llama (objeto 5), Wiz es fuego: `usa_objeto5` (0x522F) carga los 8 dibujos de 0xA84E en las casillas 0-7, y
`pinta_wiz_invencible` (0x675A) pone dos parejas en el mismo sitio, amarilla y roja, que cambian cada 4 cuadros.

## Los enemigos

`pinta_enemigo` (0x6546) pone un solo sprite, con el color de su tipo (0x825E) y un dibujo según el estado:
andando, muriendo (0x826B), subiendo, cayendo (0x8273) o saltando. Los golpes que aguantan son los de 0x8292 y los
puntos, los de 0x8282.

### Tipo 0

[![](../imagenes/personajes/enemigo_0_x3.png)](../imagenes/personajes/enemigo_0.png)

![](../imagenes/juego/enemigo_0.gif)

*Jugado por el cartucho: ronda 1, con el tramo 4 del exterior entrando por la derecha.*

Color rojo claro (0x09); aguanta 1 golpe y da 100 puntos.

### Tipo 1

[![](../imagenes/personajes/enemigo_1_x3.png)](../imagenes/personajes/enemigo_1.png)

![](../imagenes/juego/enemigo_1.gif)

*Jugado por el cartucho: ronda 1, con el tramo 34 del exterior entrando por la derecha.*

Color rojo oscuro (0x06); aguanta 2 golpes y da 100 puntos.

### Tipo 2

[![](../imagenes/personajes/enemigo_2_x3.png)](../imagenes/personajes/enemigo_2.png)

![](../imagenes/juego/enemigo_2.gif)

*Jugado por el cartucho: ronda 1, con el tramo 38 del exterior entrando por la derecha.*

Color azul oscuro (0x04); aguanta 10 golpes y da 300 puntos. Salta si Wiz está más abajo (`enemigo_salta_si`).

### Tipo 3

[![](../imagenes/personajes/enemigo_3_x3.png)](../imagenes/personajes/enemigo_3.png)

![](../imagenes/juego/enemigo_3.gif)

*Jugado por el cartucho: ronda 1, con el tramo 29 del exterior entrando por la derecha.*

Color blanco (0x0F); aguanta 2 golpes y da 120 puntos.

### Tipo 4

[![](../imagenes/personajes/enemigo_4_x3.png)](../imagenes/personajes/enemigo_4.png)

![](../imagenes/juego/enemigo_4.gif)

*Jugado por el cartucho: ronda 2, con el tramo 62 del exterior entrando por la derecha.*

Color morado (0x0D); aguanta 3 golpes y da 150 puntos. Es el que se puede atrapar: al tocarlo, Wiz se lo lleva consigo (estado 0x0A, dibujado junto a él por `pinta_atrapado`, 0x6741, en morado) y lo lanza con la media luna o el estallido.

### Tipo 5

[![](../imagenes/personajes/enemigo_5_x3.png)](../imagenes/personajes/enemigo_5.png)

![](../imagenes/juego/enemigo_5.gif)

*Jugado por el cartucho: ronda 3, con el tramo 24 del exterior entrando por la derecha.*

Color azul oscuro (0x04); aguanta 1 golpe y da 100 puntos. Anda con cuatro dibujos (tabla 0x8279).

### Tipo 6

[![](../imagenes/personajes/enemigo_6_x3.png)](../imagenes/personajes/enemigo_6.png)

![](../imagenes/juego/enemigo_6.gif)

*Jugado por el cartucho: ronda 1, con el tramo 68 del exterior entrando por la derecha.*

Color blanco (0x0F); aguanta 1 golpe y da 200 puntos. Sube y baja en ola con la tabla 0x821E.

### Tipo 7

[![](../imagenes/personajes/enemigo_7_x3.png)](../imagenes/personajes/enemigo_7.png)

![](../imagenes/juego/enemigo_7.gif)

*Jugado por el cartucho en la torre de la ronda 2 (en la 1 solo nacen pasada la altura 0x50).*

Color azul claro (0x05); aguanta 1 golpe y da 200 puntos. Sube y baja en ola con la tabla 0x823E.

### En la torre

[![](../imagenes/personajes/enemigos_zona3_x3.png)](../imagenes/personajes/enemigos_zona3.png)

En la zona 3, `carga_sprites_pedidos` (0x4347) cambia los dibujos de los tipos 0, 1 y 7 por los de 0xB862, y el
del enemigo muerto por el de 0xB9AC.

### El enemigo grande

[![](../imagenes/personajes/grande_x3.png)](../imagenes/personajes/grande.png)

Sale en el exterior cuando un tramo lleva el bit 4 y no hay enemigos cerca, con su propia música
(`pide_enemigo_grande`, 0x452F). Vuela, cambia de sentido al azar y suelta balas. `pinta_enemigo_grande` (0x64AB)
pone dos parejas en el mismo sitio: la de arriba en la lista, en negro, recorta a la de color. El tercer cuadro es
el de morir.

![](../imagenes/juego/enemigo_grande.gif)

*Jugado por el cartucho: ronda 1, tramo 32, que lleva el bit 4.*

### Los dragones y su bola

Los dragones no son sprites: son casillas del mapa (ver [Las rondas](LAS-RONDAS.html)), que `pinta_jefe` (0x6DB4)
pinta según su estado. Jugados por el cartucho en la ronda 1, con Wiz quieto en la puerta por la que entra:

![](../imagenes/juego/dragon_1.gif)

*El primero, en la zona 1.*

![](../imagenes/juego/dragon_2.gif)

*El segundo, en la sala 9, con el primero vencido (0xC077 = 1; si no, sería invisible).*

![](../imagenes/juego/dragon_3.gif)

*El tercero, en la zona 4, con los dos anteriores vencidos.*

Lo que lanzan sí es un sprite:

[![](../imagenes/personajes/bola_x3.png)](../imagenes/personajes/bola.png)

Dos sprites en el mismo sitio, amarillo oscuro y rojo (`pinta_bola_jefe`, 0x6DA3). El dragoncito del objeto 6
usa el mismo dibujo en uno de sus estados.

## Los objetos que se mueven

[![](../imagenes/personajes/objeto5_x3.png)](../imagenes/personajes/objeto5.png)

El dragoncito del objeto 6 (`pinta_objeto5`, 0x442B): junto a Wiz, a un lado o al otro, y persiguiendo enemigos.

[![](../imagenes/personajes/cruza_x3.png)](../imagenes/personajes/cruza.png)

El objeto que cruza la pantalla en el exterior (`pinta_objeto_que_cruza`, 0x5D84): dos sprites grises, uno a 14
puntos del otro. Sale cuando Wiz anda y las decenas del TIME están a 0 (`pide_objeto_que_cruza`, 0x45BE), y Wiz
lo empuja.

[![](../imagenes/personajes/disparos_x3.png)](../imagenes/personajes/disparos.png)

Los disparos de Wiz (`pinta_disparo`, 0x4615): el normal, el de la media luna, el de la gema y el que se apaga.

[![](../imagenes/personajes/balas_x3.png)](../imagenes/personajes/balas.png)

Las balas de los enemigos, tipos 0 a 4 (`pinta_bala_enemiga`, 0x465E): la que mata, las tres maldiciones y la que
deja quieto.

[![](../imagenes/personajes/premios_x3.png)](../imagenes/personajes/premios.png)

Los ocho premios de los bloques (`pinta_premio`, 0x4BBD): cada uno se copia a la casilla 58 cuando sale.

[![](../imagenes/personajes/marcador_x3.png)](../imagenes/personajes/marcador.png)

Las vidas de reserva y la vida extra que cae (el mismo sombrero, `pinta_vidas`, 0x715A, y `pinta_vida_extra`,
0x42C1), y el cursor del objeto elegido (`pinta_cursor_objeto`, 0x450A).

## Todos los dibujos de la ROM

[![](../imagenes/sprites_x3.png)](../imagenes/sprites.png)

Los 69 dibujos de 16 x 16 de la ROM, en el orden de la tabla, 16 por fila, cada uno en el color que le pone su
rutina (en blanco si depende del tipo). La tabla dice dónde está cada uno, en qué casilla lo deja la carga y quién
lo pone; `tests/test_sprites.py` comprueba que el byte del código o de la tabla que lo elige vale lo que se dice.

| n | ROM | casilla | quien |
|---|---|---|---|
| 0 | 0x9000 | 0 | el sombrero de Wiz de pie y andando, paso 1 (pinta_wiz (0x6647)) |
| 1 | 0x9020 | 1 | su cuerpo (dibujo + 4, 15 puntos mas abajo, color 0xC152) |
| 2 | 0x9040 | 2 | el sombrero de Wiz andando, paso 2 |
| 3 | 0x9060 | 3 | su cuerpo |
| 4 | 0x9080 | 4 | el sombrero de Wiz saltando, al principio (cuenta < 0x0A) |
| 5 | 0x90A0 | 5 | su cuerpo |
| 6 | 0x90C0 | 6 | el sombrero de Wiz saltando (cuenta 0x0A-0x1D) y cayendo |
| 7 | 0x90E0 | 7 | su cuerpo |
| 8 | 0x9100 | 8 | el sombrero de Wiz al final del salto (cuenta >= 0x1E) |
| 9 | 0x9120 | 9 | su cuerpo |
| 10 | 0x9140 | 10 | enemigos de tipo 0, 1 y 7 andando, paso 1, y los de tipo 0 y 1 cayendo (pinta_enemigo (0x6546)) |
| 11 | 0x9160 | 11 | los mismos, paso 2 |
| 12 | 0x9180 | 12 | el disparo del objeto 1 (pinta_disparo, 0x4615) |
| 13 | 0x91A0 | 13 | un enemigo muerto (tabla 0x826B, tipos 0-4 y 7) |
| 14 | 0x91C0 | 14 | el enemigo atrapado junto a Wiz (pinta_atrapado, 0x6741); los enemigos subiendo (estados 4-5, salvo el tipo 3) y el de tipo 4 cayendo |
| 15 | 0x91E0 | 15 | el objeto 5 que sigue a los enemigos (pinta_objeto5, 0x442B) |
| 16 | 0x9200 | 16 | enemigo de tipo 2 andando, paso 1, y cayendo; cualquier enemigo saltando (estados 8-9) |
| 17 | 0x9220 | 17 | el mismo, paso 2 |
| 18 | 0x9240 | 18 | el objeto que cruza, izquierda (pinta_objeto_que_cruza, 0x5D84) |
| 19 | 0x9260 | 19 | el objeto que cruza, derecha |
| 20 | 0x9280 | 20 | enemigo de tipo 6 (sube y baja con la tabla 0x821E) |
| 21 | 0x92A0 | 21 | el mismo, el otro dibujo |
| 22 | 0x92C0 | 22 | enemigo de tipo 3 andando y cayendo |
| 23 | 0x92E0 | 23 | enemigo de tipo 3 subiendo (estados 4-5) |
| 24 | 0x9300 | 24 | el cursor del objeto elegido (pinta_cursor_objeto, 0x450A) |
| 25 | 0x9320 | 25 | las vidas (pinta_vidas, 0x715A) y la vida extra que cae (0x42C1) |
| 26 | 0x9340 | 26 | el sombrero de Wiz muerto, cuenta >= 0x10 |
| 27 | 0x9360 | 27 | su cuerpo |
| 28 | 0x9380 | 28 | el sombrero de Wiz muerto, cuenta 0x0A-0x0F y al final |
| 29 | 0x93A0 | 29 | su cuerpo |
| 30 | 0x93C0 | 30 | el sombrero de Wiz muerto, cuenta 1-9 |
| 31 | 0x93E0 | 31 | su cuerpo |
| 32 | 0x9400 | 50 | enemigo de tipo 5, dibujos 1-4 (tabla 0x8279) |
| 33 | 0x9420 | 51 | - |
| 34 | 0x9440 | 52 | - |
| 35 | 0x9460 | 53 | - |
| 36 | 0x9480 | 54 | la bola del jefe (pinta_bola_jefe, 0x6DA3) y el objeto 5 en estado 3 |
| 37 | 0x94A0 | 55 | su otra mitad |
| 38 | 0x94C0 | 56 | el objeto 5 junto a Wiz, a un lado |
| 39 | 0x94E0 | 57 | al otro lado |
| 40 | 0x9500 | 58 | la casilla del premio (pinta_premio la llena desde 0xA9CE) |
| 41 | 0x9520 | 59 | el disparo del objeto 9 (tipo 5) |
| 42 | 0x9540 | 60 | enemigo de tipo 4 (el que se puede atrapar) |
| 43 | 0x9560 | 61 | el disparo de Wiz y la bala de los enemigos |
| 44 | 0x9580 | 62 | la bala de tipo 1-4: las maldiciones y la que deja quieto (color 0x829A) |
| 45 | 0x95A0 | 63 | el disparo que se apaga (cuenta de 0xC168) |
| 46-53 | 0xA84E | 0 | Wiz invencible, 8 dibujos en las casillas 0-7 (pinta_wiz_invencible, 0x675A: 4 de 16 x 16, dos parejas que se alternan cada 4 cuadros) |
| 54-57 | 0xA94E | 18 | el enemigo grande, 4 dibujos en 18-21 (pinta_enemigo_grande, 0x64AB: dos capas de dos de alto en el mismo sitio, la de 18-19 en negro) |
| 58-65 | 0xA9CE | 58 | los 8 premios de los bloques, uno cada vez en la casilla 58 |
| 66-67 | 0xB862 | 10 | en la zona 3, los enemigos de tipo 0, 1 y 7 |
| 68 | 0xB9AC | 13 | en la zona 3, el enemigo muerto |
