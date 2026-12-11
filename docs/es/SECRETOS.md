# Secretos y fallos

Todo lo de esta página se ha comprobado haciendo correr las rutinas del cartucho en nuestro emulador
(`tests/test_secretos.py`).

## La M del título: invencible y elegir ronda

En el título, la palanca 1 en estas seis direcciones, una tras otra: **abajo, abajo, derecha, arriba, arriba,
izquierda** (`truco_palanca`, 0x700A, con la tabla 0x81F1). Arriba a la izquierda aparece una **M** (0xC05B). Una
dirección equivocada vuelve a empezar la cuenta, y otra vez las seis la apagan.

Con la M:

- **Ni los enemigos, ni la bola del dragón, ni las balas le hacen nada a Wiz**: `choques_de_sprites` (0x54E9) sale
  antes de mirarlos (0x54FE). Los premios, las caídas y el TIME siguen como siempre.
- **El botón B de la palanca 1 elige la ronda** (0x6FA8): cada vez que el título lo lee, la ronda pasa de 1 a 2, a
  3 y otra vez a 1, y la cifra sale al lado de la M.

Clase `TrucoDeLaPalanca`: la M se enciende con las seis, se apaga la cuenta con una mal, un enemigo encima de Wiz lo
mata sin la M (estado 8) y no le hace nada con ella, y el botón B pasa por las tres rondas.

## 1-5-0: quince vidas

Con las teclas **1, 5 y 0** pulsadas a la vez al empezar la partida desde el título (0x6FE7), Wiz sale con **15
vidas** en lugar de 3 (0x7335) y con un objeto más de cada uno de los ocho primeros (0x734D). Clase `Truco150`.

## La palanca 2 de prueba

`mando_2_de_prueba` (0x4203) se mira en cada cuadro de la partida. Con la barra espaciadora o el botón A de la palanca 1, el botón A
de la palanca 2 y una dirección de la palanca 2:

| dirección | qué hace |
|---|---|
| arriba | el TIME vuelve a 10.000 |
| derecha | un objeto de cada uno de los ocho primeros |
| abajo | cae una vida extra |
| izquierda | Wiz muere |

Nada en el juego ni en sus textos lo cuenta. Clase `Mando2`, una prueba por dirección y otra
sin el botón de la palanca 2, que no hace nada.

## Fallos

- **La vida de cada ocho enemigos** solo cae si la cifra de las centenas de los puntos queda a 0, uno de cada diez
  casos ([Curiosidades](CURIOSIDADES.html)).
- **Los dragones de la sala 9 y de la zona 4 son invisibles** si no se han vencido los anteriores
  ([Curiosidades](CURIOSIDADES.html)).
- **La partida que sigue a acabar el juego no tiene enemigos pequeños** (0xC061, [Curiosidades](CURIOSIDADES.html)).
- **El objeto 9 en la zona 1**: `usa_objeto9` (0x5126) salta a 0x5B86, que deja caer una vida extra, si la Y de Wiz
  es 0xFF y el dragón sigue vivo (clase `VidaDelObjeto9`). No se sabe si en una partida Wiz llega a tener esa Y
  ([Por dentro](POR-DENTRO.html)).
- **Tres instrucciones escriben en la ROM** y no hacen nada ([Curiosidades](CURIOSIDADES.html)).
