# The rounds

Everything on this page is drawn from the ROM by our own code (`tools/mapas.py`), at 8 pixels per tile, with the
patterns and colours the cartridge loads. `tests/test_formatos.py` checks each grid against the one the cartridge
leaves when run on our Z80, and `tests/test_pantallas.py` checks each picture against the screen its routines draw,
pixel by pixel. What is shown is what appears on the screen: columns 2 to 29 of the 32-column map (`pinta_mapa`,
0x4813).

## Outdoors

Every round starts outdoors: 96 strips of 8 columns (0x7A46, a list of 0xC1 bytes per round; each strip is a drawing
number and a byte with bits for what it carries). That makes 768 columns of 19 tiles that scroll with Wiz, one column
every 8 pixels (`pide_desplazar`, 0x4F7B). Here they are whole, in six full-size bands of 128 columns; each heading
also links the round in one piece (6,144 x 152).

Breakable blocks and chests go in one of two rows that the cartridge picks at random as the column comes in: blocks
in row 4 or 13 (`prepara_bloque`, 0x48C4) and chests in row 7 or 16 (`pon_cofre`, 0x4987). On the maps they are in
the upper one. Tile 0xBF, which sometimes appears in row 9, is put there by `casillas_bf` (0x469F), also at random,
and is not drawn.

### Round 1 ([whole](imagenes/exterior_ronda1.png))

![](imagenes/exterior_ronda1_1.png)
![](imagenes/exterior_ronda1_2.png)
![](imagenes/exterior_ronda1_3.png)
![](imagenes/exterior_ronda1_4.png)
![](imagenes/exterior_ronda1_5.png)
![](imagenes/exterior_ronda1_6.png)

### Round 2 ([whole](imagenes/exterior_ronda2.png))

![](imagenes/exterior_ronda2_1.png)
![](imagenes/exterior_ronda2_2.png)
![](imagenes/exterior_ronda2_3.png)
![](imagenes/exterior_ronda2_4.png)
![](imagenes/exterior_ronda2_5.png)
![](imagenes/exterior_ronda2_6.png)

### Round 3 ([whole](imagenes/exterior_ronda3.png))

![](imagenes/exterior_ronda3_1.png)
![](imagenes/exterior_ronda3_2.png)
![](imagenes/exterior_ronda3_3.png)
![](imagenes/exterior_ronda3_4.png)
![](imagenes/exterior_ronda3_5.png)
![](imagenes/exterior_ronda3_6.png)

The three outdoor doors are in strips 0x1E (the rooms), 0x3A (zone 1) and 0x5C (the tower) (`mira_puerta`, 0x52F8).

## Zone 1, the first dragon

[![](imagenes/zona1_x2.png)](imagenes/zona1.png)

Drawing 0xB9CC (`entra_zona1`, 0x5431) with its door, 0x32, and the dragon: a block of 6 x 6 tiles (`pinta_jefe`,
0x6DB4) with the face from 0x9946 in green (0xC0, table 0x8266). Until it is beaten it comes out on entering; once
beaten, it leaves its chest with the key until it is taken.

## The ten rooms

The same in all three rounds, with the doors in the same places (0x7E21, one list per round): each room is a
drawing of 19 rows at two tiles per byte (0xAACE + n x 0x10A), its walls (0xB832 or 0xB84A, depending on the room),
its chest (0x811C), its platform, which comes and goes (0x813A), and its enemies (0x7D81). Room 9 holds the second
dragon, in light blue (0x70).

[![](imagenes/sala_0_x2.png)](imagenes/sala_0.png)
[![](imagenes/sala_1_x2.png)](imagenes/sala_1.png)
[![](imagenes/sala_2_x2.png)](imagenes/sala_2.png)
[![](imagenes/sala_3_x2.png)](imagenes/sala_3.png)
[![](imagenes/sala_4_x2.png)](imagenes/sala_4.png)
[![](imagenes/sala_5_x2.png)](imagenes/sala_5.png)
[![](imagenes/sala_6_x2.png)](imagenes/sala_6.png)
[![](imagenes/sala_7_x2.png)](imagenes/sala_7.png)
[![](imagenes/sala_8_x2.png)](imagenes/sala_8.png)
[![](imagenes/sala_9_x2.png)](imagenes/sala_9.png)

