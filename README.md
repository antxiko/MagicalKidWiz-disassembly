# Magical Kid Wiz - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **Magical Kid Wiz** (Sony, made by Seibu Kaihatsu, 1986) for the MSX: a 32 KB
cartridge with no mapper.

- `src/wiz.asm`: the whole program, commented, which reassembles the ROM byte by byte (`make verify`), with every
  byte explained as code or as named data (`make sanity`).
- The three rounds drawn from the ROM as 1:1 maps, with the door table of each round; every sprite with the routine
  that places it; the nine tunes of its engine, checked against openMSX; the demo played on our own emulator; the
  joystick trick, 1-5-0, the test joystick, the invisible dragons and the fake princesses.

The website: **https://antxiko.github.io/MagicalKidWiz-disassembly/**

## Rebuilding it

The ROM is not distributed. Put your cartridge in the root as `wiz.rom` (sha1 `087afebb16bfd96f465fb0d004326d55452bdd81`)
and run `make`. The details, in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Sony and its rights holders. The licence in `LICENSE` covers only the tools, the comments, the
analysis and the documentation in this repository. See [LEGAL-NOTICE](LEGAL-NOTICE.md).
