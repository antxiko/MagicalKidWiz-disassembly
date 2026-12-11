# Magical Kid Wiz - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Magical Kid Wiz** (Sony, hecho por Seibu Kaihatsu, 1986) para MSX: un cartucho de
32 KB sin mapper.

- `src/wiz.asm`: el programa entero, comentado, que vuelve a dar la ROM byte a byte (`make verify`), con cada byte
  explicado como código o como datos con nombre (`make sanity`).
- Las tres rondas dibujadas desde la ROM en mapas 1:1, con la tabla de puertas de cada ronda; cada sprite con la
  rutina que lo coloca; las nueve músicas de su motor, cotejadas con openMSX; la demostración jugada en nuestro
  propio emulador; el truco de la palanca, el 1-5-0, la palanca de pruebas, los dragones invisibles y las princesas
  de mentira.

La web: **https://antxiko.github.io/MagicalKidWiz-disassembly/es/**

## Rehacerlo

La ROM no se distribuye. Pon tu cartucho en la raíz como `wiz.rom` (sha1 `087afebb16bfd96f465fb0d004326d55452bdd81`)
y ejecuta `make`. Los detalles, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Sony y de quien tenga sus derechos. La licencia de `LICENSE` cubre solo las herramientas, los
comentarios, el análisis y la documentación de este repositorio. Ver [AVISO LEGAL](AVISO-LEGAL.md).
