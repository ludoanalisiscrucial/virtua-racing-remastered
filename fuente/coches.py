"""coches.py -> coches.s: los modelos de los coches, la cabina, las manos y el volante. Lo lanza construir.py."""
import math
import os
import sys

BLANCO, NEGRO, ROJO, GRANATE, AZUL, AMARILLO = 0x22, 0x11, 0x33, 0xFF, 0x44, 0x55
CARBON, GRIS, PLATA, BLANCO_S, GRIS_S = 0x66, 0x77, 0x88, 0x28, 0x67
VERDE = 0xCC


def sombra(c):
    """el mismo color, más oscuro: tramado con negro mate (blanco y rojo tienen su propio tono)"""
    return {BLANCO: BLANCO_S, ROJO: GRANATE, PLATA: 0x78}.get(c, (c & 0xF0) | 6)


class Modelo:
    def __init__(self): self.caras = []

    def cara(self, col, q, fuera=None, modo=0):
        fl = modo | (0x10 if len(q) == 3 else 0) | (0x20 if col >> 4 != col & 15 else 0)
        if fuera:
            a, b, c = q[0], q[1], q[2]
            u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
            n = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
            s = sum(n[i] * fuera[i] for i in range(3))
            assert s, ("cara de canto", q, fuera)
            if s > 0: q = q[::-1]
            fl |= 0x40
        self.caras.append((col, fl, [tuple(int(round(t)) for t in p) for p in q]))

    def par(self, col, q, fuera=None, modo=0):
        """la cara y su simétrica"""
        self.cara(col, q, fuera, modo)
        self.cara(col, [(-x, y, z) for x, y, z in q], fuera and (-fuera[0], fuera[1], fuera[2]), modo)


