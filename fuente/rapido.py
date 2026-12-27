"""rapido.py ENTRADA.bin ROM_ORIGINAL SALIDA.bin: tercer paso, después de consola.py. Escribe también el .ips."""
import os
import struct
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from ssp import Prog

BLOQUE = 0x1EB9                      # ROM de donde sale la IRAM 0-3B1 al dibujar
TX = 0x9200; JT = 0x9300; NUEVO = 0x9500
FIN = 0x2B8


def lineas():
    p = Prog(0)
    p.l("trama"); p.o("PMC = a[0]; a[0] = PMC; - = AL")                     # la trama gira en cada línea
    p.l("lisa")
    p.o("A = aF0; A = prog[A]; A += aF3; PMC = A; PMC = #0x4418; PM4 = -")
    p.o("A = aF1; A += ##01; A |= ##03; A -= aF0; cmp ##04; braN corta")     # d = ((xd+1)|3) - xi
    p.o("A += #JTT; STK = prog[A]")
    p.o("A = aF0; A &= ##03; A += #IZQ; A = prog[A]; A &= a[0]; PM4 = A")
    p.o("- = PMC; PMC = a[2]; PM4 = -; ret")
    p.o("; ".join(["PM4 = a[0]"] * 63))
    p.l("centro")
    p.o("- = PMC; PMC = #0x4418; PM4 = -")
    p.o("A = aF1; A &= ##03; A += #DER; A = prog[A]; A &= a[0]; PM4 = A")
    p.l("bordes")
    p.o("AL = b[0]; A = aF0; mpya a[3] b[3]; aF0 = A; b[0] = AL; AL = b[1]; A = aF1; mpya a[1] b[2]; aF1 = A; b[1] = AL")
    p.o("A = aF3; A += (r2+%); aF3 = A")
    p.o("A = a88; A -= ##01; a88 = A; braN izq")
    p.l("sigue"); p.o("A = a89; A -= ##01; a89 = A; braN prevder")
    p.l("otra"); p.o("PC = (r5)")
    p.l("mascaras")                                                         # según d (0-3); desde la 3, según xi&3
    for w in (0x000F, 0x00FF, 0x0FFF, 0xFFFF, 0x0FFF, 0x00FF, 0x000F): p.d(w)
    p.l("DER")                                                              # según xd&3: entera, 0 (ya va en el centro)
    for w in (0xF000, 0xFF00, 0xFFF0, 0x0000): p.d(w)
    p.l("repaso"); p.o("r0 = ##90; call mira; r0 = ##A0; call mira; bra recortado")
    p.l("prevder"); p.o("A &= ##00; bra der")
    assert p.aqui() <= 0x97, hex(p.aqui())
    return p


def aristas():
    p = Prog(0x292)
    p.l("empieza"); p.o("A = aF2; A += ##01; A &= ##0F; A += ##B0; r2 = A; A &= ##00; a89 = A")
    p.l("izq")
    p.o("A &= ##00; A = (r0+%); X = A; A += #TX; aF0 = A; Y = (r0+%); A = (r0+%); A -= X; a[1] = A; A = (r0-%); A -= Y; braZ izq; braN acaba")
    p.o("A -= ##01; a88 = A; A += bF3; X = prog[A]; b[2] = X; b[0] = #0x8000; mld a[1] b[2]; bra sigue")
    p.l("mal"); p.o("- = STK"); p.l("acaba"); p.o("bra %d" % FIN); p.l("bien"); p.o("ret")
    assert p.aqui() <= FIN, hex(p.aqui())
    while p.aqui() < FIN: p.o("nop")
    p.o("A = ST; A &= aE8; ST = A; ret")
    p.l("corta")                                                            # las dos puntas en la misma palabra, o nada
    p.o("A &= -; braN bordes; A += #mascaras; A = prog[A]; A &= a[0]; aF8 = A")
    p.o("A = aF1; A &= ##03; A += #DER; A = prog[A]; A &= aF8; PM4 = A; bra bordes")
    p.l("orienta")                                                          # los dos lados salen del vertice mas alto (lo normal)
    p.o("A = aA1; cmp aA3; braZ planos; cmp aA7; braZ planos")
    p.o("A = aA3; A -= aA1; A += bF3; Y = prog[A]; b[1] = Y; A = aA2; A -= aA0; b[0] = A; A = aA7; bra orienta2")
    assert p.aqui() <= 0x2DF, hex(p.aqui())
    return p


