# The sprites

Everything that moves is a 16 x 16 sprite. Wiz is two, the hat and the body; the big enemy, four in two layers. Here
they are put together as the VDP shows them, with the layers, colours and drawings chosen by each paint routine,
translated to Python in `tools/personajes.py`. Each frame is a different state; repeated ones are left out.
`tests/test_personajes.py` runs each of the cartridge's routines on our Z80 for every state (more than 2,000 cases)
and checks that the attribute table and the drawings it leaves are these.

Below each one, a GIF played by the cartridge on our emulator (`tools/gif_juego.py`): a real game is started and,
when it reaches `empieza_vida` (0x4065), the round and the place are written into RAM; the cartridge does the rest.
Wiz carries the M of the trick ([Secrets](SECRETS.html)) so that he is not killed, and stands still. The type of
enemy that appears is chosen by `tipo_de_enemigo` (0x6494): outdoors, that of the strip coming in from the right;
in the tower, that of its list; and none appears while there is a big enemy or a dragon (0xC0F0).

The drawings are in the ROM at 0x9000 and 0x9400, and `carga_sprites` (0x72B3) copies them to VRAM with the first 18
mirrored (drawing | 0x80 is the same one facing the other way). Some scenes change slots: invincible Wiz (0xA84E),
the big enemy (0xA94E), the tower (0xB862 and 0xB9AC) and the prize (0xA9CE).

## Wiz

[![](imagenes/personajes/wiz_x3.png)](imagenes/personajes/wiz.png)

`pinta_wiz` (0x6647): the hat in yellow (0x0B) and the body 15 pixels lower, with the next drawing and the colour in
0xC152. Standing, walking, jumping (three drawings depending on the jump count, 0x0A and 0x1E), and death in three
steps until only the hat is left.

[![](imagenes/personajes/wiz_maldito_x3.png)](imagenes/personajes/wiz_maldito.png)

With a curse, the robe changes colour: no objects, no jumping or slow walk (0x829A).

[![](imagenes/personajes/wiz_invencible_x3.png)](imagenes/personajes/wiz_invencible.png)

With the flame (object 5), Wiz is fire: `usa_objeto5` (0x522F) loads the 8 drawings at 0xA84E into slots 0-7, and
`pinta_wiz_invencible` (0x675A) puts two pairs in the same place, yellow and red, which swap every 4 frames.

## The enemies

`pinta_enemigo` (0x6546) puts a single sprite, with its type's colour (0x825E) and a drawing depending on the state:
walking, dying (0x826B), climbing, falling (0x8273) or jumping. The hits they take are those of 0x8292 and the
points, those of 0x8282.

### Type 0

[![](imagenes/personajes/enemigo_0_x3.png)](imagenes/personajes/enemigo_0.png)

![](imagenes/juego/enemigo_0.gif)

*Played by the cartridge: round 1, with outdoor strip 4 coming in from the right.*

Colour light red (0x09); it takes 1 hit and gives 100 points.

### Type 1

[![](imagenes/personajes/enemigo_1_x3.png)](imagenes/personajes/enemigo_1.png)

![](imagenes/juego/enemigo_1.gif)

*Played by the cartridge: round 1, with outdoor strip 34 coming in from the right.*

Colour dark red (0x06); it takes 2 hits and gives 100 points.

### Type 2

[![](imagenes/personajes/enemigo_2_x3.png)](imagenes/personajes/enemigo_2.png)

![](imagenes/juego/enemigo_2.gif)

*Played by the cartridge: round 1, with outdoor strip 38 coming in from the right.*

Colour dark blue (0x04); it takes 10 hits and gives 300 points. It jumps if Wiz is lower down (`enemigo_salta_si`).

### Type 3

[![](imagenes/personajes/enemigo_3_x3.png)](imagenes/personajes/enemigo_3.png)

![](imagenes/juego/enemigo_3.gif)

*Played by the cartridge: round 1, with outdoor strip 29 coming in from the right.*

Colour white (0x0F); it takes 2 hits and gives 120 points.

### Type 4

[![](imagenes/personajes/enemigo_4_x3.png)](imagenes/personajes/enemigo_4.png)

![](imagenes/juego/enemigo_4.gif)

*Played by the cartridge: round 2, with outdoor strip 62 coming in from the right.*

Colour magenta (0x0D); it takes 3 hits and gives 150 points. It is the one that can be caught: on touching it, Wiz carries it along (state 0x0A, drawn beside him by `pinta_atrapado`, 0x6741, in magenta) and throws it with the half moon or the burst.

### Type 5

[![](imagenes/personajes/enemigo_5_x3.png)](imagenes/personajes/enemigo_5.png)

![](imagenes/juego/enemigo_5.gif)

*Played by the cartridge: round 3, with outdoor strip 24 coming in from the right.*