def monoplaza(p, s, casco, ala, jugador, sombra_suelo=True, delantero=(1, 1), trasero=True, ligero=False):
    m = Modelo(); c = m.cara; d = m.par
    ps, ss = sombra(p), sombra(s)
    # morro: tres secciones (z, media anchura abajo, arriba, y abajo, y arriba)
    e = [(1110, 48, 40, 36, 96), (250, 150, 84, 33, 285), (-420, 225, 140, 33, 420)]
    for (z0, a0, t0, b0, y0), (z1, a1, t1, b1, y1) in zip(e, e[1:]):
        c(s if jugador else p, [(-t0, y0, z0), (t0, y0, z0), (t1, y1, z1), (-t1, y1, z1)], (0, 1, .2), 1)
        d(ps, [(t0, y0, z0), (a0, b0, z0), (a1, b1, z1), (t1, y1, z1)], (1, .3, .1), 1)
    c(ps, [(-40, 96, 1110), (40, 96, 1110), (48, 36, 1110), (-48, 36, 1110)], (0, 0, 1))
    # habitáculo: laterales altos, hueco negro y casco
    d(p, [(140, 420, -420), (225, 33, -420), (290, 33, -800), (205, 420, -1006)], (1, .3, 0))
    c(NEGRO, [(-140, 420, -420), (140, 420, -420), (205, 420, -1006), (-205, 420, -1006)], (0, 1, 0))
    h = [(-72, 430, -900), (72, 430, -900), (72, 430, -720), (-72, 430, -720)]
    a = [(-52, 575, -880), (52, 575, -880), (48, 565, -760), (-48, 565, -760)]
    c(casco, a, (0, 1, 0), 1)
    c(NEGRO, [h[2], h[3], a[3], a[2]], (0, .3, 1), 1)
    d(sombra(casco), [h[1], h[2], a[2], a[1]], (1, .3, 0), 1)
    # toma de aire y capó del motor, en dos facetas por lado
    f = [(-1006, 58, 800, 150, 650, 215, 400), (-1500, 62, 735, 150, 560, 212, 372), (-2230, 34, 470, 90, 390, 150, 285)]
    z0, t0, y0, h0, k0, b0, j0 = f[0]
    c(ps, [(-h0, k0, z0), (h0, k0, z0), (b0, j0, z0), (-b0, j0, z0)], (0, 0, 1))
    c(ps, [(-t0, y0, z0), (t0, y0, z0), (h0, k0, z0), (-h0, k0, z0)], (0, 0, 1))
    c(NEGRO, [(-42, 780, z0 + 4), (42, 780, z0 + 4), (84, 672, z0 + 4), (-84, 672, z0 + 4)], (0, 0, 1), 1)
    for i, ((z0, t0, y0, h0, k0, b0, j0), (z1, t1, y1, h1, k1, b1, j1)) in enumerate(zip(f, f[1:])):
        x, xs = ((p, ps), (s, ss))[i or jugador]    # el del jugador, rojo desde la toma de aire
        c(x, [(-t0, y0, z0), (t0, y0, z0), (t1, y1, z1), (-t1, y1, z1)], (0, 1, -.3))
        d(x, [(t0, y0, z0), (h0, k0, z0), (h1, k1, z1), (t1, y1, z1)], (1, .6, 0))
        d(xs, [(h0, k0, z0), (b0, j0, z0), (b1, j1, z1), (h1, k1, z1)], (1, .3, 0))
    c(ss, [(-34, 470, -2230), (34, 470, -2230), (150, 285, -2230), (-150, 285, -2230)], (0, 0, -1))
    # pontones: boca, tapa, costado (delante claro, detrás del color del capó) y trasera
    d(GRIS_S, [(230, 33, -640), (660, 33, -900), (660, 350, -900), (205, 400, -700)], (.3, 0, 1))
    if not ligero: d(NEGRO, [(300, 90, -672), (600, 90, -856), (600, 300, -856), (290, 330, -672)], (.3, 0, 1), 1)
    d(p, [(205, 400, -700), (660, 350, -900), (686, 330, -1560), (212, 372, -1500)], (0, 1, 0))
    d(s, [(212, 372, -1500), (686, 330, -1560), (560, 290, -2130), (150, 285, -2230)], (0, 1, 0))
    d(ps, [(660, 350, -900), (660, 33, -900), (686, 33, -1560), (686, 330, -1560)], (1, 0, 0))
    d(s, [(686, 330, -1560), (686, 33, -1560), (560, 33, -2130), (560, 290, -2130)], (1, 0, 0))
    d(ss, [(560, 290, -2130), (560, 33, -2130), (150, 33, -2230), (150, 285, -2230)], (0, 0, -1))
    if jugador and not ligero:                  # raya del costado
        d(s, [(662, 250, -930), (662, 190, -930), (688, 190, -1540), (688, 250, -1540)], (1, 0, 0), 1)
    # caja de cambios, difusor y luz
    c(CARBON, [(-120, 285, -2230), (120, 285, -2230), (95, 262, -2850), (-95, 262, -2850)], (0, 1, 0))
    d(NEGRO, [(120, 285, -2230), (150, 60, -2230), (110, 150, -2850), (95, 262, -2850)], (1, 0, 0))
    c(CARBON, [(-95, 262, -2850), (95, 262, -2850), (110, 150, -2850), (-110, 150, -2850)], (0, 0, -1))
    c(ROJO, [(-36, 240, -2854), (36, 240, -2854), (36, 180, -2854), (-36, 180, -2854)], (0, 0, -1), 1)
    c(GRIS_S, [(-440, 40, -2230), (440, 40, -2230), (480, 165, -2700), (-480, 165, -2700)], (0, -.3, -1))
    # alerón trasero: plano, solapa, plano bajo y derivas
    if trasero:
        c(sombra(ala), [(-458, 700, -2560), (458, 700, -2560), (458, 725, -2850), (-458, 725, -2850)], None)
        c(ala, [(-458, 728, -2830), (458, 728, -2830), (458, 810, -2979), (-458, 810, -2979)], None)
        c(s if s != ala else p, [(-200, 744, -2864), (200, 744, -2864), (200, 794, -2954), (-200, 794, -2954)], (0, .6, -1), 1)
        c(ss, [(-458, 406, -2600), (458, 406, -2600), (458, 430, -2900), (-458, 430, -2900)], None)
        q = [(460, 860, -2979), (460, 289, -2979), (460, 400, -2529), (460, 790, -2529)]
        d(s, q, (1, 0, 0), 1)
        d(GRIS_S, [(456, y, z) for _, y, z in q], (-1, 0, 0), 2)
    # alerón delantero
    for lado, sigue in zip((1, -1), delantero):
        if not sigue: continue
        g = lambda q: [(x * lado, y, z) for x, y, z in q]
        c(ala, g([(60, 40, 1110), (686, 40, 1110), (686, 46, 860), (100, 46, 860)]), None)
        c(s, g([(110, 60, 880), (686, 60, 880), (686, 130, 740), (120, 130, 740)]), None)
        c(s, g([(688, 200, 740), (688, 20, 740), (688, 20, 1110), (688, 70, 1110)]), None)
    if not ligero:                              # suspensión y retrovisores
        d(GRIS, [(120, 262, 330), (110, 250, 400), (690, 262, 540), (690, 262, 490)], None)
        d(GRIS, [(155, 150, 120), (150, 140, 200), (690, 170, 520), (690, 170, 460)], None)
        d(GRIS, [(120, 250, -2320), (118, 245, -2400), (562, 300, -2180), (562, 300, -2120)], None)
        d(p if jugador else s, [(225, 440, -560), (330, 450, -575), (330, 515, -575), (225, 505, -560)], None)
    # sombra (trama con huecos)
    if sombra_suelo:
        c(0x01, [(-600, 0, -2078), (0, 0, -2762), (600, 0, -2078), (0, 0, 1070)], (0, 1, 0), 2)
        c(0x01, [(-936, 0, -2395), (-936, 0, -2762), (936, 0, -2762), (936, 0, -2395)], (0, 1, 0), 2)
    # fondo: solo se ve al volcar
    c(CARBON, [(-225, 33, -420), (225, 33, -420), (48, 36, 1110), (-48, 36, 1110)], (0, -1, 0))
    if not ligero: c(CARBON, [(-560, 33, -2130), (560, 33, -2130), (660, 33, -900), (-660, 33, -900)], (0, -1, 0))
    return m