def casillas():
    """037C: el recorrido va a la zona libre; aquí queda lo de cada casilla con polígonos"""
    p = Prog(0x37C); p.o("bra recorre")
    p.l("llena")
    p.o("aFC = A; A = PMC; - = PMC; A += aFD; PMC = A; PMC = #0x0818; PM0 = -; PM0 = #0x0000; - = PMC; PMC = #0x0818; - = PM1")
    p.l("uno"); p.o("A = PM1; PMC = A; - = PMC; - = PM4; call poligono; A = aFC; A -= ##01; aFC = A; braP uno; ret")
    p.l("cola"); p.o("A = aFA; A -= ##04; aFA = A; braP recorre")   # y sigue en 39E
    while p.aqui() < 0x39E: p.o("nop")
    assert p.aqui() <= 0x39E, hex(p.aqui())
    return p


def libre():
    p = Prog(0x3B2)
    p.l("recorre")
    for i in range(4): p.o("A = PM0; A -= ##01; callP llena")
    p.o("bra cola")
    p.l("mira")
    p.o("X = (r0++); A = (r0++); A &= -; braN bien; A &= #0xFF00; braNZ mal; A = X; A &= #0xFF00; braZ mira; bra mal")
    return p


def poligono():
    p = Prog(0x97)
    p.l("recorta"); p.o("call lee; cmp a75; braP dentro")
    p.l("sube"); p.o("call avanza; cmp a75; braN sube; A = a75; call corta_y; - = (r0-%); - = (r0-%)")
    p.l("dentro"); p.o("(r2++) = X; (r2++) = Y; A = Y; cmp a06; braZ remata")
    p.o("call avanza; cmp b[1]; braN remata; cmp a76; braN dentro")
    p.o("A = a76; call corta_y; (r2++) = X; (r2++) = Y; bra remata")
    p.l("avanza"); p.o("b[0] = X; b[1] = Y"); p.l("lee"); p.o("X = (r0++); Y = (r0++); A = Y; ret")
    p.l("corta_y"); p.o("a[3] = A; b[2] = X; b[3] = Y; call 0x02DF; Y = a[3]; ret")
    p.l("poligono"); p.o("A = PM4; a07 = A; r0 = ##90; r1 = ##98; A = ST; A |= ##04; ST = A")
    v = "A = PM4; A += ##80; (r0++) = A; (r1++) = A; A = a79; A -= PM4; (r0++) = A; (r1++) = A"
    p.o("; ".join([v] * 3)); p.o("A = a07; A &= ##10; braNZ tri"); p.o(v)
    p.l("medidas")
    p.o("A = a91; cmp a93; braP m1; A = a93"); p.l("m1"); p.o("cmp a95; braP m2; A = a95"); p.l("m2"); p.o("cmp a97; braP m3; A = a97")
    p.l("m3"); p.o("a06 = A")                                               # Y maxima; ahora la minima, y r0 en su vertice (el primero si empatan)
    p.o("r0 = ##97; A = a97; cmp a95; braN n1; r0 = ##95; A = a95"); p.l("n1"); p.o("cmp a93; braN n2; r0 = ##93; A = a93")
    p.l("n2"); p.o("cmp a91; braN n3; r0 = ##91; A = a91"); p.l("n3"); p.o("aF2 = A; cmp a06; braZ %d; r1 = ##A0" % FIN)
    p.o("; ".join(["Y = (r0-%); X = (r0-%); (r1++) = X; (r1++) = Y"] * 4)); p.o("(r1++) = -; (r1++) = -; - = (r0-%); r1 = ##A0")
    p.o("A = aF2; cmp a75; braN lento; A = a06; cmp a76; braP lento")
    p.o("A = a90; A |= a92; A |= a94; A |= a96; A &= #0xFF00; braZ orienta")
    p.l("lento")
    p.o("A = a06; cmp a75; braN %d; A = aF2; cmp a76; braP %d; r1 = ##08" % (FIN, FIN))
    p.l("cp"); p.o("X = (r0+%); (r1++) = X; A = r1; cmp ##12; braN cp")
    p.o("call %d; A = a06; b06 = A; A = bF3; a06 = A; r0 = ##08; r2 = ##90; call recorta" % FIN)
    p.o("A = b06; a06 = A; r0 = ##A0; r2 = ##A0; call recorta; A = a90; b06 = A")   # y sigue en 015C
    print("poligono hasta %X" % p.aqui())
    assert p.aqui() <= 0x15C, hex(p.aqui())
    while p.aqui() < 0x15C: p.o("nop")
    return p


