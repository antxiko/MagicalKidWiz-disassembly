# The music

Nine tunes, played by the cartridge's own sound engine on our emulator and turned into MP3 with an AY-3-8910 written
in Python (`tools/musica.py` and `tools/motor_musica.py`). The sound effects are not here. The ones that start over
are heard once in full and fade out over 8 more seconds.

| | tune | when | length | |
|---|---|---|---|---|
| 0x8749 | Outdoors | zone 0 (tune 1 in table 0x873D) | 864 frames, 14.4 s, and loop | <audio controls preload="none" src="audio/01_exterior.mp3"></audio> |
| 0x8B1D | The rooms | zone 2 (tune 2) | the same | <audio controls preload="none" src="audio/02_salas.mp3"></audio> |
| 0x8B24 | The tower | zone 3 (tune 3) | the same | <audio controls preload="none" src="audio/03_zona3.mp3"></audio> |
| 0x8F8D | The big enemy | while it flies (tune 4, `pide_enemigo_grande_ya`, 0x454D) | 84 frames, 1.4 s, and loop | <audio controls preload="none" src="audio/04_enemigo_grande.mp3"></audio> |
| 0x8673 | The dragon | when it starts (tune 5, `arranca_el_jefe`, 0x42E2) | 448 frames, 7.5 s, and loop | <audio controls preload="none" src="audio/05_jefe.mp3"></audio> |
| 0x8B4D | READY | before playing, on every entry (0x409C) | 271 frames, 4.5 s | <audio controls preload="none" src="audio/06_ready.mp3"></audio> |
| 0x8E59 | GAME OVER | out of lives (0x41B2) | 77 frames, 1.3 s | <audio controls preload="none" src="audio/08_game_over.mp3"></audio> |
| 0x8D2B | The ending | after the 100,000 points of the third round (0x6ABB) | 513 frames, 8.6 s, and loop | <audio controls preload="none" src="audio/09_final.mp3"></audio> |
| 0x86BD | Round cleared | on reaching the princess (0x4E55) | 513 frames, 8.6 s | <audio controls preload="none" src="audio/10_ronda_acabada.mp3"></audio> |

**The rooms and the tower have no tune of their own.** The headers at 0x8B1D and 0x8B24 are 7 bytes: all three
channels point to the same list, the second or the third of the outdoor tune (0x8B88 and 0x89E6). The three voices
play in unison, the same note on all three channels.

## How it is checked

All nine were also played in openMSX with the cartridge itself (`tools/omsx_psg.tcl`, a Philips VG-8020 with no
window, requesting each tune with `suena`) and the PSG registers written frame by frame were compared with those of
our engine (`tools/coteja_psg.py`, `make coteja-psg`): not one register differs in 6,350 frames.
`tests/test_musica.py` compares again against the recording (`tests/datos/psg_openmsx.txt`).

## The engine

`suena` (0x6EC8) starts a tune or an effect: the first byte says whether it is a tune (0xFF) or an effect (0x00), and
the addresses of the three channels' lists follow. An effect saves what the channel was playing and gives it back
when it ends. Every frame the interrupt calls `toca_sonido` (0x6DFF), and `toca_canal` (0x6E16) reads the next byte
when the note ends: 0x0_ is a rest, 0xF_ a command, and anything else a note, with the octave in the high digit and
the note in the low one (the periods, at 0x95CE). In the demo the music is muted (0xC09A = 0).
