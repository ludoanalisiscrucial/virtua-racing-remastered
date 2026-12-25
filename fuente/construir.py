"""construir.py ROM_ORIGINAL [--salida CARPETA] — ensambla veinte.s y saca el parche de Virtua Racing a 20 fps.

Cada sección `.pXXXXXX` de veinte.s va a la dirección XXXXXX de la ROM (parches sobre el código de VR) y `.nuevo`
al hueco libre del final (desde NUEVO). Sale en CARPETA (por defecto, la carpeta de trabajo de este script):
  vr_20fps.ips       el parche (lo único que se puede repartir)
  vr_20fps.bin       la ROM parcheada, solo para probarla (NO se reparte)
  veinte.lst         el listado del ensamblador
Hace falta SGDK (https://github.com/Stephane-D/SGDK), por su ensamblador de 68000: --sgdk CARPETA o la variable GDK.
Corrige la suma de control de la cabecera (0x18E). Avisa si algo pisa código que no es el esperado."""
import argparse, os, re, struct, subprocess, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
BIN = ""                                # SGDK/bin, lo pone main()
NUEVO = 0x1F4000
HUECO_SVP = (0x00F08A, 0x018000)        # hueco de 0xFF dentro del espacio de programa del SVP ($7845-$C000 en palabras)
# lo que tiene que haber en la ROM original antes de parchear (para no pisar otra versión)
ESPERADO = {
    0x002728: "0c040007",
    0x003176: "08300007",
    0x001DF4: "4c000f84",
    0x02D528: "21fc001d3320dad0",
    0x02D548: "4eb9000203ec",
    0x0203D4: "4a38d86566fa",
    0x02D56E: "0c38001ad86466f8",
    0x024D2E: "0c38001ad86466f8",
    0x02516A: "0c38001ad86466f8",
    0x02569A: "0c38001ad86466f8",
    0x02514A: "33f8d90a0030fe0823fc0002516a00ff0002",
    0x025172: "3038d8de227b00044ed1",
    0x0251A6: "4ebac72833fc00010030fe06",
    0x0252A2: "4a790030fe02",
    0x02C302: "700822d822d8d369fffed569fff84a29fffb6706",
    0x02F614: "0c38001ad86466f8",
    0x030416: "0c38001ad86466f8",
    0x03371C: "0c38001ad86466f8",
    0x02C1D6: "31c0a008c0fc0048",
    0x02D6C8: "0002d740",
    0x02D898: "23fc0002534a00ff0002",
    0x0032D2: "083000070ef1",
    0x003386: "480001b5",
    0x003B7C: "08e0803d08e0101c00c0",
    0x004F22: "08c000000065",
    0x003542: "19eb1a0f480000b8",
    0x00356A: "67114c700126a716900390038714",
    0x0035E0: "67114c70015fa716900390038714",
    0x0039DE: "0232220987f34a1006f4220a00230037",
    0x003B06: "000e08e00818000a",
    0x003EA0: "180704c4003c9880",
    0x0041A6: "000e08e0441800c0",
    0x00446A: "003838014d700399",
    0x020D66: "11fc001bd8644e73",
    0x020D7E: "5338d864663c11fc001bd8644a38d865673046fc2700",
    0x0248AC: "0c38001ad86466f8",
    0x024852: "23fc000248ac00ff0002",
    0x0248B4: "3038d8de227b00044ed1",
    0x0248E8: "4ebacfe633fc00010030",
    0x024A10: "4a790030fe02",
    0x025878: "000258e2",
    0x022E94: "43f90030ec4047f90030ec0049f90030ec80",
    0x0254DE: "33f8d90a0030fe0823fc0002550a00ff0002",
    0x02550A: "0c38001ad86466f83038d8de227b00044ed1",
    0x02553E: "4ebac39033fc00010030fe06",
    0x025614: "4a790030fe02671a33fc00000030fe02",
    0x02562E: "33f8d90a0030fe08",
    0x02D6A8: "31fc0000d8de",
    0x0338E0: "31fc0000d8de",
    0x03046A: "31fc0010d8e431fc0004d8de",
    0x02C210: "43f8860045f8ac00",
    0x02C2EE: "700822d822d8d369fffed569fff851c8fff24e75",
    0x02254C: "0030ec40",
    0x022552: "0030ec00",
    0x022558: "0030ec80",
    0x0224B4: "0030ec2a",
    0x022C3E: "43f90030ec4045f90030ec0047f90030ec80",
    0x0224BA: "0030ec0a",
    0x023822: "0030eec0",
}