def lados():
    """021A-0255: cual de las dos listas es la izquierda"""
    p = Prog(0x21A)
    p.o("bra repaso; nop")
    p.l("tri"); p.o("A = a94; a96 = A; a9E = A; A = a95; a97 = A; a9F = A; bra medidas")
    p.l("planos")                                                           # arriba plano: hay que buscar el primer lado que baja
    p.o("X = (r1+%); Y = (r1+%); A = (r1+%); A -= X; b[0] = A; A = (r1-%); A -= Y; braZ planos; b[1] = A; - = (r1-%); - = (r1-%)")
    p.l("pl2"); p.o("X = (r0+%); Y = (r0+%); A = (r0+%); A -= X; X = A; A = (r0-%); A -= Y; braZ pl2; a[1] = A; - = (r0-%); - = (r0-%)")
    p.o("A = (r0); cmp (r1); braN bueno; braNZ cambia; A = b[1]; A += bF3; Y = prog[A]; b[1] = Y; A = a[1]; A += bF3; Y = prog[A]")
    p.l("pendiente"); p.o("A = P; X = b[0]; Y = b[1]; A -= P; braN bueno")
    p.l("cambia"); p.o("X = r0; A = r1; r0 = A; r1 = X")
    p.l("bueno"); p.o("r5 = ##04; A = aF2")
    print("lados hasta %X" % p.aqui())
    assert p.aqui() == 0x256, hex(p.aqui())
    return p


GEO = 0x19B5; NGEO = 0xA000           # el programa de la geometria (dos palabras de cabecera, 3C5 de codigo) y su copia retocada
ATRAS = 0x7C20
FRIO = 0x7BB0


