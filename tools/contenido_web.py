#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Manes'
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/Manes-disassembly'
SHA1 = '2729bb0e68a64af525df4c5d9687bae07245980a'
TAM = 16384
CODIGO = 7016
DATOS = 9368
RUTINAS = 435
INSTRUCCIONES = 3484
COMENTARIOS = 1446


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Manes</em> es un juego de Zap para ASCII, de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Manes</em> is a 1984 ASCII/Zap game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Manes - desensamblado comentado',
        'claim': 'Escaleras, agua, hielo y lava. Aqu&iacute; est&aacute;n <b>los cuatro planos enteros y c&oacute;mo se sale de '
                 'cada uno</b>, la tecla que te mata y una dificultad que ten&iacute;a que subir y no sube.',
        'ficha': ['<b>ASCII, 1984</b>', 'hecho por <b>Zap</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>2729bb0e...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Manes - commented disassembly',
        'claim': 'Ladders, water, ice and lava. Here are <b>all four layouts and the way out of each</b>, the key that kills '
                 'you, and a difficulty that was meant to rise and never does.',
        'ficha': ['<b>ASCII, 1984</b>', 'made by <b>Zap</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>2729bb0e...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'the four floors, played through', 'los cuatro pisos, jugados'),
  ('THE-FLOORS.html',
   'LOS-PISOS.html',
   'The floors',
   'Los pisos',
   'the layouts, with the way through',
   'los planos, con el camino'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'a tune for each floor, in MP3',
   'una m&uacute;sica por piso, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'a deadly key and fifteen rafts', 'una tecla mortal y quince balsas')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
