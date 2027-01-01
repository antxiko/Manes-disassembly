#!/usr/bin/env python3
"""Un piloto para los cuatro pisos. Primero pregunta al propio juego que pasa en cada sitio con cada tecla, sin bichos, y calcula lo que falta
hasta la salida desde todos. Luego juega de verdad, solo con las teclas: ensaya cada paso en una copia de la maquina y elige."""
import heapq
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

VUELTA = (0x97FF, 0x98DE, 0x9971, 0x99C5)                                   # el principio de la vuelta de cada piso
MUERE, HECHO, PORTADA = 0x809D, 0x80C9, 0x8247
LADO = ("arriba", "derecha", "abajo", "izquierda")
X, Y = 0xDB98, 0xDB99


class Partida:
    def __init__(self, piso=0, m=None):
        """piso, de 0 a 3. Si no es el primero, se escribe su numero en la memoria antes de empezar."""
        m = self.m = m or Maquina()
        self.ve, self.fin, self.n = None, None, 0
        m.hasta(PORTADA, tope=3000)
        m.cuadros(5)
        m.pulsa("espacio")
        m.hasta(0x8106, tope=900)
        m.pulsa()
        m.mem[0xDB90] = piso
        self.llega(tope=3000)

    def b(self, a):
        return self.m.mem[a]

    def piso(self):
        return self.b(0xDB90) & 3

    def hasta(self, *a, tope=600):
        for _ in range(tope):
            r = self.m.hasta(*a, tope=1)
            if self.ve:
                self.ve()
            if r is not None:
                return r
        raise AssertionError("no llega a %s: %04X" % ([hex(z) for z in a], self.m.z.pc))

    def llega(self, tope=3000):
        """Hasta que empieza la primera vuelta del piso."""
        self.hasta(*VUELTA, tope=tope)

    def yo(self):
        return self.b(X), self.b(Y)

    def vuelta(self, *teclas):
        self.m.pulsa(*teclas)
        self.n += 1
        r = self.hasta(VUELTA[self.piso()], MUERE, HECHO, tope=900)
        if r in (MUERE, HECHO):
            self.fin = {MUERE: "muere", HECHO: "hecho"}[r]

    def una(self, *teclas):
        """Hasta que le toca moverse y, si salta, hasta que cae."""
        for _ in range(4):
            toca = self.b(0xDC3C) == 1
            self.vuelta(*teclas)
            if self.fin:
                return
            if toca:
                break
        while self.b(0xDCE2) and not self.fin:
            self.vuelta()

    # ------------------------------------------------------------------ el plano
    def sin_nadie(self):
        """Los bichos, las balsas, los carambanos y la lava, parados y fuera."""
        for a in (0xDC2E, 0xDC2F, 0xDC30, 0xDC58):
            self.m.mem[a] = 200
        for a in (0xDC13, 0xDC1B, 0xDC23):
            self.m.mem[a] = 0
        self.m.mem[0xDC3C] = 1

    def plano(self):
        """{sitio: lo que falta} y los pasos: [(de, tecla, a, lo que cuesta)]."""
        if self.piso() == 1:
            return self.plano_del_agua()
        m, ve = self.m, self.ve
        self.ve, e0 = None, m.guarda()
        ops = [(t,) for t in LADO] + [()] + [(t, "espacio") for t in LADO]
        self.pasos, vistos, cola, sal = [], {self.yo()}, [self.yo()], set()
        for z in cola:
            for o in ops:
                m.recupera(e0)
                m.mem[X], m.mem[Y] = z
                for a in (0xDC02, 0xDC03, 0xDC56, 0xDC57):
                    m.mem[a] = 0
                m.mem[0xDC0B] = LADO.index(o[0]) if False else {"arriba": 0, "abajo": 1, "izquierda": 2, "derecha": 3}.get(o[0], 0) if o else 0
                self.sin_nadie()
                self.fin, n = None, 1
                self.una(*o)
                if len(o) > 1 and self.piso() == 0 and not self.fin:         # primero golpea la piedra; luego pasa
                    self.sin_nadie()
                    self.una(o[0])
                    n = 3
                if len(o) > 1 and self.piso() in (1, 3):
                    n = 6
                w = self.yo()
                if self.fin == "muere":
                    continue
                if self.fin == "hecho":
                    sal.add(z)
                if w != z or self.fin:
                    self.pasos.append((z, o, w, n))
                    if w not in vistos and not self.fin:
                        vistos.add(w)
                        cola.append(w)
        m.recupera(e0)
        self.ve, self.fin = ve, None
        vuelta = {}
        for z, o, w, n in self.pasos:
            vuelta.setdefault(w, []).append((z, n))
        d = {z: 1 for z in sal}
        cola = [(1, z) for z in sal]
        while cola:
            k, z = heapq.heappop(cola)
            if k > d[z]:
                continue
            for w, n in vuelta.get(z, ()):
                if k + n < d.get(w, 99999):
                    d[w] = k + n
                    heapq.heappush(cola, (k + n, w))
        self.d = d
        return d

    def plano_del_agua(self):
        """Por donde se cabe, agua incluida: las balsas y los saltos ya los encontrara al ensayar."""
        t = bytes(self.m.mem[0xC000:0xC000 + 72 * 78])

        def cabe(x, y):
            return 0 <= x < 71 and 0 <= y < 77 and all(t[72 * (y + j) + x + i] < 0x43 for i in (0, 1) for j in (0, 1))
        self.agua = {(x, y) for x in range(71) for y in range(77) if cabe(x, y) and any(0x0D <= t[72 * (y + j) + x + i] < 0x1C for i in (0, 1) for j in (0, 1))}
        self.d, cola = {(68, 75): 1}, [(68, 75)]
        for x, y in cola:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                w = x + a, y + b
                if w not in self.d and cabe(*w):
                    self.d[w] = self.d[x, y] + 1
                    cola.append(w)
        self.pasos = []
        return self.d

    # ------------------------------------------------------------------ jugar
    def nota(self):
        if self.fin == "muere":
            return -99999
        if self.fin == "hecho":
            return 99999
        return -self.d.get(self.yo(), 500)

    # ------------------------------------------------------------------ el agua
    def tierra(self, z):
        """Los sitios secos a los que se llega andando desde Z, y como: {sitio: (el de antes, tecla)}."""
        r, cola = {z: None}, [z]
        for x, y in cola:
            for t, a, b in (("derecha", 1, 0), ("izquierda", -1, 0), ("abajo", 0, 1), ("arriba", 0, -1)):
                w = x + a, y + b
                if w in self.d and w not in self.agua and w not in r:
                    r[w] = (x, y), t
                    cola.append(w)
        return r

    def orillas(self, r):
        return [z for z in r if any((z[0] + a, z[1] + b) in self.agua for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]

    def cruza(self, sabidos, largo=260, cabe=14):
        """Desde la orilla, a que otras tierras se llega en balsa y a saltos: [(sitio, maquina, teclas)]. Busca por capas de tiempo."""
        m = self.m
        aqui = set(self.tierra(self.yo()))
        sabidos = set(sabidos) | aqui
        capas, salen = {0: {self.yo(): (m.guarda(), ())}}, []
        for t in range(largo):
            sitios = sorted(capas.pop(t, {}).items(), key=lambda q: (q[0] not in aqui, self.d[q[0]]))[:cabe]
            for z, (e, js) in sitios:
                x, y = z
                for o in [()] + [(k,) + q for k, a, b in (("arriba", 0, -1), ("derecha", 1, 0), ("abajo", 0, 1), ("izquierda", -1, 0))
                                 for q in ((), ("espacio",)) if z not in aqui or (x + a, y + b) in self.agua]:
                    m.recupera(e)
                    self.fin, self.n = None, 0
                    self.una(*o)
                    w = self.yo()
                    if self.fin == "muere" or w not in self.d or w in aqui and o:
                        continue
                    if w not in self.agua and w not in aqui:
                        if w not in sabidos:
                            sabidos |= set(self.tierra(w))
                            salen.append((w, m.guarda(), js + (o,)))
                        continue
                    c = capas.setdefault(t + self.n, {})
                    if w not in c:
                        c[w] = m.guarda(), js + (o,)
        return salen

    def ruta(self, dice=None):
        """Las teclas desde aqui hasta la salida, de tierra en tierra, empezando por las que quedan mas cerca. La maquina se queda como estaba."""
        m, ve = self.m, self.ve
        self.ve, e0, n0 = None, m.guarda(), self.n
        sabidos, cola, k = set(self.tierra(self.yo())), [(0, 0, self.yo(), e0, ())], 0
        while cola:
            _, _, z, e, js = heapq.heappop(cola)
            m.recupera(e)
            self.fin, r = None, self.tierra(z)
            if min(self.d[q] for q in r) == 1:
                m.recupera(e0)
                self.ve, self.fin, self.n = ve, None, n0
                return js + tuple(self.pasos_por_tierra((68, 75), r))
            for q in sorted(self.orillas(r), key=lambda q: self.d[q]):
                m.recupera(e)
                self.fin, an = None, ()
                for o in self.pasos_por_tierra(q, r):
                    a = self.yo()
                    while self.yo() == a and len(an) < 500:
                        self.una(*o)
                        an += (o,)
                if self.yo() != q or self.fin:
                    if dice:
                        dice("no llega a %s: %s %s" % (q, self.yo(), self.fin))
                    self.fin = None
                    continue
                for w, e2, js2 in self.cruza(sabidos):
                    t = self.tierra(w)
                    sabidos |= set(t)
                    k += 1
                    heapq.heappush(cola, (min(self.d[x] for x in t), k, w, e2, js + an + js2))
                    if dice:
                        dice("de %s a %s, le faltan %d; %d pasos" % (q, w, min(self.d[x] for x in t), len(js + an + js2)))
        m.recupera(e0)
        self.ve, self.fin, self.n = ve, None, n0

    def pasos_por_tierra(self, z, r):
        js = []
        while r[z]:
            z, t = r[z]
            js.append((t,))
        return reversed(js)

    def balsas(self):
        """Donde anda cada una."""
        return bytes(self.b(0xE100 + 32 * k + q) for k in range(15) for q in (0, 1, 2, 6)) if self.piso() == 1 else 0

    def juega(self, hondo=6, ancho=12, cuantas=2):
        m, ve = self.m, self.ve
        self.ve, e0 = None, m.guarda()
        ops = [(t,) for t in LADO] + [()] + [(t, "espacio") for t in LADO]
        if self.piso() == 1:                                                # las balsas van despacio: tambien, esperar un rato
            ops.append(("quieto",))
        haz = [(0, [], e0, None)]
        for _ in range(hondo):
            nuevo, vistos = [], set()
            for v, js, e, fin in haz:
                if fin:
                    nuevo.append((v, js, e, fin))
                    continue
                for o in ops:
                    m.recupera(e)
                    self.fin = None
                    for _ in range(5 if o == ("quieto",) else 1):
                        if not self.fin:
                            self.una(*(() if o == ("quieto",) else o))
                    c = self.yo(), bytes(m.mem[0xDC06:0xDC28]), self.fin, self.b(0xDC56), self.b(0xDC57), self.b(0xDC58) if self.piso() == 1 else 0, self.balsas()
                    if c in vistos:
                        continue
                    vistos.add(c)
                    nuevo.append((self.nota() - len(js) / 50, js + [o], m.guarda(), self.fin))
            nuevo.sort(key=lambda z: -z[0])
            haz = nuevo[:ancho]
        m.recupera(e0)
        self.ve, self.fin = ve, None
        for o in haz[0][1][:cuantas]:
            for _ in range(5 if o == ("quieto",) else 1):
                self.una(*(() if o == ("quieto",) else o))
                if self.fin:
                    m.pulsa()
                    return
