# La partida

Wiz, un niño mago con sombrero amarillo y túnica roja, tiene que llegar en cada ronda hasta la princesa del final.
Por el camino hay tres dragones, y cada uno guarda una llave. Con las tres se tiende el puente que lleva hasta ella.
Hay tres rondas: al acabar la tercera se suman 100.000 puntos y salen los créditos.

[![](../imagenes/titulo_x2.png)](../imagenes/titulo.png)

La pantalla de título. Como todas las imágenes de esta web, la dibuja nuestro propio código desde la ROM
(`tools/pantallas.py`, que sigue `prepara_titulo`, 0x6F49, y `pinta_titulo`, 0x6B05). No es una captura:
`tests/test_pantallas.py` hace correr el cartucho en nuestro Z80 y comprueba que la VRAM que deja es la misma.
Las imágenes pequeñas enlazan a la de tamaño real.

## La demostración

![](../imagenes/demo.gif)

Sin pulsar nada en el título, el cartucho juega solo: anda a la derecha pasado el cuadro 0x3C (`demo_anda`,
0x7227) y salta y dispara al azar (`boton_de_salto`, 0x7199; `boton_disparo`, 0x5030). El GIF son 3.000 cuadros
de esa demostración jugados por el cartucho en nuestro Z80 (`tools/gif_demo.py`), uno de cada dos.

## Los mandos

| tecla | qué hace | dónde se lee |
|---|---|---|
| cursores o palanca | andar | `wiz_anda`, 0x4DD6 |
| arriba, o el botón 2 | saltar; cuanto más se mantiene, más alto (5 cuadros de impulso) | `boton_salto`, 0x4FB3 |
| espacio o botón 1 | disparar o usar el objeto elegido | `boton_disparo`, 0x5030 |
| abajo | elegir el siguiente objeto que haya | `cambia_de_objeto`, 0x44C2 |
| STOP | pausa | `pausa`, 0x4AE6 |

## Las zonas de una ronda

La variable 0xC069 dice en qué parte de la ronda está Wiz:

| zona | qué es | cómo se entra |
|---|---|---|
| 0 | el exterior: 768 columnas que se desplazan, con bloques, cofres y tres puertas | al empezar la ronda |
| 1 | la sala del primer dragón | la puerta del tramo 0x3A del exterior |
| 2 | diez salas unidas por puertas; el segundo dragón está en la sala 9 | la puerta del tramo 0x1E |
| 3 | la torre: la pantalla sube y baja con Wiz, con plataformas que van y vienen | la puerta del tramo 0x5C, o algunas puertas de las salas |
| 4 | la sala del tercer dragón | la casilla 0xAA, en lo alto de la torre |
| 5 | la salida: la princesa, al otro lado de un hueco | vencer al tercer dragón y salir por el borde |
| 6, 7, 8 | el final de la ronda: el mensaje, Wiz que se va volando y la bajada a la ronda siguiente | |

En el exterior, cada una de las tres puertas sale en una de dos alturas: en la fila 6 o, si Wiz está abajo, en la
0x0F (`mira_puerta`, 0x52F8). Cada puerta de una sala lleva a otra puerta, de esa sala o de otra, al exterior (0xF0)
o a la torre (0xE0) (`puerta_de_dentro`, 0x5385). Dos de las tres puertas de la sala 9 (las 0x2E y 0x2F) no se abren hasta vencer a su dragón.
Caer por abajo en la torre devuelve a Wiz al exterior (`wiz_cae_abajo`, 0x4C58); en cualquier otra zona, es la
muerte. Los mapas de todo esto están en [Las rondas](LAS-RONDAS.html).

## Los diez objetos

[![](../imagenes/objetos_x3.png)](../imagenes/objetos.png)

El marcador enseña cuántos hay de cada uno (0xC08F + n): el dibujo lleno si queda alguno, el hueco si no
(`pinta_objetos`, 0x4486). Se eligen con abajo y se usan con el botón de disparo (`usa_objeto`, 0x50E9). Se
empieza con un bastón y una lámpara (0x82A4).

| n | dibujo | qué hace | dónde |
|---|---|---|---|
| 0 | el bastón | no se elige: el disparo normal. Con uno llega 9 pasos de 4 puntos; con más, 18 | `boton_disparo`, en 0x50AC |
| 1 | la media luna | un disparo recto, 3 puntos por cuadro; suelta al enemigo atrapado | `usa_objeto1`, 0x5164 |
| 2 | el reloj de arena | todo quieto 0x300 cuadros, y el TIME parado | `usa_objeto2`, 0x51C7 |
| 3 | el frasco | Wiz va al doble de paso 0x200 cuadros: se mueve dos veces por cuadro | `usa_objeto3`, 0x51D6; `cuenta_objeto3`, 0x4B15 |
| 4 | el estallido | mata a todos los enemigos de la pantalla (o golpea al enemigo grande) | `usa_objeto4`, 0x51E2 |
| 5 | la llama | Wiz invencible 0x300 cuadros, convertido en fuego | `usa_objeto5`, 0x522F |
| 6 | el dragoncito | un ayudante que persigue al enemigo más cercano 0x500 cuadros | `usa_objeto6`, 0x524A |
| 7 | la lámpara | quita las maldiciones y el paso lento; se puede usar siempre | `usa_objeto7`, 0x5261 |
| 8 | las llaves | solo en la salida y con tres: tienden el puente | `usa_objeto8`, 0x5114 |
| 9 | la gema | un disparo que baja en curva y da 10 golpes; sigue elegido mientras quede alguna | `usa_objeto9`, 0x5126 |

