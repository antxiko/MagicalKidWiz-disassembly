# Under the hood

## Rebuilding the ROM

The ROM is not distributed. With yours in the root as `wiz.rom` (32,768 bytes, sha1
`087afebb16bfd96f465fb0d004326d55452bdd81`):

```
make listado verify test
```

`make listado` generates `src/wiz.asm` from the code trace and the notes in `src/mano/`; `make verify` assembles it
with pasmo and checks that the ROM comes out byte for byte; `make sanity` checks that not one byte is left
unexplained. `make imagenes`, `make musica` and `make web` rebuild everything on this site.

## The figures

14,650 bytes of code and 18,118 of data, which add up to the cartridge's 32,768. 812 named routines, 6,881
instructions, 2,804 with a comment: 40.7 %.

## The cartridge in memory

32 KB with no mapper, from 0x4000 to 0xBFFF. The header ("AB" and INIT = 0x4010) is at 0x4000. INIT does not return:
it sets the stack at 0xF300, copies the cartridge's slot from page 1 to page 2 so the whole 32 KB is visible
(`pagina2_cartucho`, 0x41F3), sets up sound and SCREEN 2 and writes into H.TIMI a direct jump to `interrupcion`
(0x4A9A).

## The game frame

The work is split in two places:

- **The interrupt** (`interrupcion`, 0x4A9A), 60 times a second: the frame count (0xC0DE) and, if a game is under
  way, the movement: object 5, the crossing object, Wiz, the shot, the enemy bullet, the dragon's ball and **only one
  of the four enemies each frame** (`mueve_enemigos`, 0x6073). The sound (`toca_sonido`, 0x6DFF) always plays.
- **The loop** (`bucle_del_juego`, 0x40A2) waits for the interrupt and does the rest: it draws the sprites and the
  status bar, reads the buttons and the pause key, checks collisions, the tower, the platforms, the exit, the bridge,
  the dragon and TIME, and scrolls the map.

Collisions with enemies are not always computed: `choques_de_sprites` (0x54E9) only looks at them if the VDP reports
that two sprites touch (bit 5 of the status register).

## RAM

| address | what |
|---|---|
| 0xC000 | demo in progress |
| 0xC003 | the round (0-2) |
| 0xC004 | Wiz: state, Y, X... |
| 0xC00C | lives |
| 0xC013 | the four enemies, 16 bytes each |
| 0xC05B | the M of the trick |
| 0xC061 | flips at every ending of the game ([Curiosities](CURIOSITIES.html)) |
| 0xC063-0xC068 | the score, one digit per byte, from tens to hundreds of thousands |
| 0xC069 | the zone (0-8) |
| 0xC077, 0xC078 | dragons 1 and 2 beaten |
| 0xC08F-0xC098 | how many of each object (0-9); 0xC097, the keys |
| 0xC0CE | shots fired (the blocks' prize) |
| 0xC0DE | frame count, 16 bits |
| 0xC14F-0xC151 | the ailments: no jumping, TIME at 4x, no objects |
| 0xC16B | the enemy bullet |
| 0xC17B | the screen map in RAM: 19 rows by 28 columns (`pinta_mapa`, 0x4813) |
| 0xC3E6 | TIME, 5 digits |

The RAM names used by the listing are in `tools/wiz_datos.py`.

## The formats

Each format has its decoder in `tools/` (`wiz_formatos.py`, `sprites.py`, `motor_musica.py`) and its test in
`tests/`, which compares what is decoded with what the cartridge's routines leave when running on our emulator:

- **Outdoors**: each round is a list of 96 strips (0x7A46) and each strip, 8 columns of 19 tiles (0xA2F6); it is put
  together as `desplaza_izquierda` (0x46FA) does, with the blocks and chests.
- **The rooms, zone 1 and zone 4**: one drawing each over an empty map; the doors, in one table per round
  ([The rounds](THE-ROUNDS.html)).
- **The tower**: rows of blocks that come in from the bottom up (0x7C89) and four platforms (0x7CBC).
- **The texts**: column, row and letters up to 0xFF, with the game's own alphabet.
- **The sprites**: 64 drawings of 16x16 loaded by `carga_sprites` (0x72B3) and swapped depending on the zone
  ([The sprites](THE-SPRITES.html)).
- **The music**: a 7-byte header (0xFF and the lists of the three channels) and one list of bytes per channel
  ([The music](THE-MUSIC.html)).

## The tools

| | what it does |
|---|---|
| `tools/wiz_run.py` | the cartridge on a Z80 written in Python, with a VDP and just enough BIOS: the tests, the GIF and the checks |
| `tools/mapas.py`, `tools/pantallas.py` | the maps and screens, from the ROM |
| `tools/sprites.py`, `tools/personajes.py` | the drawings and the characters, with the routines that place them translated to Python |
| `tools/gif_demo.py` | the demo, played by the cartridge in `wiz_run` |
| `tools/gif_juego.py` | the enemies and dragons, played by the cartridge: a real game with the round and the place written into RAM on entry |
| `tools/musica.py`, `tools/motor_musica.py` | the music, with the cartridge's engine and an AY-3-8910 in Python |
| `tools/coteja_psg.py`, `tools/omsx_psg.tcl` | the check of the music against openMSX |
| `tools/check_citas.py` | that every routine quoted on these pages carries its real address |

## Open questions

- **Y 0xFF in zone 1.** `usa_objeto9` (0x5126) gives an extra life if Wiz's Y is 0xFF with the dragon alive
  ([Secrets](SECRETS.html)). Running the routine shows that it happens with that Y, but it has not been checked
  whether Wiz can get there during play.