Colour dark blue (0x04); it takes 1 hit and gives 100 points. It walks with four drawings (table 0x8279).

### Type 6

[![](imagenes/personajes/enemigo_6_x3.png)](imagenes/personajes/enemigo_6.png)

![](imagenes/juego/enemigo_6.gif)

*Played by the cartridge: round 1, with outdoor strip 68 coming in from the right.*

Colour white (0x0F); it takes 1 hit and gives 200 points. It moves up and down in a wave with table 0x821E.

### Type 7

[![](imagenes/personajes/enemigo_7_x3.png)](imagenes/personajes/enemigo_7.png)

![](imagenes/juego/enemigo_7.gif)

*Played by the cartridge in the round 2 tower (in round 1 they only appear above height 0x50).*

Colour light blue (0x05); it takes 1 hit and gives 200 points. It moves up and down in a wave with table 0x823E.

### In the tower

[![](imagenes/personajes/enemigos_zona3_x3.png)](imagenes/personajes/enemigos_zona3.png)

In zone 3, `carga_sprites_pedidos` (0x4347) swaps the drawings of types 0, 1 and 7 for those at 0xB862, and the dead
enemy's for the one at 0xB9AC.

### The big enemy

[![](imagenes/personajes/grande_x3.png)](imagenes/personajes/grande.png)

It comes out outdoors when a strip carries bit 4 and there are no enemies nearby, with its own music
(`pide_enemigo_grande`, 0x452F). It flies, turns round at random and drops bullets. `pinta_enemigo_grande` (0x64AB)
puts two pairs in the same place: the one higher in the list, in black, cuts out the coloured one. The third frame is
the dying one.

![](imagenes/juego/enemigo_grande.gif)

*Played by the cartridge: round 1, strip 32, which carries bit 4.*

### The dragons and their ball

The dragons are not sprites: they are map tiles (see [The rounds](THE-ROUNDS.html)), which `pinta_jefe` (0x6DB4)
draws according to its state. Played by the cartridge in round 1, with Wiz standing at the door he comes in by:

![](imagenes/juego/dragon_1.gif)

*The first, in zone 1.*

![](imagenes/juego/dragon_2.gif)

*The second, in room 9, with the first one beaten (0xC077 = 1; otherwise it would be invisible).*

![](imagenes/juego/dragon_3.gif)

*The third, in zone 4, with the two before it beaten.*

What they throw is a sprite:

[![](imagenes/personajes/bola_x3.png)](imagenes/personajes/bola.png)

Two sprites in the same place, dark yellow and red (`pinta_bola_jefe`, 0x6DA3). The little dragon of object 6 uses
the same drawing in one of its states.

## The moving objects

[![](imagenes/personajes/objeto5_x3.png)](imagenes/personajes/objeto5.png)

The little dragon of object 6 (`pinta_objeto5`, 0x442B): beside Wiz, on one side or the other, and chasing enemies.

[![](imagenes/personajes/cruza_x3.png)](imagenes/personajes/cruza.png)

The object that crosses the screen outdoors (`pinta_objeto_que_cruza`, 0x5D84): two grey sprites, 14 pixels apart.
It comes out when Wiz walks and the tens digit of TIME is 0 (`pide_objeto_que_cruza`, 0x45BE), and Wiz pushes it.

[![](imagenes/personajes/disparos_x3.png)](imagenes/personajes/disparos.png)

Wiz's shots (`pinta_disparo`, 0x4615): the normal one, the half moon's, the gem's and the one fading out.

[![](imagenes/personajes/balas_x3.png)](imagenes/personajes/balas.png)

The enemies' bullets, types 0 to 4 (`pinta_bala_enemiga`, 0x465E): the one that kills, the three curses and the
one that freezes.

[![](imagenes/personajes/premios_x3.png)](imagenes/personajes/premios.png)

The eight prizes from the blocks (`pinta_premio`, 0x4BBD): each is copied to slot 58 when it comes out.

[![](imagenes/personajes/marcador_x3.png)](imagenes/personajes/marcador.png)

The spare lives and the falling extra life (the same hat, `pinta_vidas`, 0x715A, and `pinta_vida_extra`, 0x42C1),
and the cursor of the selected object (`pinta_cursor_objeto`, 0x450A).

## Every drawing in the ROM

[![](imagenes/sprites_x3.png)](imagenes/sprites.png)

The 69 drawings of 16 x 16 in the ROM, in table order, 16 per row, each in the colour its routine gives it (white if
it depends on the type). The table says where each one is, which slot the load leaves it in and who puts it;
`tests/test_sprites.py` checks that the byte of code or table that picks it holds what is said.

