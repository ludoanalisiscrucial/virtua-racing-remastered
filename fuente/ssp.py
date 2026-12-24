"""ssp.py: ensamblador minimo del SSP1601 con notacion legible (la de des.py). Prog(org): p.o('A = aF0'), p.l('etiqueta')."""
import re
R = {n: i for i, n in enumerate("- X Y A ST STK PC P PM0 PM1 PM2 XST PM4 e13 PMC AL".split())}
M = {"": 0, "++": 1, "-%": 2, "+%": 3}


def rr(t):
    m = re.fullmatch(r"([ab])\[([0-3])\]", t)
    if m: return (0x100 if m[1] == "b" else 0) | int(m[2]) << 2 | 3
    m = re.fullmatch(r"\(r([0-7])(\+\+|-%|\+%)?\)", t)
    if m and int(m[1]) & 3 != 3: n = int(m[1]); return (n >> 2) << 8 | M[m[2] or ""] << 2 | (n & 3)


def dr(t):
    m = re.fullmatch(r"([ab])([0-9A-F]{2})", t)
    if m: return (0x100 if m[1] == "b" else 0) | int(m[2], 16)


class Prog:
    def __init__(s, org): s.org = org; s.w = []; s.e = {}; s.f = []; s.c = {}
    def aqui(s): return s.org + len(s.w)
    def l(s, n): assert n not in s.e, n; s.e[n] = s.aqui()
    def d(s, v, c=""):
        s.c.setdefault(len(s.w), c)
        if isinstance(v, int): s.w.append(v & 0xFFFF)
        else: s.imm(v)
    def imm(s, t): s.w.append(0); s.f.append((len(s.w) - 1, t))
    def o(s, txt):
        for t in txt.split(";"):
            if t.strip(): s.uno(t.strip())

    def uno(s, t):
        s.c[len(s.w)] = t; W = s.w.append; Q = {"": 0, "Z": 0x150, "NZ": 0x50, "N": 0x170, "P": 0x70}
        if t == "nop": return W(0)
        if t == "ret": return W(0x65)
        m = re.fullmatch(r"(bra|call)(NZ|Z|N|P|) (\S+)", t)
        if m: W((0x4C00 if m[1] == "bra" else 0x4800) | Q[m[2]]); return s.imm(m[3])
        if t in ("shr", "shl", "neg", "abs"): return W(0x9000 | {"shr": 2, "shl": 3, "neg": 6, "abs": 7}[t])
        m = re.fullmatch(r"(mld|mpya) (\S+) (\S+)", t)
        if m:
            i, j = rr(m[2]), rr(m[3]); assert not i & 0x100 and j & 0x100
            return W((0xB700 if m[1] == "mld" else 0x9700) | (j & 12) << 4 | (j & 3) << 4 | (i & 15))
        m = re.fullmatch(r"A (\+=|-=|&=|\|=|\^=) (\S+)|cmp (\S+)", t)
        if m:
            o = {"+=": 4, "-=": 1, "&=": 5, "|=": 6, "^=": 7, None: 3}[m[1]] << 13; q = m[2] or m[3]
            if q in R: return W(o | R[q])
            if rr(q) is not None: return W(o | 0x200 | rr(q))
            if dr(q) is not None: return W(o | 0x600 | dr(q))
            m2 = re.fullmatch(r"prog\[(.+)\+\+\]", q)
            if m2: return W(o | 0xA00 | rr(m2[1]))
            if re.fullmatch(r"##[0-9A-F]{2}", q): return W(o | 0x1800 | int(q[2:], 16))
            assert q[0] == "#", t
            W(o | 0x800); return s.imm(q[1:])
        a, b = (x.strip() for x in t.split("=", 1))
        if a in R:
            if b in R: return W(R[a] << 4 | R[b])
            if b == "prog[A]": return W(0x4A00 | R[a] << 4)
            m = re.fullmatch(r"prog\[(.+)\+\+\]", b)
            if m: return W(0xA00 | R[a] << 4 | rr(m[1]))
            if rr(b) is not None: return W(0x200 | R[a] << 4 | rr(b))
            if dr(b) is not None: assert a == "A", t; return W(0x600 | dr(b))
            if re.fullmatch(r"r[0-7]", b): n = int(b[1]); return W(0x1200 | (n >> 2) << 8 | R[a] << 4 | (n & 3))
            assert b[0] == "#", t
            W(0x800 | R[a] << 4); return s.imm(b[1:])
        if re.fullmatch(r"r[0-7]", a):
            n = int(a[1])
            if b[:2] == "##": return W(0x1800 | n << 8 | int(b[2:], 16))
            return W(0x1400 | (n >> 2) << 8 | R[b] << 4 | (n & 3))
        if dr(a) is not None: assert b == "A", t; return W(0xE00 | dr(a))
        x = rr(a); assert x is not None, t
        if b in R: return W(0x400 | R[b] << 4 | x)
        assert b[0] == "#", t
        W(0xC00 | x); s.imm(b[1:])

    def fin(s, ext={}):
        e = dict(ext); e.update(s.e)
        for i, t in s.f:
            s.w[i] = eval(re.sub(r"\b\w+\b", lambda m: m[0] if m[0][0].isdigit() else str(e[m[0]]), t)) & 0xFFFF
        return s.w

    def texto(s):
        o = ["        .section .p%06x,\"ax\"          | $%04X" % (s.org * 2, s.org)]; inv = {}
        for k, v in s.e.items(): inv.setdefault(v - s.org, []).append(k)
        ks = sorted(s.c)
        for a, b in zip(ks, ks[1:] + [len(s.w)]):
            for n in inv.get(a, []): o.append("| " + n + ":")
            o.append(("        .word   " + ", ".join("0x%04X" % x for x in s.w[a:b])).ljust(32) + "| " + s.c[a])
        return "\n".join(o) + "\n"
