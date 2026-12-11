# The game

Wiz, a boy wizard in a yellow hat and a red robe, has to reach the princess at the end of each round. On the way
there are three dragons, and each one guards a key. With all three, a bridge is laid that leads to her. There are
three rounds: after the third, 100,000 points are added and the credits roll.

[![](imagenes/titulo_x2.png)](imagenes/titulo.png)

The title screen. Like every picture on this site, it is drawn from the ROM by our own code (`tools/pantallas.py`,
which follows `prepara_titulo`, 0x6F49, and `pinta_titulo`, 0x6B05). It is not a screenshot:
`tests/test_pantallas.py` runs the cartridge on our Z80 and checks that the VRAM it leaves is the same. The small
pictures link to the full-size ones.

## The demo

![](imagenes/demo.gif)

If nothing is pressed on the title screen, the cartridge plays by itself: it walks right after frame 0x3C
(`demo_anda`, 0x7227) and jumps and fires at random (`boton_de_salto`, 0x7199; `boton_disparo`, 0x5030). The GIF is
3,000 frames of that demo played by the cartridge on our Z80 (`tools/gif_demo.py`), one in two.

## Controls

| key | what it does | where it is read |
|---|---|---|
| cursor keys or joystick | walk | `wiz_anda`, 0x4DD6 |
| up, or button 2 | jump; the longer it is held, the higher (5 frames of push) | `boton_salto`, 0x4FB3 |
| space or button 1 | fire or use the selected object | `boton_disparo`, 0x5030 |
| down | select the next object there is | `cambia_de_objeto`, 0x44C2 |
| STOP | pause | `pausa`, 0x4AE6 |

## The zones of a round

The variable 0xC069 says which part of the round Wiz is in:

| zone | what it is | how it is entered |
|---|---|---|
| 0 | outdoors: 768 scrolling columns, with blocks, chests and three doors | at the start of the round |
| 1 | the first dragon's room | the door in strip 0x3A outdoors |
| 2 | ten rooms joined by doors; the second dragon is in room 9 | the door in strip 0x1E |
| 3 | the tower: the screen climbs and drops with Wiz, with platforms that come and go | the door in strip 0x5C, or some doors in the rooms |
| 4 | the third dragon's room | tile 0xAA, at the top of the tower |
| 5 | the exit: the princess, on the other side of a gap | beat the third dragon and walk off the edge |
| 6, 7, 8 | the end of the round: the message, Wiz flying away and the way down to the next round | |

Outdoors, each of the three doors appears at one of two heights: row 6 or, if Wiz is low, row 0x0F (`mira_puerta`,
0x52F8). Each door in a room leads to another door, in that room or another one, outdoors (0xF0) or to the tower
(0xE0) (`puerta_de_dentro`, 0x5385). Two of the three doors in room 9 (0x2E and 0x2F) do not open until its dragon
is beaten. Falling off the bottom of the tower takes Wiz back outdoors (`wiz_cae_abajo`, 0x4C58); in any other zone
it is death. The maps of all this are in [The rounds](THE-ROUNDS.html).

## The ten objects

[![](imagenes/objetos_x3.png)](imagenes/objetos.png)

The status bar shows how many of each there are (0xC08F + n): the full drawing if any are left, the outline if not
(`pinta_objetos`, 0x4486). They are selected with down and used with the fire button (`usa_objeto`, 0x50E9). The
game starts with a cane and a lamp (0x82A4).

| n | drawing | what it does | where |
|---|---|---|---|
| 0 | the cane | not selectable: the normal shot. With one it reaches 9 steps of 4 pixels; with more, 18 | `boton_disparo`, at 0x50AC |
| 1 | the half moon | a straight shot, 3 pixels per frame; frees the caught enemy | `usa_objeto1`, 0x5164 |
| 2 | the hourglass | everything frozen for 0x300 frames, and TIME stopped | `usa_objeto2`, 0x51C7 |
| 3 | the flask | Wiz goes at double speed for 0x200 frames: he moves twice per frame | `usa_objeto3`, 0x51D6; `cuenta_objeto3`, 0x4B15 |
| 4 | the burst | kills every enemy on the screen (or hits the big enemy) | `usa_objeto4`, 0x51E2 |
| 5 | the flame | Wiz invincible for 0x300 frames, turned into fire | `usa_objeto5`, 0x522F |
| 6 | the little dragon | a helper that chases the nearest enemy for 0x500 frames | `usa_objeto6`, 0x524A |
| 7 | the lamp | lifts the curses and the slow walk; it can always be used | `usa_objeto7`, 0x5261 |
| 8 | the keys | only at the exit and with three: they lay the bridge | `usa_objeto8`, 0x5114 |
| 9 | the gem | a shot that drops in a curve and lands 10 hits; it stays selected while any are left | `usa_objeto9`, 0x5126 |

