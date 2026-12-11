# Secrets and bugs

Everything on this page has been checked by running the cartridge's routines on our emulator
(`tests/test_secretos.py`).

## The M on the title screen: invincible, and choosing the round

On the title screen, joystick 1 in these six directions, one after another: **down, down, right, up, up, left**
(`truco_palanca`, 0x700A, with table 0x81F1). An **M** appears at the top left (0xC05B). A wrong direction starts
the count again, and the six once more switch it off.

With the M:

- **Neither the enemies, nor the dragon's ball, nor the bullets do anything to Wiz**: `choques_de_sprites` (0x54E9)
  returns before looking at them (0x54FE). Prizes, falls and TIME work as usual.
- **Button B on joystick 1 chooses the round** (0x6FA8): each time the title screen reads it, the round goes from 1
  to 2, to 3 and back to 1, and the digit appears beside the M.

Class `TrucoDeLaPalanca`: the M lights up with the six, one wrong direction resets the count, an enemy on top of Wiz
kills him without the M (state 8) and does nothing with it, and button B cycles through the three rounds.

## 1-5-0: fifteen lives

With keys **1, 5 and 0** held together when the game starts from the title screen (0x6FE7), Wiz starts with **15
lives** instead of 3 (0x7335) and with one more of each of the first eight objects (0x734D). Class `Truco150`.

## The test joystick 2

`mando_2_de_prueba` (0x4203) is checked on every frame of play. With the space bar or button A on joystick 1, button
A on joystick 2 and a direction on joystick 2:

| direction | what it does |
|---|---|
| up | TIME goes back to 10,000 |
| right | one of each of the first eight objects |
| down | an extra life drops |
| left | Wiz dies |

Nothing in the game or its texts mentions it. Class `Mando2`, one test per direction and another without joystick
2's button, which does nothing.

## Bugs

- **The life every eight enemies** only drops if the hundreds digit of the score is left at 0, one case in ten
  ([Curiosities](CURIOSITIES.html)).
- **The dragons in room 9 and zone 4 are invisible** if the earlier ones have not been beaten
  ([Curiosities](CURIOSITIES.html)).
- **The game after finishing has no small enemies** (0xC061, [Curiosities](CURIOSITIES.html)).
- **Object 9 in zone 1**: `usa_objeto9` (0x5126) jumps to 0x5B86, which drops an extra life, if Wiz's Y is 0xFF and
  the dragon is still alive (class `VidaDelObjeto9`). Whether Wiz ever gets that Y during play is not known
  ([Under the hood](UNDER-THE-HOOD.html)).
- **Three instructions write to the ROM** and do nothing ([Curiosities](CURIOSITIES.html)).