What changes from one round to the next is where each door leads: of the 48 inside doors, none leads to the same
place in all three. The table comes from the ROM (`puertas_ronda` and `tabla_puertas` in `tools/wiz_formatos.py`);
the position is the column and row of the door's top-left tile on the map.

| door | at | round 1 | round 2 | round 3 |
|---|---|---|---|---|
| room 0, 0x01 | 4, 3 | outside | room 0, door 0x03 | outside |
| room 0, 0x02 | 19, 3 | room 0, door 0x04 | room 0, door 0x03 | room 5, door 0x1E |
| room 0, 0x03 | 3, 14 | room 1, door 0x08 | outside | room 7, door 0x27 |
| room 0, 0x04 | 27, 14 | room 0, door 0x01 | room 1, door 0x05 | room 3, door 0x14 |
| room 1, 0x05 | 8, 3 | outside | outside | room 1, door 0x05 |
| room 1, 0x06 | 15, 3 | room 0, door 0x02 | room 1, door 0x0A | tower |
| room 1, 0x07 | 7, 9 | room 0, door 0x02 | outside | room 3, door 0x15 |
| room 1, 0x08 | 26, 9 | room 0, door 0x03 | room 2, door 0x0D | room 1, door 0x0A |
| room 1, 0x09 | 5, 15 | room 2, door 0x0F | room 0, door 0x03 | room 7, door 0x26 |
| room 1, 0x0A | 8, 15 | room 7, door 0x25 | room 0, door 0x04 | room 1, door 0x08 |
| room 1, 0x0B | 11, 15 | outside | room 2, door 0x0F | outside |
| room 2, 0x0C | 6, 7 | room 3, door 0x12 | room 1, door 0x08 | room 0, door 0x01 |
| room 2, 0x0D | 22, 5 | room 2, door 0x0C | room 1, door 0x05 | room 4, door 0x17 |
| room 2, 0x0E | 26, 5 | room 0, door 0x02 | room 0, door 0x01 | room 6, door 0x24 |
| room 2, 0x0F | 4, 14 | room 1, door 0x09 | room 3, door 0x15 | room 5, door 0x19 |
| room 2, 0x10 | 27, 14 | room 1, door 0x08 | room 8, door 0x29 | room 5, door 0x1D |
| room 3, 0x11 | 18, 15 | room 1, door 0x08 | room 4, door 0x18 | room 8, door 0x29 |
| room 3, 0x12 | 27, 1 | room 2, door 0x0C | room 2, door 0x0C | room 8, door 0x2B |
| room 3, 0x13 | 3, 15 | room 4, door 0x17 | room 2, door 0x0C | room 8, door 0x2A |
| room 3, 0x14 | 27, 15 | room 3, door 0x15 | room 2, door 0x0C | room 3, door 0x13 |
| room 3, 0x15 | 3, 2 | room 3, door 0x15 | room 2, door 0x0C | room 1, door 0x07 |
| room 4, 0x16 | 18, 5 | outside | room 8, door 0x28 | room 9, door 0x2C |
| room 4, 0x17 | 3, 9 | room 3, door 0x13 | room 5, door 0x19 | room 2, door 0x0F |
| room 4, 0x18 | 19, 9 | room 5, door 0x19 | room 9, door 0x2C | room 2, door 0x0F |
| room 5, 0x19 | 5, 9 | room 4, door 0x18 | room 0, door 0x01 | room 5, door 0x1F |
| room 5, 0x1A | 20, 9 | tower | outside | room 0, door 0x01 |
| room 5, 0x1B | 23, 9 | room 6, door 0x20 | room 6, door 0x20 | outside |
| room 5, 0x1C | 26, 9 | room 4, door 0x17 | room 6, door 0x22 | tower |
| room 5, 0x1D | 5, 15 | room 7, door 0x26 | room 1, door 0x06 | room 2, door 0x10 |
| room 5, 0x1E | 15, 15 | room 2, door 0x0F | room 7, door 0x26 | room 0, door 0x01 |
| room 5, 0x1F | 25, 15 | room 6, door 0x21 | room 4, door 0x16 | room 6, door 0x20 |
| room 6, 0x20 | 3, 9 | room 5, door 0x1B | room 1, door 0x06 | room 8, door 0x28 |
| room 6, 0x21 | 4, 15 | room 5, door 0x1F | room 2, door 0x0D | room 0, door 0x01 |
| room 6, 0x22 | 7, 15 | room 3, door 0x12 | room 8, door 0x29 | room 9, door 0x2F |
| room 6, 0x23 | 10, 15 | room 1, door 0x08 | room 5, door 0x1E | room 3, door 0x15 |
| room 6, 0x24 | 26, 15 | room 2, door 0x0F | room 9, door 0x2E | room 8, door 0x2A |
| room 7, 0x25 | 4, 4 | room 7, door 0x2D | outside | room 1, door 0x05 |
| room 7, 0x26 | 4, 15 | room 5, door 0x1D | room 3, door 0x11 | room 7, door 0x2D |
| room 7, 0x27 | 17, 15 | room 8, door 0x2A | outside | room 0, door 0x01 |
| room 7, 0x2D | 25, 15 | room 7, door 0x25 | room 8, door 0x28 | room 7, door 0x26 |
| room 8, 0x28 | 26, 3 | room 4, door 0x17 | room 9, door 0x2C | room 9, door 0x2E |
| room 8, 0x29 | 16, 6 | outside | room 5, door 0x1C | room 3, door 0x12 |
| room 8, 0x2A | 4, 9 | room 7, door 0x27 | room 1, door 0x0B | room 3, door 0x11 |
| room 8, 0x2B | 26, 9 | room 9, door 0x2C | room 7, door 0x25 | room 8, door 0x2A |
| room 9, 0x2C | 15, 3 | room 8, door 0x2B | room 9, door 0x2C | room 8, door 0x2A |
| room 9, 0x2E | 3, 9 | tower | outside | room 0, door 0x03 |
| room 9, 0x2F | 27, 9 | outside | tower | room 5, door 0x19 |
| zone 1, 0x32 | 3, 10 | outside | outside | outside |