def lejano(s):
    m = Modelo(); c = m.cara; d = m.par; ss = sombra(s)
    c(s, [(-40, 96, 1110), (40, 96, 1110), (140, 420, -420), (-140, 420, -420)], (0, 1, .2))
    d(BLANCO, [(40, 96, 1110), (48, 36, 1110), (225, 33, -420), (140, 420, -420)], (1, .3, .1))
    c(NEGRO, [(-140, 420, -420), (140, 420, -420), (205, 420, -1006), (-205, 420, -1006)], (0, 1, 0))
    c(BLANCO_S, [(-60, 800, -1006), (60, 800, -1006), (215, 400, -1006), (-215, 400, -1006)], (0, 0, 1))
    d(s, [(0, 800, -1006), (215, 400, -1006), (150, 285, -2230), (0, 470, -2230)], (1, .6, 0))
    d(BLANCO, [(205, 400, -700), (660, 350, -900), (560, 290, -2130), (150, 285, -2230)], (0, 1, 0))
    d(s, [(660, 350, -900), (660, 33, -900), (560, 33, -2130), (560, 290, -2130)], (1, 0, 0))
    c(ss, [(-560, 290, -2130), (560, 290, -2130), (560, 33, -2130), (-560, 33, -2130)], (0, 0, -1))
    c(GRIS_S, [(-660, 350, -900), (660, 350, -900), (660, 33, -900), (-660, 33, -900)], (0, 0, 1))
    c(BLANCO, [(-458, 700, -2560), (458, 700, -2560), (458, 810, -2979), (-458, 810, -2979)], None)
    d(s, [(460, 860, -2979), (460, 289, -2979), (460, 400, -2529), (460, 790, -2529)], None)
    c(BLANCO, [(-686, 40, 1110), (686, 40, 1110), (686, 130, 740), (-686, 130, 740)], None)
    for x0, x1, z, r in ((636, 946, 515, 250), (560, 969, -2150, 283)):
        a, b = r * .8, r * .8
        d(0x16, [(x0, r + b, z + a), (x1, r + b, z + a), (x1, r + b, z - a), (x0, r + b, z - a)], (0, 1, 0))
        d(CARBON, [(x0, r + b, z - a), (x1, r + b, z - a), (x1, 0, z - a), (x0, 0, z - a)], (0, 0, -1))
        d(CARBON, [(x0, r + b, z + a), (x1, r + b, z + a), (x1, 0, z + a), (x0, 0, z + a)], (0, 0, 1))
        d(NEGRO, [(x1, r + b, z + a), (x1, r + b, z - a), (x1, 0, z - a), (x1, 0, z + a)], (1, 0, 0))
    return m


