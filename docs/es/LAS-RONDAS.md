# Las rondas

Todo lo de esta página lo dibuja nuestro código desde la ROM (`tools/mapas.py`), a 8 puntos por casilla, con los
patrones y colores que carga el cartucho. `tests/test_formatos.py` coteja cada rejilla con la que deja el
cartucho ejecutado en nuestro Z80, y `tests/test_pantallas.py` cada imagen con la pantalla que pintan sus rutinas,
píxel a píxel. Se ve lo que sale en la pantalla: las columnas 2 a 29 del mapa de 32 (`pinta_mapa`, 0x4813).

## El exterior

Cada ronda empieza en el exterior: 96 tramos de 8 columnas (0x7A46, una lista de 0xC1 bytes por ronda; cada tramo
es un número de dibujo y un byte con bits de lo que lleva). Son 768 columnas de 19 casillas que se desplazan con
Wiz, una columna cada 8 puntos (`pide_desplazar`, 0x4F7B). Aquí están enteras, en seis tiras de 128 columnas a
tamaño real; cada título enlaza también la ronda de una pieza (6.144 x 152).

Los bloques que se rompen y los cofres van en una de dos filas que el cartucho elige al azar al entrar la columna:
los bloques en la 4 o la 13 (`prepara_bloque`, 0x48C4) y los cofres en la 7 o la 16 (`pon_cofre`, 0x4987). En los
mapas van en la de arriba. La casilla 0xBF que aparece a veces en la fila 9 la pone `casillas_bf` (0x469F), también
al azar, y no se dibuja.

### Ronda 1 ([entera](../imagenes/exterior_ronda1.png))

![](../imagenes/exterior_ronda1_1.png)
![](../imagenes/exterior_ronda1_2.png)
![](../imagenes/exterior_ronda1_3.png)
![](../imagenes/exterior_ronda1_4.png)
![](../imagenes/exterior_ronda1_5.png)
![](../imagenes/exterior_ronda1_6.png)

### Ronda 2 ([entera](../imagenes/exterior_ronda2.png))

![](../imagenes/exterior_ronda2_1.png)
![](../imagenes/exterior_ronda2_2.png)
![](../imagenes/exterior_ronda2_3.png)
![](../imagenes/exterior_ronda2_4.png)
![](../imagenes/exterior_ronda2_5.png)
![](../imagenes/exterior_ronda2_6.png)

### Ronda 3 ([entera](../imagenes/exterior_ronda3.png))

![](../imagenes/exterior_ronda3_1.png)
![](../imagenes/exterior_ronda3_2.png)
![](../imagenes/exterior_ronda3_3.png)
![](../imagenes/exterior_ronda3_4.png)
![](../imagenes/exterior_ronda3_5.png)
![](../imagenes/exterior_ronda3_6.png)

Las tres puertas del exterior están en los tramos 0x1E (las salas), 0x3A (la zona 1) y 0x5C (la torre)
(`mira_puerta`, 0x52F8).

## La zona 1, el primer dragón

[![](../imagenes/zona1_x2.png)](../imagenes/zona1.png)

El dibujo 0xB9CC (`entra_zona1`, 0x5431) con su puerta, la 0x32, y el dragón: un bloque de 6 x 6 casillas
(`pinta_jefe`, 0x6DB4) con la cara de 0x9946 en verde (0xC0, tabla 0x8266). Mientras no se le venza, sale al
entrar; vencido, deja su cofre con la llave hasta que se coge.

## Las diez salas

Las mismas en las tres rondas, con las puertas en el mismo sitio (0x7E21, una lista por ronda): cada sala es un
dibujo de 19 filas a dos casillas por byte (0xAACE + n x 0x10A), sus paredes (0xB832 o 0xB84A, según la sala), su
cofre (0x811C), su plataforma, que va y viene (0x813A), y sus enemigos (0x7D81). La sala 9 tiene el segundo
dragón, en azul claro (0x70).

[![](../imagenes/sala_0_x2.png)](../imagenes/sala_0.png)
[![](../imagenes/sala_1_x2.png)](../imagenes/sala_1.png)
[![](../imagenes/sala_2_x2.png)](../imagenes/sala_2.png)
[![](../imagenes/sala_3_x2.png)](../imagenes/sala_3.png)
[![](../imagenes/sala_4_x2.png)](../imagenes/sala_4.png)
[![](../imagenes/sala_5_x2.png)](../imagenes/sala_5.png)
[![](../imagenes/sala_6_x2.png)](../imagenes/sala_6.png)
[![](../imagenes/sala_7_x2.png)](../imagenes/sala_7.png)
[![](../imagenes/sala_8_x2.png)](../imagenes/sala_8.png)
[![](../imagenes/sala_9_x2.png)](../imagenes/sala_9.png)

