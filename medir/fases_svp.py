"""fases_svp.py CARPETA: por fotograma, instrucciones del SVP en su bucle de espera de órdenes (0425-0437), esperando
el permiso de dibujar (2789-278B, lee 7F03 = 0x30FE06), en la geometría (desde la orden hasta el permiso) y dibujando
(desde el permiso hasta que avisa en 7F01 = 0x30FE02)."""
import glob, os, re, sys
rx = re.compile(r"^([0-9A-F]{4}): ")
rl = re.compile(r"loops for (\d+) instructions")
fase = "ocio"
for ruta in sorted(glob.glob(os.path.join(sys.argv[1], "svp_*.tr"))):
    c = {"ocio": 0, "permiso": 0, "geometria": 0, "dibujo": 0}
    ult = None
    for linea in open(ruta, encoding="latin-1"):
        m = rx.match(linea)
        if m:
            pc, n = int(m.group(1), 16), 1
        else:
            m2 = rl.search(linea)
            if not m2 or ult is None:
                continue
            pc, n = ult, int(m2.group(1))
        ult = pc
        if 0x425 <= pc <= 0x437:
            if fase == "dibujo":
                fase = "ocio"
            c["ocio"] += n
            continue
        if fase == "ocio":
            fase = "geometria"
        if 0x2789 <= pc <= 0x278B:
            c["permiso"] += n
            fase = "permiso"
            continue
        if fase == "permiso":
            fase = "dibujo"
        c[fase if fase != "ocio" else "geometria"] += n
    tot = sum(c.values())
    print(os.path.basename(ruta), tot, " ".join(f"{k} {100 * v / tot:.0f} %" for k, v in c.items()))