def geometria(b, W, pon):
    assert W(GEO + 1) == 0x3C5
    g = [W(GEO + 2 + i) for i in range(0x3C6)] + [0] * 0x39
    h = Prog(0x1F0)
    v = "A = a%s; abs; cmp b12; braP dudoso; A = a%s; cmp b11; braP dudoso; cmp aF4; braN dudoso"
    h.l("rapida"); h.o("A &= ##00"); h.o("; ".join(v % z for z in (("E9", "EB"), ("E6", "E8"), ("E3", "E5"), ("E0", "E2")))); h.o("bra 0x00EA")
    h.l("dudoso"); h.o("call 0x01C5; A = aEF; A &= -; braZ 0x01EB; bra 0x01EF"); x4 = h.aqui() - 1       # x4, x3: `elige` pone ahi salva4 y salva3
    for n, sale, lejos in (("cas4", 0x105, 0x9E04), ("cas3", 0x140, 0x9E14)):
        h.l(n); h.o("cmp #0x1800; braP %d; A &= b16; shl; shl; A += b14; bra %d" % (lejos, sale))
    h.l("media"); h.o("A = aE2; A += aE5; A += aE8; A += aEB; shr; A &= #0x7FFF; shr; ret")
    assert h.aqui() <= 0x253, hex(h.aqui())
    z = Prog(0x3C6)
    for n, k, va in (("salva4", 3, 0xEA), ("salva3", 2, 0x127)): z.l(n); z.o("r5 = ##%02X; call salva; A = aEF; A &= -; braZ %d; ret" % (k, va))
    z.l("salva"); z.o("A = aEE; A &= -; braNZ 0x01EF; r0 = ##E0")
    z.l("punta"); z.o("A = (r0++); abs; X = A; - = (r0++); A = (r0++); Y = A; cmp b11; braP 0x01EF; A = X; cmp b12; braN vale; cmp #0x4000; braP 0x01EF")
    z.o("shr; shr; shr; shr; cmp Y; braP 0x01EF"); z.l("vale"); z.o("A = r5; A -= ##01; r5 = A; braP punta; A &= ##00; aEF = A; ret")
    assert z.aqui() <= 0x400, hex(z.aqui())
    m = Prog(0x48); m.o("call rapida; A = aED; A -= ##01; aED = A; braP 0x0032; ret")
    n = Prog(0x54); n.o("call 0x01C2; call tras3; bra 0x004A"); n.l("tras3"); n.o("A = aEF; A &= -; braZ 0x02D6; bra 0x01EF"); x3 = n.aqui() - 1
    assert m.aqui() == 0x50 and n.aqui() == 0x60 and g[0x70:0x72] == [0x4C00, 0x4E]
    s = [Prog(0x70), Prog(0x101), Prog(0x13C), Prog(0x189)]
    for q, d in zip(s, ("0x004A", "cas4", "cas3", "media")): assert g[q.org] == 0x4C00; q.o("bra " + d)
    t = Prog(ATRAS); t.l("atras4"); t.o("STK = #0x00FE; call 0x0160; bra atras"); t.l("atras3"); t.o("STK = #0x0139; call 0x0190")
    t.l("atras"); t.o("X = A; A = aEC; A &= ##08; braZ nada; A = X; A += b11; shr; ret"); t.l("nada"); t.o("- = STK; ret")
    assert g[0xFA:0xFC] == [0x4C70, 0x126] and g[0x135:0x137] == [0x4C70, 0x15F], [hex(x) for x in g[0xFA:0xFC] + g[0x135:0x137]]
    e = {}
    for q in (h, z, m, n, t): e.update(q.e)
    assert all(W(ATRAS + i) == 0xFFFF for i in range(len(t.w))); pon(ATRAS, t.fin(e)); g[0xFB] = e["atras4"]; g[0x136] = e["atras3"]
    pon(FRIO, g[0x1F0:0x253])
    T = 0x181F                                                              # sus entradas en la tabla de casos
    assert [W(T + i) for i in range(6)] == [0xEA, 0x1F0, 0x20D, 0x22A, 0x236, 0x1EF]
    for i in range(1, 5): pon(T + i, [W(T + i) - 0x1F0 + FRIO])
    for q in [h, z, m, n] + s:
        for i, w in enumerate(q.fin(e)): g[q.org + i] = w
    print("geometria: hueco hasta %X, final %X" % (h.aqui(), z.aqui()))
    pon(NGEO, [W(GEO), z.aqui() - 1] + g[:z.aqui()])
    c = [i for i in range(0x400, 0x4000) if W(i) == GEO and W(i - 1) == 0x0D03]; assert len(c) == 13
    for i in c: pon(i, [NGEO])
    # $1DBE: elige la transformacion (0074, la pista; 0096, el resto)
    q = Prog(0x7A00); d = "PMC = #0x%04X; PMC = #0x081C; PM4 = -; "
    q.o("PMC = #0x803D; PMC = #0x101C; PM4 = -; PM4 = A; PM4 = A; PM4 = A; PMC = #0x8047; PMC = #0x101C; PM4 = -; PM4 = A; cmp ##74; braZ pista")
    q.o(d % (0x8000 + x4) + "PM4 = #0x01EF; " + d % (0x8000 + x3) + "PM4 = #0x01EF; " + d % 0x8038 + "PM4 = #0; PM4 = #0; PM4 = #0; ret")        # las tres: $1DCD deja ahi un salto en 2 jugadores y en los menus
    q.l("pista"); q.o(d % (0x8000 + x4) + "PM4 = #salva4; " + d % (0x8000 + x3) + "PM4 = #salva3; " + d % 0x8038 + "A = b11; A &= #0x0040; A = #0x0074; braZ deuna")
    q.o("PM4 = #0; PM4 = #0; PM4 = #0; ret"); q.l("deuna"); q.o("PM4 = #0x4800; PM4 = #repon; PM4 = #0; ret")
    q.l("repon"); q.o("A = aEC; A &= #0xFFF7; aEC = A"); q.o("ret")
    assert q.aqui() <= 0x7B80, hex(q.aqui()); pon(q.org, q.fin(e))


def caras(b, o):
    vistos = set(); n = 0
    for tabla, k in ((0x138000, 128), (0x14C000, 128), (0x164000, 166)):
        for t in range(k):
            p = int.from_bytes(o[tabla + 4 * t:tabla + 4 * t + 4], "big")
            if p in vistos: continue
            vistos.add(p); c = int.from_bytes(o[p:p + 2], "big") + 1; p += 2
            for _ in range(c):
                m = b[p + 1]
                if m & 0x40: b[p + 1] = m ^ 8; n += not m & 8
                p += 2 + 6 * (3 if m & 16 else 4)
    print("caras dobles en los datos:", n)