Lo que cambia de una ronda a otra es a dónde lleva cada puerta: de las 48 puertas de dentro, ninguna lleva al mismo
sitio en las tres. La tabla sale de la ROM (`puertas_ronda` y `tabla_puertas` de `tools/wiz_formatos.py`); la
posición es la columna y la fila de la casilla de arriba a la izquierda de la puerta en el mapa.

| puerta | en | ronda 1 | ronda 2 | ronda 3 |
|---|---|---|---|---|
| sala 0, 0x01 | 4, 3 | exterior | sala 0, puerta 0x03 | exterior |
| sala 0, 0x02 | 19, 3 | sala 0, puerta 0x04 | sala 0, puerta 0x03 | sala 5, puerta 0x1E |
| sala 0, 0x03 | 3, 14 | sala 1, puerta 0x08 | exterior | sala 7, puerta 0x27 |
| sala 0, 0x04 | 27, 14 | sala 0, puerta 0x01 | sala 1, puerta 0x05 | sala 3, puerta 0x14 |
| sala 1, 0x05 | 8, 3 | exterior | exterior | sala 1, puerta 0x05 |
| sala 1, 0x06 | 15, 3 | sala 0, puerta 0x02 | sala 1, puerta 0x0A | torre |
| sala 1, 0x07 | 7, 9 | sala 0, puerta 0x02 | exterior | sala 3, puerta 0x15 |
| sala 1, 0x08 | 26, 9 | sala 0, puerta 0x03 | sala 2, puerta 0x0D | sala 1, puerta 0x0A |
| sala 1, 0x09 | 5, 15 | sala 2, puerta 0x0F | sala 0, puerta 0x03 | sala 7, puerta 0x26 |
| sala 1, 0x0A | 8, 15 | sala 7, puerta 0x25 | sala 0, puerta 0x04 | sala 1, puerta 0x08 |
| sala 1, 0x0B | 11, 15 | exterior | sala 2, puerta 0x0F | exterior |
| sala 2, 0x0C | 6, 7 | sala 3, puerta 0x12 | sala 1, puerta 0x08 | sala 0, puerta 0x01 |
| sala 2, 0x0D | 22, 5 | sala 2, puerta 0x0C | sala 1, puerta 0x05 | sala 4, puerta 0x17 |
| sala 2, 0x0E | 26, 5 | sala 0, puerta 0x02 | sala 0, puerta 0x01 | sala 6, puerta 0x24 |
| sala 2, 0x0F | 4, 14 | sala 1, puerta 0x09 | sala 3, puerta 0x15 | sala 5, puerta 0x19 |
| sala 2, 0x10 | 27, 14 | sala 1, puerta 0x08 | sala 8, puerta 0x29 | sala 5, puerta 0x1D |
| sala 3, 0x11 | 18, 15 | sala 1, puerta 0x08 | sala 4, puerta 0x18 | sala 8, puerta 0x29 |
| sala 3, 0x12 | 27, 1 | sala 2, puerta 0x0C | sala 2, puerta 0x0C | sala 8, puerta 0x2B |
| sala 3, 0x13 | 3, 15 | sala 4, puerta 0x17 | sala 2, puerta 0x0C | sala 8, puerta 0x2A |
| sala 3, 0x14 | 27, 15 | sala 3, puerta 0x15 | sala 2, puerta 0x0C | sala 3, puerta 0x13 |
| sala 3, 0x15 | 3, 2 | sala 3, puerta 0x15 | sala 2, puerta 0x0C | sala 1, puerta 0x07 |
| sala 4, 0x16 | 18, 5 | exterior | sala 8, puerta 0x28 | sala 9, puerta 0x2C |
| sala 4, 0x17 | 3, 9 | sala 3, puerta 0x13 | sala 5, puerta 0x19 | sala 2, puerta 0x0F |
| sala 4, 0x18 | 19, 9 | sala 5, puerta 0x19 | sala 9, puerta 0x2C | sala 2, puerta 0x0F |
| sala 5, 0x19 | 5, 9 | sala 4, puerta 0x18 | sala 0, puerta 0x01 | sala 5, puerta 0x1F |
| sala 5, 0x1A | 20, 9 | torre | exterior | sala 0, puerta 0x01 |
| sala 5, 0x1B | 23, 9 | sala 6, puerta 0x20 | sala 6, puerta 0x20 | exterior |
| sala 5, 0x1C | 26, 9 | sala 4, puerta 0x17 | sala 6, puerta 0x22 | torre |
| sala 5, 0x1D | 5, 15 | sala 7, puerta 0x26 | sala 1, puerta 0x06 | sala 2, puerta 0x10 |
| sala 5, 0x1E | 15, 15 | sala 2, puerta 0x0F | sala 7, puerta 0x26 | sala 0, puerta 0x01 |
| sala 5, 0x1F | 25, 15 | sala 6, puerta 0x21 | sala 4, puerta 0x16 | sala 6, puerta 0x20 |
| sala 6, 0x20 | 3, 9 | sala 5, puerta 0x1B | sala 1, puerta 0x06 | sala 8, puerta 0x28 |
| sala 6, 0x21 | 4, 15 | sala 5, puerta 0x1F | sala 2, puerta 0x0D | sala 0, puerta 0x01 |
| sala 6, 0x22 | 7, 15 | sala 3, puerta 0x12 | sala 8, puerta 0x29 | sala 9, puerta 0x2F |
| sala 6, 0x23 | 10, 15 | sala 1, puerta 0x08 | sala 5, puerta 0x1E | sala 3, puerta 0x15 |
| sala 6, 0x24 | 26, 15 | sala 2, puerta 0x0F | sala 9, puerta 0x2E | sala 8, puerta 0x2A |
| sala 7, 0x25 | 4, 4 | sala 7, puerta 0x2D | exterior | sala 1, puerta 0x05 |
| sala 7, 0x26 | 4, 15 | sala 5, puerta 0x1D | sala 3, puerta 0x11 | sala 7, puerta 0x2D |
| sala 7, 0x27 | 17, 15 | sala 8, puerta 0x2A | exterior | sala 0, puerta 0x01 |
| sala 7, 0x2D | 25, 15 | sala 7, puerta 0x25 | sala 8, puerta 0x28 | sala 7, puerta 0x26 |
| sala 8, 0x28 | 26, 3 | sala 4, puerta 0x17 | sala 9, puerta 0x2C | sala 9, puerta 0x2E |
| sala 8, 0x29 | 16, 6 | exterior | sala 5, puerta 0x1C | sala 3, puerta 0x12 |
| sala 8, 0x2A | 4, 9 | sala 7, puerta 0x27 | sala 1, puerta 0x0B | sala 3, puerta 0x11 |
| sala 8, 0x2B | 26, 9 | sala 9, puerta 0x2C | sala 7, puerta 0x25 | sala 8, puerta 0x2A |
| sala 9, 0x2C | 15, 3 | sala 8, puerta 0x2B | sala 9, puerta 0x2C | sala 8, puerta 0x2A |
| sala 9, 0x2E | 3, 9 | torre | exterior | sala 0, puerta 0x03 |
| sala 9, 0x2F | 27, 9 | exterior | torre | sala 5, puerta 0x19 |
| zona 1, 0x32 | 3, 10 | exterior | exterior | exterior |

