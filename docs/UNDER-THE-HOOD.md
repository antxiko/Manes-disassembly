# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 7,016 bytes |
| Data | 9,368 bytes |
| Instructions | 3,484 |
| Commented | 1,446, 41.5% |
| Routines and labels | 435 |
| sha1 of the dump | `2729bb0e68a64af525df4c5d9687bae07245980a` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 241 are written by hand, on top of the routine names; the rest say which variable, which data or which routine each thing is.

## A map made of 51 pieces

Each floor is 72 by 78 characters: 5,616. All four would take 22 KB, more than the whole cartridge. So they are stored as **pieces of 6 by 6 characters**, 51 in all for the four floors, and each layout is a list of 156 pieces. `monta_el_mapa` (0x918E) puts it together.

## The map is what you see

There is no list of walls. To know whether you can pass, the game looks at **which picture is there** on the map: the first ones are air, the next are ladder, then breakable stone and, from there on, wall. Breaking a stone swaps its picture for one of floor, and then you can walk through.

Lava and rafts work the same way: the game writes them on the map.

## The icicles

They are listed one by one: when the floor starts, the game goes over the map and makes a list of all the tips. Every turn, each one has **one chance in 256** of starting to tremble.

## The sprites

![the drawings](imagenes/figuras.png)

*The man is two sprites, one on top of the other: the red and the white.*

## Left over

- A division routine, another that prints a character, two for sound and another two that lead nowhere. Nobody calls them.

## What has been checked

- All four floors, each one complete and with the keys only. To start on 2, 3 and 4 we wrote their number in memory.
- The program first asks the game what happens at each spot and tries every step on a copy of the machine, which a player cannot do.
- On the water, the 552-step route is worked out in advance and is kept in `tools/ruta_del_agua.json`.
- The E key, and that the other seven do nothing.
- We have not played with a joystick.
- It has not been tested on a real MSX.