def main():
    if len(sys.argv) != 4: sys.exit(__doc__)
    b = bytearray(open(sys.argv[1], "rb").read()); o = open(sys.argv[2], "rb").read()
    W = lambda a: b[2 * a] << 8 | b[2 * a + 1]

    def pon(a, ws):
        for i, w in enumerate(ws): b[2 * (a + i):2 * (a + i) + 2] = (w & 0xFFFF).to_bytes(2, "big")
    l = lineas(); a = aristas(); c = casillas(); z = libre()
    # la arista derecha no cabe tras la izquierda: va en la zona libre
    d = Prog(z.aqui())
    d.l("der")
    d.o("A = (r1+%); X = A; A += #TX; aF1 = A; Y = (r1+%); A = (r1+%); A -= X; a[3] = A; A = (r1-%); A -= Y; braZ der; braN acaba")
    d.o("A -= ##01; a89 = A; A += bF3; X = prog[A]; b[3] = X; b[1] = #0x8000; mld a[1] b[2]; PC = (r5)")
    d.l("orienta2"); d.o("A -= aA1; A += bF3; Y = prog[A]; A = aA6; A -= aA0; X = A; bra pendiente")
    d.l("recortado"); d.o("A = ST; A |= ##04; ST = A; A = a91; aF2 = A; r0 = ##90; r1 = ##A0; bra planos")
    d.l("remata"); d.o("(r2++) = -; (r2++) = -; ret")
    g = poligono(); s = lados()
    e = {"TX": TX, "JTT": JT}
    for p in (l, a, c, z, d, g, s): e.update(p.e)
    e["IZQ"] = e["mascaras"] + 3
    print("IRAM: lineas %X, aristas %X, casillas %X, libre %X + der %X" % (l.aqui(), a.aqui(), c.aqui(), z.aqui(), d.aqui()))
    assert d.aqui() <= 0x400, "no cabe: sobran %d" % (d.aqui() - 0x400)
    for p in (l, a, g, s): pon(BLOQUE + p.org, p.fin(e))
    cw = c.fin(e); pon(BLOQUE + 0x37E, cw[2:])
    # retoques en la preparación
    for x, t in ((0x26E, "a[2] = A"), (0x27F, "(r5) = #trama; bra empieza"), (0x283, "a[2] = #0x4018"), (0x28E, "(r5) = #lisa; bra empieza")):
        q = Prog(x); q.o(t); pon(BLOQUE + x, q.fin(e))
    geometria(b, W, pon); caras(b, o)
    q = Prog(0x3A6); assert W(BLOQUE + 0x3A7) == 0x97; q.o("call poligono"); pon(BLOQUE + q.org, q.fin(e))
    # tablas
    pon(TX, [((x & 0xF8) << 2) + ((x & 7) >> 2) for x in range(256)])
    pon(JT, [e["centro"] - max((x >> 2) - 1, 0) for x in range(264)])
    n = d.aqui()
    pon(NUEVO, [W(BLOQUE - 2), W(BLOQUE - 1) - 0x3B2 + n] + [W(BLOQUE + i) if i < 0x3B2 else x for i, x in enumerate([0] * 0x3B2 + z.fin(e) + d.fin(e))])
    v = [i for i in range(0x400, 0x4000) if W(i) == BLOQUE - 2]
    for i in v: pon(i, [NUEVO])
    print("cargas cambiadas:", [hex(i) for i in v])
    assert [W(0x7E00 + i) for i in (4, 5, 6, 7, 8)] == [0x00CB, 0x08C0, 0x0038, 0x08C0, 0x3801] or W(0x7E06) == 0x0038, "el gancho de 37C ha cambiado"
    pon(0x7E06, [cw[0]]); pon(0x7E08, [cw[1]])
    k = sum(b[i] << 8 | b[i + 1] for i in range(512, len(b), 2)) & 0xFFFF; b[0x18E:0x190] = k.to_bytes(2, "big")
    open(sys.argv[3], "wb").write(b)
    ips, i = bytearray(b"PATCH"), 0
    while i < len(b):
        if b[i] == o[i]: i += 1; continue
        j = i
        while j < len(b) and j - i < 0xFFFF and (b[j] != o[j] or (j + 1 < len(b) and b[j + 1] != o[j + 1])): j += 1
        if i == 0x454F46: i -= 1
        ips += struct.pack(">I", i)[1:] + struct.pack(">H", j - i) + b[i:j]; i = j
    open(os.path.splitext(sys.argv[3])[0] + ".ips", "wb").write(ips + b"EOF")
    print("parche:", len(ips) + 3, "bytes")


if __name__ == "__main__":
    main()