| n | ROM | slot | who |
|---|---|---|---|
| 0 | 0x9000 | 0 | Wiz's hat standing and walking, step 1 (pinta_wiz (0x6647)) |
| 1 | 0x9020 | 1 | his body (drawing + 4, 15 pixels lower, colour 0xC152) |
| 2 | 0x9040 | 2 | Wiz's hat walking, step 2 |
| 3 | 0x9060 | 3 | his body |
| 4 | 0x9080 | 4 | Wiz's hat jumping, at the start (count < 0x0A) |
| 5 | 0x90A0 | 5 | his body |
| 6 | 0x90C0 | 6 | Wiz's hat jumping (count 0x0A-0x1D) and falling |
| 7 | 0x90E0 | 7 | his body |
| 8 | 0x9100 | 8 | Wiz's hat at the end of the jump (count >= 0x1E) |
| 9 | 0x9120 | 9 | his body |
| 10 | 0x9140 | 10 | enemy types 0, 1 and 7 walking, step 1, and types 0 and 1 falling (pinta_enemigo (0x6546)) |
| 11 | 0x9160 | 11 | the same, step 2 |
| 12 | 0x9180 | 12 | item 1's shot (pinta_disparo, 0x4615) |
| 13 | 0x91A0 | 13 | a dead enemy (table 0x826B, types 0-4 and 7) |
| 14 | 0x91C0 | 14 | the enemy caught next to Wiz (pinta_atrapado, 0x6741); enemies going up (states 4-5, except type 3) and type 4 falling |
| 15 | 0x91E0 | 15 | item 5 chasing the enemies (pinta_objeto5, 0x442B) |
| 16 | 0x9200 | 16 | enemy type 2 walking, step 1, and falling; any enemy jumping (states 8-9) |
| 17 | 0x9220 | 17 | the same, step 2 |
| 18 | 0x9240 | 18 | the crossing item, left (pinta_objeto_que_cruza, 0x5D84) |
| 19 | 0x9260 | 19 | the crossing item, right |
| 20 | 0x9280 | 20 | enemy type 6 (moves up and down with table 0x821E) |
| 21 | 0x92A0 | 21 | the same, the other drawing |
| 22 | 0x92C0 | 22 | enemy type 3 walking and falling |
| 23 | 0x92E0 | 23 | enemy type 3 going up (states 4-5) |
| 24 | 0x9300 | 24 | the chosen-item cursor (pinta_cursor_objeto, 0x450A) |
| 25 | 0x9320 | 25 | the lives (pinta_vidas, 0x715A) and the falling extra life (0x42C1) |
| 26 | 0x9340 | 26 | dead Wiz's hat, count >= 0x10 |
| 27 | 0x9360 | 27 | his body |
| 28 | 0x9380 | 28 | dead Wiz's hat, count 0x0A-0x0F and at the end |
| 29 | 0x93A0 | 29 | his body |
| 30 | 0x93C0 | 30 | dead Wiz's hat, count 1-9 |
| 31 | 0x93E0 | 31 | his body |
| 32 | 0x9400 | 50 | enemy type 5, drawings 1-4 (table 0x8279) |
| 33 | 0x9420 | 51 | - |
| 34 | 0x9440 | 52 | - |
| 35 | 0x9460 | 53 | - |
| 36 | 0x9480 | 54 | the boss's ball (pinta_bola_jefe, 0x6DA3) and item 5 in state 3 |
| 37 | 0x94A0 | 55 | its other half |
| 38 | 0x94C0 | 56 | item 5 next to Wiz, one side |
| 39 | 0x94E0 | 57 | the other side |
| 40 | 0x9500 | 58 | the prize slot (pinta_premio fills it from 0xA9CE) |
| 41 | 0x9520 | 59 | item 9's shot (type 5) |
| 42 | 0x9540 | 60 | enemy type 4 (the one that can be caught) |
| 43 | 0x9560 | 61 | Wiz's shot and the enemies' bullet |
| 44 | 0x9580 | 62 | the type 1-4 bullet: the curses and the one that freezes (colour 0x829A) |
| 45 | 0x95A0 | 63 | the shot fading out (0xC168 count) |
| 46-53 | 0xA84E | 0 | invincible Wiz, 8 drawings in slots 0-7 (pinta_wiz_invencible, 0x675A: four 16 x 16, two sets swapping every 4 frames) |
| 54-57 | 0xA94E | 18 | the big enemy, 4 drawings in 18-21 (pinta_enemigo_grande, 0x64AB: two layers two high in the same place, the 18-19 one in black) |
| 58-65 | 0xA9CE | 58 | the 8 prizes from the blocks, one at a time in slot 58 |
| 66-67 | 0xB862 | 10 | in zone 3, enemy types 0, 1 and 7 |
| 68 | 0xB9AC | 13 | in zone 3, the dead enemy |
