"""rapido.py ENTRADA.bin ROM_ORIGINAL SALIDA.bin: tercer paso (después de consola.py), la versión optimizada. Escribe también el .ips.

El límite de los 20 fps es el SVP: con un 25 % más de velocidad de chip la carrera va clavada. Aquí se reescribe lo que más gasta del
bloque de dibujo de SEGA (ROM $1EB9 -> IRAM 0), con la misma imagen y sin salir de la IRAM:
- Bucle de líneas (0000-0096 y 0292-02DE): de ~80 a ~50 instrucciones por línea. Solo dos lecturas de la ROM por línea: la columna (TX) y a
  dónde entrar en el relleno (JT). El resto de máscaras, en la propia IRAM. r2 recorre en anillo de 16 los saltos de fila ($B0).
- Polígonos con los cuatro vértices en 0-255: no hace falta repasar sus listas para el recorte (`cabe`).
- Los demás se comprueban antes de pintar (`mira`): si el recorte ha desbordado y deja un punto fuera de 0-255, no se pinta.
- Recorrido de las casillas de profundidad: ~4 instrucciones por casilla vacía en vez de 7.
El bloque completo (con $3B2-$3FF, que SEGA no usa al dibujar) se carga desde NUEVO."""
import os
import struct
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from ssp import Prog

BLOQUE = 0x1EB9                      # ROM de donde sale la IRAM 0-3B1 al dibujar
TX = 0x9200; JT = 0x9300; NUEVO = 0x9500             # tablas, donde iba el pintado de la v0.9 (aquí no se usa)
FIN = 0x2B8                          # restaura ST y vuelve: ahí salta también el código de SEGA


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
    p.l("repaso"); p.o("r0 = ##90; call mira; r0 = ##A0; call mira; bra 0x021C")
    p.l("prevder"); p.o("A &= ##00; bra der")
    assert p.aqui() <= 0x97, hex(p.aqui())
    return p


def aristas():
    """0292-02DE. El trozo de $2B8 es de SEGA y no se mueve"""
    p = Prog(0x292)
    p.l("empieza"); p.o("A = aF2; A += ##01; A &= ##0F; A += ##B0; r2 = A")
    p.l("izq")                                                              # (A entera a 0: el «es cero» del SVP mira los 32 bits)
    p.o("A &= ##00; A = (r0++); X = A; A += #TX; aF0 = A; Y = (r0++); A = (r0++); A -= X; a[1] = A; A = (r0-%); A -= Y; braZ izq; braN acaba")
    p.o("A -= ##01; a88 = A; A += bF3; X = prog[A]; b[2] = X; b[0] = #0x8000; mld a[1] b[2]; bra sigue")
    p.l("mal"); p.o("- = STK"); p.l("acaba"); p.o("bra %d" % FIN); p.l("bien"); p.o("ret")
    assert p.aqui() <= FIN, hex(p.aqui())
    while p.aqui() < FIN: p.o("nop")
    p.o("A = ST; A &= aE8; ST = A; ret")
    p.l("corta")                                                            # las dos puntas en la misma palabra, o nada
    p.o("A &= -; braN bordes; A += #mascaras; A = prog[A]; A &= a[0]; aF8 = A")
    p.o("A = aF1; A &= ##03; A += #DER; A = prog[A]; A &= aF8; PM4 = A; bra bordes")
    p.l("cabe")
    p.o("A = a08; A |= a0A; A |= a0C; A |= a0E; A |= a09; A |= a0B; A |= a0D; A |= a0F; A &= #0xFF00; braZ 0x021C; A = a90; b06 = A; bra 0x015C")
    assert p.aqui() <= 0x2DF, hex(p.aqui())
    return p


def casillas():
    """037C: el recorrido va a la zona libre; aquí queda lo de cada casilla con polígonos"""
    p = Prog(0x37C); p.o("bra recorre")
    p.l("llena")
    p.o("aFC = A; A = PMC; - = PMC; A += aFD; PMC = A; PMC = #0x0818; PM0 = -; PM0 = #0x0000; - = PMC; PMC = #0x0818; - = PM1")
    p.l("uno"); p.o("A = PM1; PMC = A; - = PMC; - = PM4; call 0x0097; A = aFC; A -= ##01; aFC = A; braP uno; ret")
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
    d.o("A = (r1++); X = A; A += #TX; aF1 = A; Y = (r1++); A = (r1++); A -= X; a[3] = A; A = (r1-%); A -= Y; braZ der; braN acaba")
    d.o("A -= ##01; a89 = A; A += bF3; X = prog[A]; b[3] = X; b[1] = #0x8000; mld a[1] b[2]; PC = (r5)")
    e = {"TX": TX, "JTT": JT}
    for p in (l, a, c, z, d): e.update(p.e)
    e["IZQ"] = e["mascaras"] + 3
    print("IRAM: lineas %X, aristas %X, casillas %X, libre %X + der %X" % (l.aqui(), a.aqui(), c.aqui(), z.aqui(), d.aqui()))
    assert d.aqui() <= 0x400, "no cabe: sobran %d" % (d.aqui() - 0x400)
    for p in (l, a): pon(BLOQUE + p.org, p.fin(e))
    # 37C: la ROM trae el salto al gancho; sus dos palabras de verdad las escribe el gancho
    cw = c.fin(e); pon(BLOQUE + 0x37E, cw[2:])
    # retoques en la preparación
    q = Prog(0x15A); q.o("bra cabe"); pon(BLOQUE + q.org, q.fin(e))
    q = Prog(0x21A); q.o("bra repaso; r5 = ##04; A = ST; A |= ##04; ST = A"); pon(BLOQUE + q.org, q.fin(e))
    for x, t in ((0x26E, "a[2] = A"), (0x27F, "(r5) = #trama; bra empieza"), (0x283, "a[2] = #0x4018"), (0x28E, "(r5) = #lisa; bra empieza")):
        q = Prog(x); q.o(t); pon(BLOQUE + x, q.fin(e))
    # tablas
    pon(TX, [((x & 0xF8) << 2) + ((x & 7) >> 2) for x in range(256)])
    pon(JT, [e["centro"] - max((x >> 2) - 1, 0) for x in range(264)])
    # la copia de SEGA carga $3B2 palabras y pinta el suelo antes de recorrer las casillas: el bloque entero, con la zona libre, a otro sitio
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