def rueda(m, x0, x1, r):
    """octógono de x0 (dentro) a x1 (fuera), con llanta"""
    k = r * 98 / 236; o = [(r, k), (k, r), (-k, r), (-r, k), (-r, -k), (-k, -r), (k, -r), (r, -k)]
    sg = 1 if x1 > 0 else -1
    for i in range(8):
        (y0, z0), (y1, z1) = o[i], o[(i + 1) % 8]
        m.cara(CARBON if i & 1 else 0x16, [(x0, y0, z0), (x1, y0, z0), (x1, y1, z1), (x0, y1, z1)], (0, y0 + y1, z0 + z1))
    for x, dx in ((x1, sg), (x0, -sg)):
        for q in ((0, 1, 2, 3), (7, 0, 3, 4), (4, 5, 6, 7)):
            m.cara(NEGRO, [(x,) + o[i] for i in q], (dx, 0, 0))
    j = .56; x = x1 + 3 * sg                    # llanta: hexágono en dos tonos (al girar se nota)
    m.cara(PLATA, [(x, o[0][0] * j, o[0][1] * j), (x, r * j * .1, r * j), (x, -r * j * .1, -r * j), (x, o[7][0] * j, o[7][1] * j)], (sg, 0, 0), 1)
    m.cara(GRIS, [(x, r * j * .1, r * j), (x, o[3][0] * j, o[3][1] * j), (x, o[4][0] * j, o[4][1] * j), (x, -r * j * .1, -r * j)], (sg, 0, 0), 1)


def cabina(alero=(1, 1)):
    m = Modelo(); c = m.cara; d = m.par
    # morro: rojo por arriba y blanco por los lados, como por fuera
    e = [(1000, 44, 112, 92, 80), (250, 92, 292, 196, 216), (-430, 150, 440, 310, 366)]
    for (z0, t0, y0, a0, b0), (z1, t1, y1, a1, b1) in zip(e, e[1:]):
        c(ROJO, [(-t0, y0, z0), (t0, y0, z0), (t1, y1, z1), (-t1, y1, z1)], (0, 1, .2))
        d(BLANCO if z0 == 250 else BLANCO_S, [(t0, y0, z0), (a0, b0, z0), (a1, b1, z1), (t1, y1, z1)], (1, .6, 0))
    d(BLANCO, [(190, 432, -430), (330, 392, -430), (540, 392, -600), (300, 412, -600)], (.4, 1, 0))
    d(GRANATE, [(180, 436, -430), (194, 430, -430), (306, 408, -600), (282, 418, -600)], None, 1)     # filo del hueco
    c(GRIS_S, [(-190, 432, -430), (190, 432, -430), (300, 412, -600), (-300, 412, -600)], (0, 1, 0), 2)
    c(NEGRO, [(-150, 440, -430), (150, 440, -430), (192, 432, -442), (-192, 432, -442)], None, 1)
    # suspensión: un brazo arriba y otro abajo
    for (x0, y0, z0), (x1, y1, z1), h in (((150, 310, 60), (765, 326, 70), 20), ((190, 200, 60), (765, 196, 70), 22)):
        d(CARBON, [(x0, y0 + h, z0), (x1, y1 + h, z1), (x1, y1, z1), (x0, y0, z0)], None)
    # alerón delantero
    for lado, sigue in zip((1, -1), alero):
        g = lambda q: [(x * lado, y, z) for x, y, z in q]
        x = 742 if sigue else 330
        c(BLANCO, g([(20, 62, 700), (x, 62, 700), (x if sigue else 250, 84, 430), (20, 84, 430)]), None)
        c(ROJO, g([(60, 92, 470), (x, 92, 470), (x if sigue else 210, 176, 400), (60, 176, 400)]), None)
        if sigue: c(ROJO, g([(748, 300, 390), (748, 40, 390), (748, 40, 760), (748, 130, 760)]), None, 1)
    return m


