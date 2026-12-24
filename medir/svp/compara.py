"""compara.py ROMA ROMB : coste y pixeles distintos entre las dos con todos los volcados (vol/b, m, e)"""
import concurrent.futures as cf
import glob
import os
import shutil
import subprocess
import sys
import numpy as np
d = os.path.dirname(os.path.abspath(__file__)); S = d + "/vrsim.exe"; V = os.environ.get("VR_VOL", d + "/vol")


def corre(rom, fs, o):
    shutil.rmtree(o, ignore_errors=True); os.makedirs(o)
    return subprocess.run([S, "-o", o, rom] + fs, capture_output=True, text=True)


A, B = sys.argv[1:3]; G = {c: sorted(glob.glob(V + "/%s/*.bin" % c)) for c in (sys.argv[3] if len(sys.argv)>3 else "bme2lx")}; J = {}
with cf.ThreadPoolExecutor(6) as ex:
    for c in G:
        for n, rom in (("a", A), ("b", B)): J[c, n] = ex.submit(corre, rom, G[c], d + "/c_%s%s" % (c, n))
for c in G:
    T = {}
    for n in "ab":
        r = J[c, n].result(); T[n] = {}
        for l in r.stdout.splitlines():
            x = l.split()
            if " geo " in l and x[0] != "MEDIA": T[n][os.path.basename(x[0])] = (int(x[2]), int(x[4]), "SIN" in l)
        if r.stderr or r.returncode: print(c, n, r.returncode, r.stderr[:200])
    ok = [k for k in T["a"] if k in T["b"] and sum(T["a"][k][:2]) < 1300000]; dist = []
    for i, f in enumerate(G[c]):
        k = os.path.basename(f)
        if k not in ok: continue
        x, y = (np.fromfile(d + "/c_%s%s/%d_%s" % (c, n, i, k), ">u2")[:0x6000] for n in "ab"); q = 0
        for h in range(0, 16, 4): q += int((((x ^ y) >> h) & 15 != 0).sum())
        if q: dist.append((q, k))
    m = lambda n, j: sum(T[n][k][j] for k in ok) // len(ok)
    s = {n: sorted(sum(T[n][k][:2]) for k in ok) for n in "ab"}; p = len(ok) * 9 // 10
    print(c, len(ok), "geo %d -> %d  dib %d -> %d  tot %d -> %d | p90 %d -> %d | max %d -> %d" % (
        m("a", 0), m("b", 0), m("a", 1), m("b", 1), m("a", 0) + m("a", 1), m("b", 0) + m("b", 1), s["a"][p], s["b"][p], s["a"][-1], s["b"][-1]))
    print("   >668K: %d -> %d | distintas %d %s" % (sum(v > 668000 for v in s["a"]), sum(v > 668000 for v in s["b"]), len(dist), sorted(dist)[-4:]))