def correr(*a):
    r = subprocess.run([os.path.join(BIN, a[0] + ".exe")] + list(a[1:]), capture_output=True, text=True, cwd=AQUI)
    if r.returncode:
        sys.exit(f"{a[0]} falló:\n{r.stdout}\n{r.stderr}")
    return r.stdout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rom")
    ap.add_argument("--salida", default=AQUI)
    ap.add_argument("--solo-svp", action="store_true",
                    help="solo los cambios del programa del SVP, sobre el juego original: tiene que verse idéntico")
    ap.add_argument("--sgdk", default=os.environ.get("GDK", ""), help="carpeta de SGDK (por defecto, la variable GDK)")
    o = ap.parse_args()
    global BIN
    BIN = os.path.join(o.sgdk, "bin")
    if not o.sgdk or not os.path.exists(os.path.join(BIN, "as.exe")):
        sys.exit("No encuentro SGDK: pon su carpeta con --sgdk o en la variable GDK")
    o.rom, o.salida = os.path.abspath(o.rom), os.path.abspath(o.salida)
    os.makedirs(o.salida, exist_ok=True)
    subprocess.run([sys.executable, os.path.join(AQUI, "pintado.py"), o.rom], check=True)
    subprocess.run([sys.executable, os.path.join(AQUI, "coches.py")], check=True)
    subprocess.run([sys.executable, os.path.join(AQUI, "bolos.py")], check=True)
    subprocess.run([sys.executable, os.path.join(AQUI, "mapa.py"), o.rom], check=True)
    obj = os.path.join(o.salida, "veinte.o")
    correr("as", "-m68000", "-a=" + os.path.join(o.salida, "veinte.lst"), "-o", obj, "veinte.s")
    # secciones del objeto → guion del enlazador
    secs = re.findall(r"^\s*\d+\s+(\.p[0-9a-fA-F]{6}|\.nuevo)\s", correr("objdump", "-h", obj), re.M)
    ld = os.path.join(o.salida, "veinte.ld")
    with open(ld, "w") as f:
        f.write("SECTIONS {\n")
        for s in secs:
            dire = NUEVO if s == ".nuevo" else int(s[2:], 16)
            f.write(f"  {s} 0x{dire:06X} : {{ *({s}) }}\n")
        f.write("  /DISCARD/ : { *(*) }\n}\n")
    elf = os.path.join(o.salida, "veinte.elf")
    correr("ld", "-T", ld, "-o", elf, obj)
    srec = os.path.join(o.salida, "veinte.srec")
    correr("objcopy", "-O", "srec", elf, srec)
    trozos = {}
    for linea in open(srec):
        if linea[:2] in ("S1", "S2", "S3"):
            n = {"S1": 2, "S2": 3, "S3": 4}[linea[:2]]
            cnt = int(linea[2:4], 16)
            dire = int(linea[4:4 + 2 * n], 16)
            datos = bytes.fromhex(linea[4 + 2 * n:4 + 2 * cnt - 2])
            trozos[dire] = datos
    rom = bytearray(open(o.rom, "rb").read())
    for dire, esp in ESPERADO.items():
        if rom[dire:dire + len(esp) // 2].hex() != esp:
            sys.exit(f"La ROM no es la esperada en {dire:06X}: {rom[dire:dire + len(esp) // 2].hex()}")
    nuevo = bytearray(rom)
    for dire, datos in trozos.items():
        if (dire >= NUEVO or HUECO_SVP[0] <= dire < HUECO_SVP[1] or 0x01C0C0 <= dire < 0x020000 or 0x130300 <= dire < 0x138000 or 0x0BCA00 <= dire < 0x0C0000 or 0x0E7A00 <= dire < 0x0F0000) and any(b != 0xFF for b in rom[dire:dire + len(datos)]):
            sys.exit(f"El hueco de {dire:06X} no está libre")
        if o.solo_svp and dire >= 0x20000:
            continue
        nuevo[dire:dire + len(datos)] = datos
    fin = max(d + len(x) for d, x in trozos.items() if d >= NUEVO)
    assert fin <= len(rom)
    print(f"código nuevo: {NUEVO:06X}-{fin:06X} ({fin - NUEVO} bytes)")
    suma = sum(struct.unpack(f">{(len(nuevo) - 0x200) // 2}H", nuevo[0x200:])) & 0xFFFF
    nuevo[0x18E:0x190] = struct.pack(">H", suma)
    open(os.path.join(o.salida, "vr_20fps.bin"), "wb").write(nuevo)
    # IPS: tramos que cambian
    ips = bytearray(b"PATCH")
    i = 0
    while i < len(nuevo):
        if nuevo[i] != rom[i]:
            j = i
            while j < len(nuevo) and (nuevo[j] != rom[j] or (j + 1 < len(nuevo) and nuevo[j + 1] != rom[j + 1])) \
                    and j - i < 0xFFFF:
                j += 1
            if i == 0x454F46:
                i -= 1
            ips += struct.pack(">I", i)[1:] + struct.pack(">H", j - i) + nuevo[i:j]
            i = j
        else:
            i += 1
    ips += b"EOF"
    open(os.path.join(o.salida, "vr_20fps.ips"), "wb").write(ips)
    print(f"parche: {len(ips)} bytes; suma de control {suma:04X}")


if __name__ == "__main__":
    main()
