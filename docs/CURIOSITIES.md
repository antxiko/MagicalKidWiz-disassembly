# Curiosities

## Invisible dragons

`arranca_el_jefe` (0x42E2) puts the dragon's face on the screen and colours it (0xC146): 0xC0 in zone 1, 0x70 in room
9 and 0xD0 in zone 4. But room 9's colour is only set once the zone 1 dragon has been beaten (0xC077), and zone 4's
only once the two before it have (0xC077 and 0xC078). Otherwise the face is drawn in colour 0, which is transparent:
the dragon starts all the same, with its music, but cannot be seen. The six cases, running the routine, are in
`tests/test_secretos.py` (class `JefeSinColor`).

The outdoor doors come in this order: the rooms in strip 0x1E, zone 1 in 0x3A and the tower in 0x5C
([The rounds](THE-ROUNDS.html)).

## Two fake princesses

Only the third round really ends. In the first two the princess says **SORRY! I'M NOT REALLY A PRINCESS. TRY NEXT
ROUND!** (0x85CA) and the game moves on to the next one with dragons and keys reset. The ending text speaks of "the
beautiful princess"; the only real one waits after the 100,000 points of the ending.

## The life every eight enemies hardly ever drops

`puntos_del_enemigo` (0x5B51) counts the dead enemies (0xC14B) and, every eight, drops an extra life. But first it
looks at the hundreds digit of the score (0xC064), right after adding the enemy's points, and goes on only if it is 0:

```
ld a,(0c14bh) / inc a / ld (0c14bh),a / and 007h / ret nz     ; every 8
ld a,(0c064h) / and a / ret nz                                ; only with the hundreds at 0
```

With a 100-point enemy, the life only drops if the score ended in 9xx: one case in ten. In `tests/test_secretos.py`
(class `Puntos`) the eighth enemy is killed with each of the ten possible digits and only one gives the life.

## You choose the prize

Outdoor blocks do not carry a fixed prize: what comes out is given by Wiz's shot count (0xC0CE) in its three low
bits, 0 to 7 ([The game](THE-GAME.html)). By counting shots you can pick the book (+1 of each object) or the clock,
and dodge the three skulls.

## The next game, with no enemies

0xC061 flips between 0 and 1 at every ending of the game (0x6AF8) and is only cleared when the computer is switched on
(0x4049). With 1, `mueve_enemigos` (0x6073) returns before moving the four enemies and before making them appear: the
game played after finishing has no small enemies. The one after that has them again. With 0xC061 at 0, enemies appear
in 600 frames of play; at 1, none (class `SegundaVuelta`).

## Doors that lead to themselves

In the door table ([The rounds](THE-ROUNDS.html)) there are three that leave you where you were: door 0x15 of room 3
in round 1, door 0x2C of room 9 in round 2 and door 0x05 of room 1 in round 3.

## Three writes to the ROM

Three instructions write to cartridge addresses, which are ROM, and do nothing. All three point at the low byte of
another instruction's operand:

| writes | to | which is the low byte of |
|---|---|---|
| 0x4014 | 0x401C | `call pagina2_cartucho` (0x401B) |
| 0x6F51 | 0x6FEB | `call tecla_pulsada` (0x6FEA) |
| 0x7046 | 0x40A3 | `ld a,(0c000h)` (0x40A2), the first of `bucle_del_juego` |

It is self-modifying code, and that only works in RAM.

## The texts, with their own alphabet

The texts are not ASCII: tile 0x40 is the space, 0x5D the hyphen, 0x5E the exclamation mark, 0x5F the full stop and
0x5B the apostrophe. In the ROM you read `@WIZARD]WIZ@HAS@COME@TO` (0x6BC9) or `SORRY^@@I[M@NOT` (0x85CD).