El dibujo de las llaves cambia con las que se llevan: una, dos o tres (`pinta_objeto8`, 0x57A8, desde 0xBAD6).
El de la gema lleva al lado su cuenta en cifras (0x44AC).

Los objetos salen de los cofres. En el exterior, cada tramo marcado con el bit 7 pone uno en una de dos alturas al
azar; un disparo lo abre y enseña lo que guarda, y Wiz lo coge pisándolo (`abre_cofre`, 0x59E7; `coge_cofre`,
0x574C). Las salas tienen los suyos (0x811C) y cada dragón vencido deja otro, con su llave.

## Los bloques y sus premios

En el exterior hay bloques que se rompen con tres disparos (`rompe_bloque`, 0x5945) y sueltan un premio. Cuál de
los ocho sale no depende del bloque, sino de **cuántos disparos lleva hechos Wiz** (0xC0CE, de 8 en 8; 0x4905):

[![](../imagenes/personajes/premios_x3.png)](../imagenes/personajes/premios.png)

| premio | puntos | además |
|---|---|---|
| 0, 1, 2 | 100, 300, 500 | nada |
| 3, la calavera azul | 100 | el paso lento: Wiz se mueve un cuadro sí y otro no |
| 4, el despertador | 100 | el TIME vuelve a 10.000 |
| 5, el libro | 100 | uno más de cada uno de los objetos 0-7 |
| 6, la calavera morada | 100 | el TIME corre cuatro veces más deprisa |
| 7, la calavera azul claro | 100 | sin salto |

`coge_premio` (0x566B) suma los puntos de 0x7D49 y hace lo suyo; los colores son los de 0x7D41.

## Las balas y las maldiciones

Algunos enemigos disparan una bala (`dispara_enemigo`, 0x631A). Según su tipo (0xC16F), al tocar a Wiz:

[![](../imagenes/personajes/balas_x3.png)](../imagenes/personajes/balas.png)

| tipo | qué hace |
|---|---|
| 0 | mata |
| 1 | maldición: no se pueden usar objetos, salvo la lámpara y las llaves (0xC151); túnica azul oscuro |
| 2 | maldición: sin salto (0xC14F); túnica azul claro |
| 3 | maldición: el paso lento (0xC083); túnica morada |
| 4 | deja a Wiz sin moverse 0x100 cuadros |

[![](../imagenes/personajes/wiz_maldito_x3.png)](../imagenes/personajes/wiz_maldito.png)

Una maldición quita además la llama y el frasco. El color de la túnica sale de 0x829A y la lámpara lo devuelve
al rojo (`usa_objeto7`). Los tres casos están en `tests/test_secretos.py` (clase `Maldiciones`).

## Vidas, puntos y TIME

- **Vidas**: tres al empezar (15 con el truco de [Secretos](SECRETOS.html)). El marcador enseña las de reserva,
  hasta tres sombreros (`pinta_vidas`, 0x715A).
- **Vida extra**: una cada 20.000 puntos (0x7332 y 0x712B). En el exterior, además, cae una cada 8 enemigos, con
  una condición que se cuenta en [Curiosidades](CURIOSIDADES.html).
- **Puntos de los enemigos**, según el tipo (0x8282): 100, 100, 300, 120, 150, 100, 200 y 200.
- **Cada dragón**: DRAGON DIED! y 5.000 puntos (`bonus_del_dragon`, 0x6CC0).
- **El final**: CONGRATULATIONS y 100.000 puntos.
- **TIME**: empieza en 10.000 (0x8646) y baja una unidad cada cuatro cuadros (`cuenta_el_tiempo`, 0x4250): unos
  11 minutos a 60 Hz. A cero, TIME OVER y una vida menos.

Las cuatro tablas de puntos, medidas haciendo correr las rutinas del cartucho, están en `tests/test_secretos.py`
(clase `Puntos`).

## El final de la ronda

Tras el tercer dragón, la salida corre sola hasta la princesa (`mueve_salida`). Con las tres llaves, el objeto 8
se puede elegir allí, y al usarlo aparece el puente casilla a casilla (`pon_puente`, 0x696F, las 5 de 0x8112).
Si no se tienen las tres, sale **SORRY! RETURN TO EARTH!** (0x6933), Wiz se va volando y vuelve a empezar la misma
ronda desde el exterior, con los dragones que ya venció y las llaves que lleva (`mueve_zona8`, 0x6C71).

En las rondas 1 y 2, la princesa resulta no serlo: **SORRY! I'M NOT REALLY A PRINCESS. TRY NEXT ROUND!** (0x85CA),
y la ronda siguiente empieza con los dragones y las llaves a cero.
En la tercera es la de verdad: CONGRATULATIONS, los 100.000 puntos y los créditos (`final_de_ronda`, 0x6A26):

> WIZARD-WIZ HAS COME TO RESCUE THE BEAUTIFUL PRINCESS. WITH YOUR HELP HIS DEEDS WILL BE RECORDED IN HISTORY AND HIS
> NAME WILL LIVE ON AS A FRIEND OF JUSTICE.

*(Wizard-Wiz ha venido a rescatar a la bella princesa. Con tu ayuda, sus hazañas quedarán en la historia y su nombre
vivirá como el de un amigo de la justicia.)*