def volante():
    m = Modelo(); c = m.cara
    P = lambda r, g, z=0: (r * math.cos(math.radians(g)), r * math.sin(math.radians(g)), z)
    for g in range(0, 360, 30):                 # aro
        c(NEGRO, [P(88, g), P(88, g + 30), P(69, g + 30), P(69, g)], None, 2)
    c(CARBON, [(-69, 14, 1), (69, 14, 1), (69, -8, 1), (-69, -8, 1)], None, 2)
    c(CARBON, [(-14, -8, 1), (14, -8, 1), (14, -70, 1), (-14, -70, 1)], None, 2)
    c(ROJO, [(-20, 16, -4), (20, 16, -4), (24, -14, -4), (-24, -14, -4)], None, 2)

    def tubo(l, a, b, col, modo=0):
        """entre dos secciones (x, y, z del centro, media anchura, media altura): col, un color por cara desde arriba y hacia fuera"""
        S = []
        for x, y, z, w, h in (a, b):
            S.append([((x + w * math.sin(math.radians(q))) * l, y + h * math.cos(math.radians(q)), z) for q in range(-30, 330, 60)])
        for k in range(6):
            if col[k] is None: continue
            q = math.radians(60 * k); n = (math.sin(q) * l, math.cos(q), 0)
            c(col[k], [S[0][k], S[0][(k + 1) % 6], S[1][(k + 1) % 6], S[1][k]], None if modo == 9 else n, 0 if modo == 9 else modo)
    #            arriba  fuera-arriba fuera-abajo abajo dentro-abajo dentro-arriba
    GUANTE = (BLANCO, BLANCO_S, PLATA, None, GRANATE, ROJO)
    for l in (-1, 1):
        g = lambda col, p, modo=0: c(col, [(x * l, y, z) for x, y, z in p], None, modo)
        nud, dor, mun = (86, 26, 16, 19, 27), (98, 25, -10, 21, 31), (105, 17, -38, 15, 23)
        tubo(l, nud, dor, GUANTE); tubo(l, dor, mun, GUANTE)
        # dedos: rodean el aro por detrás; las líneas grises los separan
        g(BLANCO_S, [(84, 44, -2), (55, 40, 2), (53, 0, 2), (84, -2, -2)], 1)
        for y in (30, 20, 10): g(GRIS, [(82, y + 2, -4), (54, y + 1, 0), (54, y - 1, 0), (82, y - 1, -4)], 1)
        # pulgar, por encima del aro, en dos falanges, con su canto en sombra
        g(BLANCO, [(92, 50, -20), (72, 54, -14), (68, 40, -18), (88, 32, -26)], 1)
        g(BLANCO, [(72, 54, -14), (52, 48, -8), (50, 38, -12), (68, 40, -18)], 1)
        g(PLATA, [(88, 32, -26), (68, 40, -18), (50, 38, -12), (52, 33, -10)], 1)
        # puño y antebrazo
        p0, p1, cod = (105, 17, -36, 19, 27), (106, 14, -47, 20, 28), (123, -92, -335, 26, 40)
        tubo(l, p0, p1, (ROJO, ROJO, GRANATE, None, GRANATE, GRANATE), 1)
        tubo(l, p1, cod, (MANGA, MANGA, MANGA_S, None, MANGA_S, MANGA_S))
    return m


MANGA, MANGA_S = AZUL, 0x46


def sega():
    C = {0: 2, 1: 3, 2: 9, 3: 10, 4: 1, 5: 12, 6: 4, 7: 6, 8: 8, 15: 11}
    m = monoplaza(BLANCO, ROJO, AMARILLO, BLANCO, True)
    for r, x0, x1, y, z in ((250, 636, 946, 250, 515), (283, 560, 969, 283, -2150)):
        for l in (-1, 1):
            w = Modelo(); rueda(w, x0 * l, x1 * l, r)
            m.caras += [(c, f, [(a, b + y, d + z) for a, b, d in q]) for c, f, q in w.caras]
    m.caras = [(C[c >> 4] << 4 | C[c & 15], f, [tuple(int(round(v * ESCALA)) for v in p) for p in q]) for c, f, q in m.caras]
    return m


ESCALA = .72


def pista():
    m = Modelo()
    Z = [-480, -330, -150, 60, 320, 650, 1050, 1550, 2200, 3100, 4400, 6400, 9500, 15000]
    for i, (z0, z1) in enumerate(zip(Z, Z[1:])):
        c = lambda col, x0, x1, za=z0, zb=z1, modo=2: m.cara(col, [(x0, 0, za), (x1, 0, za), (x1, 0, zb), (x0, 0, zb)], (0, 1, 0), modo)
        c(0x44, -1050, 1050)
        for l in (-1, 1): c((0x99, 0xAA)[i & 1], *sorted((1050 * l, 1230 * l)))
        c(0x99, -30, 30, zb=z0 + (z1 - z0) * .5, modo=0)
    return m


