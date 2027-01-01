# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 7.016 bytes |
| Datos | 9.368 bytes |
| Instrucciones | 3.484 |
| Comentadas | 1.446, el 41,5 % |
| Rutinas y etiquetas | 435 |
| sha1 del volcado | `2729bb0e68a64af525df4c5d9687bae07245980a` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 241 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Un mapa hecho con 51 piezas

Cada piso tiene 72 por 78 caracteres: 5.616. Los cuatro serían 22 KB, más que el cartucho entero. Por eso van en **piezas de 6 por 6 caracteres**, 51 en total para los cuatro, y cada plano es una lista de 156 piezas. Lo monta `monta_el_mapa` (0x918E).

## El mapa es lo que se ve

No hay una lista de muros. Para saber si se puede pasar, el juego mira **qué dibujo hay** en ese sitio del mapa: los primeros son aire, los siguientes escalera, luego piedra que se rompe y, a partir de ahí, muro. Al romper una piedra cambia el dibujo por otro de suelo, y ya se pasa.

La lava y las balsas funcionan igual: el juego las escribe en el mapa.

## Los carámbanos

Están apuntados uno a uno: al empezar el piso, el juego recorre el mapa y hace una lista de todas las puntas. En cada vuelta, cada una tiene **una posibilidad entre 256** de empezar a temblar.

## Los sprites

![los dibujos](../imagenes/figuras.png)

*El hombre son dos sprites, uno encima del otro: el rojo y el blanco.*

## Lo que sobra

- Una rutina de dividir, otra de pintar un carácter, dos del sonido y otras dos que no acaban en nada. No las llama nadie.

## Qué se ha comprobado

- Los cuatro pisos, cada uno entero y solo con las teclas. Para empezar en el 2, el 3 y el 4 escribimos su número en la memoria.
- El programa pregunta antes al juego qué pasa en cada sitio y ensaya cada paso en una copia de la máquina, cosa que un jugador no puede hacer.
- En el agua, la ruta de 552 pasos está calculada por delante y va guardada en `tools/ruta_del_agua.json`.
- La tecla E, y que las otras siete no hacen nada.
- No hemos jugado con joystick.
- No está probado en un MSX de verdad.
