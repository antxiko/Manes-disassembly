# Manes - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Manes** (ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 7,016 bytes of code and 9,368 of named data; not one byte unassigned.
- **41.5 %** of the instructions commented, 435 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- All four layouts, with the way through: [THE FLOORS](docs/THE-FLOORS.md).
- The key that kills you and the difficulty that never rises: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Manes-disassembly/>
(in Spanish: <https://antxiko.github.io/Manes-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `manes.rom` (sha1 `2729bb0e...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