def huella():
    """sombra de las letras de pie"""
    m = Modelo()
    for x in (-588, -196, 196, 588):
        m.cara(0x33, [(x - 190, 0, -90), (x + 190, 0, -90), (x + 300, 0, 420), (x - 80, 0, 420)], (0, 1, 0))
    return m


def modelos():
    M = {}
    M["cab"] = cabina(); M["cab_g"] = cabina((1, 0)); M["volante"] = volante()
    J = (BLANCO, ROJO, AMARILLO, BLANCO, True)
    for nom, kw in (("jug", {}), ("jug_g1", dict(delantero=(0, 1))), ("jug_g2", dict(delantero=(0, 1), trasero=False))):
        M[nom] = monoplaza(*J, **kw); M[nom + "_v"] = monoplaza(*J, sombra_suelo=False, **kw)
        for co, s, h in (("azu", AZUL, ROJO), ("roj", ROJO, AMARILLO)):         # 2 jugadores
            z = nom.replace("jug", co); A = (BLANCO, s, h, BLANCO, True)
            M[z] = monoplaza(*A, ligero=True, **kw); M[z + "_v"] = monoplaza(*A, sombra_suelo=False, ligero=True, **kw)
    M["riv0"] = monoplaza(AMARILLO, AZUL, BLANCO, BLANCO, False)
    M["riv1"] = monoplaza(AZUL, VERDE, AMARILLO, ROJO, False)
    M["riv2"] = monoplaza(VERDE, AMARILLO, BLANCO, AMARILLO, False)
    M["riv3"] = monoplaza(0x35, AMARILLO, AZUL, BLANCO, False)
    for nom, lados in (("del_i", (-1,)), ("del_d", (1,))):
        m = M[nom] = Modelo()
        for l in lados: rueda(m, 1 * l, 308 * l, 236)
    for nom, l in (("del_ci", -1), ("del_cd", 1)):         # vista de cabina: con el buje a la vista por dentro
        m = M[nom] = Modelo(); rueda(m, 1 * l, 308 * l, 236); x = -3 * l
        m.cara(GRIS, [(x, 95, 40), (x, 40, 95), (x, -40, 95), (x, -95, 40)], (-l, 0, 0), 1)
        m.cara(GRIS_S, [(x, 95, 40), (x, -95, 40), (x, -95, -40), (x, 95, -40)], (-l, 0, 0), 1)
        m.cara(GRIS, [(x, 95, -40), (x, -95, -40), (x, -40, -95), (x, 40, -95)], (-l, 0, 0), 1)
    m = M["del_riv"] = Modelo()
    for l in (-1, 1): rueda(m, 636 * l, 946 * l, 250)
    m = M["tras"] = Modelo()
    for l in (-1, 1): rueda(m, 560 * l, 969 * l, 283)
    M["lej_azu"] = lejano(AZUL); M["lej_roj"] = lejano(ROJO)
    M["sega"] = sega(); M["pista"] = pista(); M["huella"] = huella()
    return M


def main(sal):
    t = ["| Lo escribe coches.py (no tocar a mano): monoplazas detallados, en el formato de modelos del SVP.",
         '        .section .p1f7900,"ax"', "coches_ini:"]
    sitio = lambda n: 1 if n[:3] in ("azu", "roj") else 2 if n[:3] == "lej" else 0               # los de 2 jugadores, en otros huecos: ahí no caben
    for nom, m in sorted(modelos().items(), key=lambda x: sitio(x[0])):
        if nom == "azu": t += ['        .section .p1e0000,"ax"', "coches2_ini:"]
        if nom == "lej_azu": t += ['        .section .p1ff400,"ax"', "coches3_ini:"]
        t.append("coche_%s:" % nom)
        t.append("        .word   %d" % (len(m.caras) - 1))
        for col, fl, q in m.caras:
            t.append("        .word   0x%02X%02X, %s" % (col, fl, ", ".join("%d" % v for p in q for v in p)))
    with open(sal, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(t) + "\n")
    return {n: len(m.caras) for n, m in modelos().items()}


if __name__ == "__main__":
    print(main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "coches.s")))
