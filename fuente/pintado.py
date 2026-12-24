"""pintado.py ROM_ORIGINAL -> pintado.s : lo que pinta los poligonos en el SVP, con la misma imagen que el original
y un 40 % menos de instrucciones. Lo lanza construir.py; pintado.s no se toca a mano.

- Relleno (poli, seg, linea, fin): direcciones, mascaras y saltos salen de tablas en vez de calcularse en cada linea.
  aF0 y aF1 guardan la x MAS la direccion de su tabla (TX a la izquierda, TD a la derecha): prog[A] da el dato directo.
  Las lineas se cuentan una vez por tramo entre dos cambios de arista, no dos veces por linea.
  Cuatro copias: l trama, s liso, y m y t (las mismas) si el color lleva un 0, que hay que pintar de verdad: el modo
  0x4418 se salta los nibbles a 0. Las tramas transparentes a proposito (a[3] con el bit 0x400) van por la l.
- carga: si el poligono cabe entero en pantalla, las dos cadenas de aristas se leen del propio poligono (anillo de 8
  palabras) sin pasar por las listas de recorte. Si no cabe, sigue el original ($B7) y vuelve en `listas`.
- proyecta: los 4 vertices seguidos.
Para comprobar un cambio: medir/svp/compara.py (imagen al pixel y coste, sin emulador)."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ssp import Prog
TAB = 0x8140; PAD = 32; W0 = -(256 + 2 * PAD); NS = 64 + 8


def saltos(v):
    """por w = (xd|3) - xi: a donde va la linea"""
    return ["nada" if w < 0 else "estrecha" if w < 4 else "s%d" % (w >> 2) for w in range(W0, 257 + PAD)]


def tablas():
    t = Prog(TAB)
    for v in "lsmt":
        t.l("JT" + v)
        for x in saltos(v): t.d(v + x)
    t.l("TX")
    for x in range(-PAD, 256 + PAD): t.d(((x & 0xFFF8) << 2) + ((x & 7) >> 2))
    t.l("TI")
    for x in range(-PAD, 256 + PAD): t.d((0xFFFF, 0x0FFF, 0x00FF, 0x000F)[x & 3])
    while t.aqui() & 3: t.d(0xFFFF)
    t.l("TD")
    for x in range(-PAD, 256 + PAD): t.d((0xF000, 0xFF00, 0xFFF0, 0xFFFF)[x & 3])
    t.l("TE")                                   # como TD, pero la palabra entera va en el centro
    for x in range(-PAD, 256 + PAD): t.d((0xF000, 0xFF00, 0xFFF0, 0)[x & 3])
    t.l("TY")
    # seguida: el bufer B (0x3000) son 192 lineas mas; la mitad de abajo de 2 jugadores (0x1800), 96
    for y in range(0x4800 // 64 + 256): t.d((y >> 4) * 0x400 + (y & 15) * 2)
    return t


def codigo(org):
    p = Prog(org)
    for v in "lsmt":                            # l/m: trama (gira los dos colores en cada linea); s/t: liso; m/t: con color 0 dentro
        L = lambda x: p.l(v + x); O = lambda x: p.o(x.replace("@", v))
        L("poli")
        O("r2 = ##F3; r4 = ##26; A = aF6; shr; shr; shr; shr; shr; shr; A += aF2; A += #TY; aF3 = A; A &= -")                                  # primeras aristas, y cual de las dos cadenas va a la izquierda
        O("call izq; call der; A = aF0; A += #B1-B0; A -= aF1; braN @seg; braNZ @cambia")
        O("A = a89; A += ##01; A += bF3; A = prog[A]; aF7 = A; A = a88; A += ##01; A += bF3; Y = prog[A]; X = a[1]; r2 = ##F7; A = P; X = a[3]; Y = (r2); r2 = ##F3; A -= P; braN @seg")
        L("cambia"); O("X = r0; A = r1; r0 = A; r1 = X; A = aF0; A += #B1-B0; X = A; A = aF1; A -= #B1-B0; aF0 = A; A = X; aF1 = A")
        O("X = a[1]; A = a[3]; a[1] = A; a[3] = X; X = b[2]; A = b[3]; b[2] = A; b[3] = X; A = a88; X = A; A = a89; a88 = A; A = X; a89 = A; bra @seg")
        L("mas")                                # el lado que se ha agotado carga la arista siguiente
        O("A = a88; A &= -; callN izq; A = a89; A &= -; callN der")
        L("seg")                                # lineas hasta el proximo cambio de arista
        O("A = a88; A -= a89; braN @a; A = a89; bra @b")
        L("a"); O("A = a88")
        L("b")
        O("aF8 = A; A = a88; A -= aF8; A -= ##01; a88 = A; A = a89; A -= aF8; A -= ##01; a89 = A")
        O("A = aF3; A += aF8; A += ##01; aF8 = A; mld a[3] b[3]")
        L("linea")
        O("A = aF0; A = prog[A]; A += prog[(r2)++]; PMC = A; PMC = a[2]; PM4 = -")
        if v in "lm": O("PMC = a[0]; a[0] = PMC; - = AL")
        O("A = aF0; A += #TI0-B0; A = prog[A]; A &= a[0]; (r4) = A")
        O("A = aF1;" + (" A += ##01;" if v in "mt" else "") + " A |= ##03; A -= aF0; A += #JT@-W0-B1+B0; PC = prog[A]")
        L("fin")
        O("A = aF1;" + (" A += #TE0-B1;" if v in "mt" else "") + " A = prog[A]; A &= a[0]; PM4 = A")
        L("nada")
        O("AL = b[1]; A = aF1; mpya a[1] b[2]; aF1 = A; b[1] = AL")
        O("AL = b[0]; A = aF0; mpya a[3] b[3]; aF0 = A; b[0] = AL")
        O("A = aF3; cmp aF8; braN @linea; bra @mas")
        L("estrecha"); O("A = aF1;" + (" A += #TE0-B1;" if v in "mt" else "") + " A = prog[A]; A &= (r4); PM4 = A; bra @nada")
        if v in "mt":                           # el color 0 tapa: el centro va sin el modo que se salta los ceros
            L("s1"); O("PM4 = (r4); bra @fin")
            for n in range(2, NS + 1): L("s%d" % n); O("PM4 = (r4); - = PMC; PMC = #0x4018; PM4 = -; bra @f%d" % n)
            for n in range(NS, 1, -1): L("f%d" % n); O("PM4 = a[0]")
            O("- = PMC; PMC = a[2]; PM4 = -; bra @fin")
            continue
        for n in range(1, 9): L("s%d" % n); O("PM4 = (r4)" + "; PM4 = a[0]" * (n - 1) + "; bra @fin")
        for n in range(9, NS + 1): L("s%d" % n); O("PM4 = (r4); bra @f%d" % n)
        for n in range(NS, 8, -1): L("f%d" % n); O("PM4 = a[0]")
        O("PM4 = a[0]" + "; PM4 = a[0]" * 6 + "; bra @fin")
    for n, r, B, f, dx, c, k, u in (("izq", "r0", "B0", "aF0", "a[1]", "a88", "b[2]", "b[0]"), ("der", "r1", "B1", "aF1", "a[3]", "a89", "b[3]", "b[1]")):
        p.l(n)
        p.o("A = (R+%); X = A; A += #BB; F = A; Y = (R+%); A = (R+%); A -= X; D = A; A = (R-%); A -= Y; braZ N; braN acaba"
            .replace("R", r).replace("BB", B).replace("F =", f + " =").replace("D =", dx + " =").replace("N;", n + ";", 1))
        p.o("A -= ##01; %s = A; A += bF3; X = prog[A]; %s = X; %s = #0x8000; ret" % (c, k, u))
    p.l("acaba")
    p.o("- = STK; bra 0x02B8")
    # carga del poligono: vertices en a08 (hacia delante) y a90 (hacia atras), los dos en anillo de 8
    p.l("carga")
    p.o("r0 = ##07; (r0) = PM4")
    V = ((0x08, 0x90), (0x0A, 0x96), (0x0C, 0x94), (0x0E, 0x92))
    for i, (x, z) in enumerate(V):
        if i == 3: p.o("A = a07; A &= ##10; braZ cuatro; A = a0C; a0E = A; a92 = A; A = a0D; a0F = A; a93 = A; bra leido"); p.l("cuatro")
        p.o("A = PM4; A += #0x80; a%02X = A; a%02X = A; A = a79; A -= PM4; a%02X = A; a%02X = A" % (x, z, x + 1, z + 1))
    p.l("leido")
    p.o("A = a08; A |= a0A; A |= a0C; A |= a0E; A &= #0xFF00; braNZ lento")
    # el vertice mas alto (el primero si empatan) y la y mas baja
    def arbol(m, i):
        if i == 4: p.o("r0 = ##%02X; r1 = ##%02X; A = a%02X; bra alto" % (V[m][0], V[m][1], V[m][0] + 1)); return
        n = "h%X" % p.aqui()
        p.o("A = a%02X; cmp a%02X; braP %s" % (V[i][0] + 1, V[m][0] + 1, n)); arbol(i, i + 1); p.l(n); arbol(m, i + 1)
    arbol(0, 1)
    p.l("alto")
    p.o("aF2 = A; cmp a75; braN lento")
    p.o("A = a09; cmp a0B; braP g1; A = a0B"); p.l("g1")
    p.o("cmp a0D; braP g2; A = a0D"); p.l("g2")
    p.o("cmp a0F; braP g3; A = a0F"); p.l("g3")
    p.o("cmp a76; braP lento; cmp aF2; braZ nulo; A = ST; A &= aE8; A |= ##03; ST = A; bra color")
    p.l("nulo"); p.o("ret")
    p.l("lento"); p.o("bra 0x00B7")
    # viene del recorte original. Si un vertice pasa de +-16384, el recorte puede desbordar y dejar x fuera de las tablas: ese
    # poligono lo pinta la rutina original, que lo aguanta (sin esto, el SVP se cuelga)
    p.l("listas")
    for k in range(8, 16): p.o("A = a%02X; shl; A ^= a%02X; braN duda" % (k, k))
    p.o("bra buenas"); p.l("duda")
    for r, ini in (("r0", "90"), ("r1", "A0")):     # puntos de cada lista, hasta la y negativa: todos entre 0 y 255
        p.o("r = ##%s".replace("r ", r + " ") % ini); p.l("mira" + r)
        p.o("Y = (R++); A = (R++); A &= #0xFF00; braN bien_R; braNZ malo; A = Y; A &= #0xFF00; braZ mira_R; bra malo"
            .replace("bien_R", "bien" + r).replace("mira_R", "mira" + r).replace("R", r)); p.l("bien" + r)
    p.o("bra buenas"); p.l("malo"); p.o("- = PMC; PMC = #0x4418; bra 0x021D")
    p.l("buenas"); p.o("r0 = ##90; r1 = ##A0; A = a91; aF2 = A")
    p.l("color")
    p.o("a[2] = #0x4418; A = a07; A &= aC6; X = A; Y = #0x80; A = P; A &= #0xFF; A |= X; a[0] = A; A = a07; A &= ##20; braZ lisa")
    p.o("A = a07; A &= aC5; A = aEC; braZ mo; A = aED"); p.l("mo")
    p.o("aF7 = A; A = aF2; A &= ##01; braZ par; PMC = a[0]; a[0] = PMC; - = AL"); p.l("par")
    p.o("A = aF7; A &= #0x0400; braNZ lpoli; A = a[0]; A &= ##F0; braZ mpoli; A = a[0]; A &= ##0F; braZ mpoli; bra lpoli")
    p.l("lisa")
    p.o("A = a[0]; A &= ##F0; braZ tpoli; A = a[0]; A &= ##0F; braZ tpoli; bra spoli")
    return p


def proyecta(org, cara):
    """los 4 vertices de un poligono, seguidos (sustituye a 4 llamadas a $B8), y si mira a la camara"""
    p = Prog(org)
    p.l("proy"); p.o("r1 = ##EB; r2 = ##0F")
    for i in range(4):
        p.l("v%d" % i)
        p.o("A = (r1-%%); A -= b10; cmp b1D; braN c%d; X = A; Y = #0x400; A = P; A += bF3; X = prog[A]; Y = (r1-%%)" % i)
        p.o("A = P; shl; Y = A; shr; shr; A += Y; (r2-%); Y = (r1-%); A = P; shl; (r2-%) = A".replace("(r2-%);", "(r2-%) = A;"))
    p.l("v4")                                   # de lejos, muchos quedan con altura 0: no pintan nada, fuera antes de ordenarlos
    p.o("A &= ##00; A = a09; cmp a0B; braNZ alto4; cmp a0D; braNZ alto4; cmp a0F; braNZ alto4; ret"); p.l("alto4")
    p.o("A = aEC; A &= ##40; braZ 0x00FC")
    for w in cara: p.d(w, "la cuenta de $01A5")
    p.o("braN 0x00FC; ret")
    for i in range(4):                          # cerca de la camara
        p.l("c%d" % i)
        p.o("A += bF3; X = prog[A]; Y = (r1-%); A = P; shl; shl; shl; shl; Y = A; shl; shl; A += Y; (r2-%) = A; Y = (r1-%); A = P")
        p.o("shl; shl; shl; shl; shl; shl; (r2-%%) = A; bra v%d" % (i + 1))
    p.l("tri"); p.o("A &= ##00; A = a09; cmp a0B; braNZ alto3; cmp a0D; braNZ alto3; ret"); p.l("alto3")
    p.o("A = aEC; A &= ##40; braZ 0x0137; bra 0x0133")
    return p


def construye(rom):
    t = tablas(); p = codigo(t.aqui())
    e = dict(t.e); e.update(p.e)
    e.update(B0=e["TX"] + PAD, B1=e["TD"] + PAD, TI0=e["TI"] + PAD, TE0=e["TE"] + PAD, W0=W0)
    t.fin(e); p.fin(e)
    n = 2 * (0x19B7 + 0x1A5)
    v = proyecta(p.aqui(), [rom[n + 2 * i] << 8 | rom[n + 2 * i + 1] for i in range(15)]); v.fin()
    q = Prog(0x19B7 + 0xEA); q.o("bra %d" % v.e["proy"]); q.fin()
    g = [v, q]
    q = Prog(0x19B7 + 0x12F); q.o("bra %d" % v.e["tri"]); q.fin(); g.append(q)
    for a, d in ((0x97, "carga"), (0x21A, "listas")):
        q = Prog(0x1EB9 + a); q.o("bra %d" % e[d]); q.fin(); g.append(q)
    return [t, p] + g


def main():
    rom = open(sys.argv[1], "rb").read(0x20000)
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "pintado.s"), "w", encoding="utf-8", newline="\n") as f:
        f.write("| Generado por pintado.py: no tocar a mano\n" + "\n".join(q.texto() for q in construye(rom)))


if __name__ == "__main__":
    main()