## The tower (zone 3)

[![](imagenes/zona3.png)](imagenes/zona3.png)

Two hundred rows that the screen travels up and down with Wiz (`mueve_zona3`, 0x782F): each block of 8 rows is a
drawing from 0xB532 given by table 0x7C89. The platforms (0x7CBC) come and go between two columns
(`mueve_plataformas`, 0x5FD1) and are drawn here at their starting place. At the very top is tile 0xAA, the way into
the third dragon's room; falling off the bottom leads back outdoors. In round 3 the tower has switches that change
when the edges are crossed, and without them it turns back (`vuelta_zona3`, 0x78DE). The picture is shown at full
size: 224 x 1,600.

## Zone 4, the third dragon

[![](imagenes/zona4_x2.png)](imagenes/zona4.png)

Drawing 0xB8A2 (`entra_zona4`, 0x5485) with the dragon in magenta (0xD0).

## The exit

[![](imagenes/salida_x2.png)](imagenes/salida.png)

Once the third dragon is beaten, on reaching the edge the screen scrolls by itself for 24 columns (0xBB36;
`mueve_salida`, 0x68E7) and the princess appears, on the other side of a gap in the floor. The drawings for this part
(0xBF2E and 0xBF8E) are loaded into the door's characters (`pinta_salida`, 0x694A). The bridge laid by the keys is 5
tiles (0x8112).
