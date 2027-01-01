#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los planos salen de las tablas de la ROM; las partidas van con el
teclado, con el piloto de partida.py. Para empezar en un piso que no es el primero se escribe su numero en la memoria.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


PISOS = ("escaleras", "agua", "hielo", "lava")


def mapa(v, n):
    """El plano N entero: 12 por 13 piezas de 6 por 6 caracteres."""
    im = Image.new("RGB", (576, 624))
    px = im.load()
    for q in range(156):
        p = ROM[0x2F43 + 156 * n + q]
        for k in range(36):
            t = ROM[0x2817 + 36 * p + k]
            x0, y0 = 8 * (6 * (q % 12) + k % 6), 8 * (6 * (q // 12) + k // 6)
            for r in range(8):
                a, b = v[8 * t + r], v[0x2000 + 8 * t + r]
                for z in range(8):
                    px[x0 + z, y0 + r] = tuple(vdp.PALETA[(b >> 4 if a >> (7 - z) & 1 else b & 15) or 1])
    return im


def raya(im, sitios):
    d = ImageDraw.Draw(im)
    r = [(8 * x + 8, 8 * y + 8) for x, y in sitios]
    d.line(r, fill=(0, 0, 0), width=7)
    d.line(r, fill=(255, 255, 255), width=3)


def guarda_mapa(im, nombre):
    im.save(os.path.join(CAR, nombre + ".png"), optimize=True)
    im.resize((384, 416), Image.LANCZOS).save(os.path.join(CAR, nombre + "_peq.png"), optimize=True)


def portada():
    m = Maquina()
    m.hasta(J.PORTADA, tope=3000)
    m.cuadros(5)
    png(m, "portada")


def piso(n, **kw):
    """Un piso, desde arriba hasta la salida, y su plano con el camino."""
    p = J.Partida(n)
    m = p.m
    v = bytes(m.vram)
    c = p.ve = Cinta(m, 4)
    sitios, muertes = [p.yo()], 0
    p.plano()
    c.t, ini = [], m.cuadro
    while True:
        p.juega(**kw)
        sitios.append(p.yo())
        if p.fin == "muere":
            muertes += 1
            p.fin = None
            p.llega()
            c.t, sitios, ini = [], [p.yo()], m.cuadro
        if p.fin == "hecho":
            break
    fin = m.cuadro
    for _ in range(60):
        m.cuadros(1)
        c()
    print(PISOS[n], "muertes", muertes, "segundos %.1f" % ((fin - ini) / 60), "energia", m.w(0xDB96), flush=True)
    gif(c.t, PISOS[n])
    im = mapa(v, n)
    raya(im, sitios)
    guarda_mapa(im, "camino_" + PISOS[n])


def escaleras():
    piso(0)


def agua():
    """El camino entre las islas lo busca partida.ruta, por delante, con copias de la maquina; luego se juega con esas teclas."""
    import json
    p = J.Partida(1)
    m = p.m
    v = bytes(m.vram)
    p.plano()
    fich = os.path.join(AQUI, "ruta_del_agua.json")
    if os.path.exists(fich):
        with open(fich) as f:
            js = json.load(f)
    else:
        js = p.ruta()
    c, sitios, ini = Cinta(m, 4), [p.yo()], m.cuadro
    p.ve = c
    for o in js:
        p.una(*o)
        sitios.append(p.yo())
    while not p.fin:
        p.una("abajo")
    fin = m.cuadro
    for _ in range(60):
        m.cuadros(1)
        c()
    print("agua", p.fin, "segundos %.1f" % ((fin - ini) / 60), "energia", m.w(0xDB96), flush=True)
    gif(c.t, "agua")
    im = mapa(v, 1)
    raya(im, sitios)
    guarda_mapa(im, "camino_agua")


def hielo():
    piso(2)


def lava():
    piso(3)


def mapas():
    m = Maquina()
    m.hasta(J.PORTADA, tope=3000)
    m.cuadros(5)
    for n in range(4):
        mapa(bytes(m.vram), n).save(os.path.join(CAR, "plano_%s.png" % PISOS[n]), optimize=True)


def muere():
    """La tecla E: el hombre muere en el sitio."""
    p = J.Partida(0)
    m = p.m
    c = p.ve = Cinta(m, 3)
    for _ in range(6):
        p.una("abajo")
        c.t = c.t[-20:]
    p.una("e")
    for _ in range(240):
        m.cuadros(1)
        c()
    gif(c.t, "muere")


def figuras():
    """Los 64 dibujos de los sprites, en blanco sobre negro."""
    w = Image.new("RGB", (16 * 40 + 8, 4 * 40 + 8), (70, 70, 70))
    px = w.load()
    for n in range(64):
        for y in range(32):
            for x in range(32):
                v = ROM[0x2057 + 32 * n + y // 2 + 16 * (x // 16)] >> (7 - x // 2 % 8) & 1 if 0x2057 + 32 * n + 31 < 0x2817 else 0
                px[8 + 40 * (n % 16) + x, 8 + 40 * (n // 16) + y] = (255, 255, 255) if v else (0, 0, 0)
    w.save(os.path.join(CAR, "figuras.png"))


TOCA = {"titulo": (0x8282, 0, 24), "piso_1": (0x82A5, 0, 16), "piso_2": (0x82A5, 1, 16), "piso_3": (0x82A5, 2, 16), "piso_4": (0x82A5, 3, 16), "morir": (0x926F, 0, 4), "hecho": (0x82F5, 0, 4),
        "andar": (0x86D9, 0, 1), "escalera": (0x86F8, 0, 1), "caer": (0x8757, 0, 1), "salto": (0x873D, 0, 2), "resbalon": (0x871D, 0, 1)}


def sonidos():
    """Cada rutina que pone un sonido, llamada a solas; despues la maquina se queda en un bucle y solo corre la interrupcion."""
    p = J.Partida(0)
    m = p.m
    m.mem[0xD800], m.mem[0xD801] = 0x18, 0xFE
    e = m.guarda()
    for n, (a, q, s) in TOCA.items():
        m.recupera(e)
        m.mem[0xE408], m.mem[0xDB90], m.mem[0xDC06], m.mem[0xDC54] = 0, q, 1, 0
        for r in (8, 9, 10):
            m.psg[r] = 0
        m.z.sp = 0xF300
        m.mem[0xF300], m.mem[0xF301] = 0x00, 0xD8
        m.z.pc = a

        def corre(t=s):
            for k in range(60 * t):
                m.cuadros(1)
                if k > 3 and not m.mem[0xE408]:
                    break
        graba(m, n, corre)


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    for q in sys.argv[3:] or ["portada", "mapas", "escaleras", "agua", "hielo", "lava", "muere", "figuras", "sonidos"]:
        globals()[q]()