## La torre (zona 3)

[![](../imagenes/zona3.png)](../imagenes/zona3.png)

Doscientas filas que la pantalla recorre hacia arriba y hacia abajo con Wiz (`mueve_zona3`, 0x782F): cada bloque de
8 filas es un dibujo de 0xB532 que dice la tabla 0x7C89. Las plataformas (0x7CBC) van y vienen entre dos columnas
(`mueve_plataformas`, 0x5FD1) y se pintan aquí en su sitio de salida. Arriba del todo está la casilla 0xAA, la
entrada a la sala del tercer dragón; caer por abajo devuelve al exterior. En la ronda 3, la torre tiene
interruptores que cambian al cruzar los bordes, y sin ellos vuelve atrás (`vuelta_zona3`, 0x78DE). La imagen se ve
a tamaño real: 224 x 1.600.

## La zona 4, el tercer dragón

[![](../imagenes/zona4_x2.png)](../imagenes/zona4.png)

El dibujo 0xB8A2 (`entra_zona4`, 0x5485) con el dragón en morado (0xD0).

## La salida

[![](../imagenes/salida_x2.png)](../imagenes/salida.png)

Vencido el tercer dragón, al llegar al borde la pantalla corre sola 24 columnas (0xBB36; `mueve_salida`, 0x68E7) y
aparece la princesa, al otro lado de un hueco en el suelo. Los dibujos de esta parte (0xBF2E y 0xBF8E) se cargan en
los caracteres de la puerta (`pinta_salida`, 0x694A). El puente que tienden las llaves son 5 casillas (0x8112).
