# Curiosidades

## Dragones invisibles

`arranca_el_jefe` (0x42E2) pone la cara del dragón en la pantalla y la colorea (0xC146): 0xC0 en la zona 1, 0x70 en
la sala 9 y 0xD0 en la zona 4. Pero el color de la sala 9 solo se pone con el dragón de la zona 1 vencido (0xC077),
y el de la zona 4 solo con los dos anteriores (0xC077 y 0xC078). Si no, la cara se pinta con el color 0, que es
transparente: el dragón se pone en marcha igual, con su música, pero no se ve. Los seis casos, haciendo correr la
rutina, en `tests/test_secretos.py` (clase `JefeSinColor`).

Las puertas del exterior están en este orden: las salas en el tramo 0x1E, la zona 1 en el 0x3A y la torre en el 0x5C
([Las rondas](LAS-RONDAS.html)).

## Dos princesas de mentira

Solo la tercera ronda acaba de verdad. En las dos primeras, la princesa dice **SORRY! I'M NOT REALLY A PRINCESS. TRY
NEXT ROUND!** (0x85CA) y se pasa a la siguiente con los dragones y las llaves a cero. El texto de la presentación
habla de "la bella princesa"; la única que lo es espera tras los 100.000 puntos del final.

## La vida de cada ocho enemigos casi nunca cae

`puntos_del_enemigo` (0x5B51) cuenta los enemigos muertos (0xC14B) y, cada ocho, deja caer una vida extra. Pero
antes mira la cifra de las centenas de los puntos (0xC064), recién sumados los del enemigo, y sigue solo si es 0:

```
ld a,(0c14bh) / inc a / ld (0c14bh),a / and 007h / ret nz     ; cada 8
ld a,(0c064h) / and a / ret nz                                ; solo con las centenas a 0
```

Con un enemigo de 100 puntos, la vida cae solo si los puntos acababan en 9xx: uno de cada diez casos. En
`tests/test_secretos.py` (clase `Puntos`) se mata al octavo enemigo con las diez cifras posibles y solo una da la
vida.

## El premio lo eliges tú

Los bloques del exterior no llevan un premio fijo: sale el que diga la cuenta de disparos de Wiz (0xC0CE) en sus tres
bits bajos, de 0 a 7 ([La partida](LA-PARTIDA.html)). Contando los disparos, se puede elegir el libro (+1 de cada
objeto) o el reloj, y esquivar las tres calaveras.

## La partida de después, sin enemigos

0xC061 cambia de 0 a 1 en cada final de la partida (0x6AF8) y solo se pone a 0 al encender el ordenador (0x4049).
Con 1, `mueve_enemigos` (0x6073) sale antes de mover a los cuatro enemigos y antes de hacerlos nacer: la partida
siguiente a acabar el juego no tiene enemigos pequeños. La otra, otra vez sí. Con 0xC061 a 0, en 600 cuadros de
partida aparecen enemigos; a 1, ninguno (clase `SegundaVuelta`).

## Puertas que llevan a sí mismas

En la tabla de puertas ([Las rondas](LAS-RONDAS.html)) hay tres que te dejan donde estabas: la 0x15 de la sala 3 en
la ronda 1, la 0x2C de la sala 9 en la ronda 2 y la 0x05 de la sala 1 en la ronda 3.

## Tres escrituras en la ROM

Tres instrucciones escriben en direcciones del cartucho, que es ROM, y no hacen nada. Las tres apuntan al byte bajo
del operando de otra instrucción:

| escribe | en | que es el byte bajo de |
|---|---|---|
| 0x4014 | 0x401C | `call pagina2_cartucho` (0x401B) |
| 0x6F51 | 0x6FEB | `call tecla_pulsada` (0x6FEA) |
| 0x7046 | 0x40A3 | `ld a,(0c000h)` (0x40A2), la primera de `bucle_del_juego` |

Es código que se cambia a sí mismo, y eso solo funciona en RAM.

## Los textos, con su propio alfabeto

Los textos no están en ASCII: la casilla 0x40 es el espacio, 0x5D el guion, 0x5E la exclamación, 0x5F el punto y
0x5B el apóstrofo. En la ROM se lee `@WIZARD]WIZ@HAS@COME@TO` (0x6BC9) o `SORRY^@@I[M@NOT` (0x85CD).