The drawing of the keys changes with how many are carried: one, two or three (`pinta_objeto8`, 0x57A8, from
0xBAD6). The gem has its count in digits beside it (0x44AC).

Objects come out of chests. Outdoors, each strip marked with bit 7 puts one at one of two heights at random; a shot
opens it and shows what it holds, and Wiz takes it by stepping on it (`abre_cofre`, 0x59E7; `coge_cofre`, 0x574C).
The rooms have their own (0x811C) and each beaten dragon leaves another one, with its key.

## Blocks and their prizes

Outdoors there are blocks that break after three shots (`rompe_bloque`, 0x5945) and drop a prize. Which of the
eight comes out does not depend on the block but on **how many shots Wiz has fired** (0xC0CE, modulo 8; 0x4905):

[![](imagenes/personajes/premios_x3.png)](imagenes/personajes/premios.png)

| prize | points | also |
|---|---|---|
| 0, 1, 2 | 100, 300, 500 | nothing |
| 3, the blue skull | 100 | slow walk: Wiz moves one frame in two |
| 4, the alarm clock | 100 | TIME goes back to 10,000 |
| 5, the book | 100 | one more of each of objects 0-7 |
| 6, the magenta skull | 100 | TIME runs four times faster |
| 7, the light blue skull | 100 | no jumping |

`coge_premio` (0x566B) adds the points from 0x7D49 and does the rest; the colours are those of 0x7D41.

## Bullets and curses

Some enemies fire a bullet (`dispara_enemigo`, 0x631A). Depending on its type (0xC16F), when it touches Wiz:

[![](imagenes/personajes/balas_x3.png)](imagenes/personajes/balas.png)

| type | what it does |
|---|---|
| 0 | kills |
| 1 | curse: no objects can be used except the lamp and the keys (0xC151); dark blue robe |
| 2 | curse: no jumping (0xC14F); light blue robe |
| 3 | curse: slow walk (0xC083); magenta robe |
| 4 | leaves Wiz unable to move for 0x100 frames |

[![](imagenes/personajes/wiz_maldito_x3.png)](imagenes/personajes/wiz_maldito.png)

A curse also takes away the flame and the flask. The robe colour comes from 0x829A and the lamp turns it back to red
(`usa_objeto7`). The three cases are in `tests/test_secretos.py` (class `Maldiciones`).

## Lives, points and TIME

- **Lives**: three at the start (15 with the trick in [Secrets](SECRETS.html)). The status bar shows the spare
  ones, up to three hats (`pinta_vidas`, 0x715A).
- **Extra life**: one every 20,000 points (0x7332 and 0x712B). Outdoors, one also drops every 8 enemies, with a
  condition explained in [Curiosities](CURIOSITIES.html).
- **Enemy points**, by type (0x8282): 100, 100, 300, 120, 150, 100, 200 and 200.
- **Each dragon**: DRAGON DIED! and 5,000 points (`bonus_del_dragon`, 0x6CC0).
- **The ending**: CONGRATULATIONS and 100,000 points.
- **TIME**: starts at 10,000 (0x8646) and drops one unit every four frames (`cuenta_el_tiempo`, 0x4250): about 11
  minutes at 60 Hz. At zero, TIME OVER and one life less.

The four points tables, measured by running the cartridge's routines, are in `tests/test_secretos.py` (class
`Puntos`).

## The end of the round

After the third dragon, the exit scrolls by itself up to the princess (`mueve_salida`). With the three keys, object
8 can be selected there, and using it lays the bridge tile by tile (`pon_puente`, 0x696F, the 5 of 0x8112). Without
all three, **SORRY! RETURN TO EARTH!** comes up (0x6933), Wiz flies away and the same round starts again from
outdoors, with the dragons already beaten and the keys he carries (`mueve_zona8`, 0x6C71).

In rounds 1 and 2 the princess turns out not to be one: **SORRY! I'M NOT REALLY A PRINCESS. TRY NEXT ROUND!**
(0x85CA), and the next round starts with dragons and keys reset. In the third she is the real one:
CONGRATULATIONS, the 100,000 points and the credits (`final_de_ronda`, 0x6A26):

> WIZARD-WIZ HAS COME TO RESCUE THE BEAUTIFUL PRINCESS. WITH YOUR HELP HIS DEEDS WILL BE RECORDED IN HISTORY AND HIS
> NAME WILL LIVE ON AS A FRIEND OF JUSTICE.
