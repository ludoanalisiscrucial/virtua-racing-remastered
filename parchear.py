"""parchear.py ROM [SALIDA] [--consola | --emulador]: aplica Virtua Racing Remastered a tu copia de Virtua Racing (USA).

Sin nada más, la v0.9. Con --consola o --emulador, la v0.95 de prueba (carpeta prueba/).

Solo necesita Python 3. A diferencia de los programas de parches IPS, comprueba la ROM antes de tocar nada y el resultado
antes de guardarlo. Tu ROM no se modifica: escribe un archivo nuevo. Los .ips, donde vienen en el repositorio.

Checks the ROM (USA version) first, then writes a NEW patched file; your ROM is left untouched."""
import os
import sys
import zlib

AQUI = os.path.dirname(os.path.abspath(__file__))
ANTES = 0x7E1A324A
PARCHES = {
    "": ("Virtua_Racing_Remastered_v0.9.ips", 0x87114415, "Virtua Racing Remastered v0.9.md"),
    "--consola": ("prueba/Virtua_Racing_Remastered_v0.95_consola.ips", 0xE13F36A6, "Virtua Racing Remastered v0.95 consola.md"),
    "--emulador": ("prueba/Virtua_Racing_Remastered_v0.95_emulador.ips", 0xF1A9F401, "Virtua Racing Remastered v0.95 emulador.md"),
}


def aplicar(rom, ips):
    if ips[:5] != b"PATCH":
        raise ValueError("el archivo no es un parche IPS")
    sal, i = bytearray(rom), 5
    while ips[i:i + 3] != b"EOF":
        if i + 5 > len(ips):
            raise ValueError("el parche está cortado: descárgalo otra vez")
        dire, n = int.from_bytes(ips[i:i + 3], "big"), int.from_bytes(ips[i + 3:i + 5], "big")
        i += 5
        if n:
            datos = ips[i:i + n]
            i += n
        else:                                   # tramo de un solo valor repetido
            datos = ips[i + 2:i + 3] * int.from_bytes(ips[i:i + 2], "big")
            i += 3
        if dire + len(datos) > len(sal):
            sal += bytes(dire + len(datos) - len(sal))
        sal[dire:dire + len(datos)] = datos
    return bytes(sal)


def main():
    ops = [a for a in sys.argv[1:] if a in PARCHES]
    args = [a for a in sys.argv[1:] if a not in PARCHES]
    if len(args) not in (1, 2) or len(ops) > 1:
        sys.exit(__doc__)
    ips, despues, nombre = PARCHES[ops[0] if ops else ""]
    entrada = args[0]
    salida = args[1] if len(args) == 2 else os.path.join(os.path.dirname(os.path.abspath(entrada)), nombre)
    with open(entrada, "rb") as f:
        rom = f.read()
    crc = zlib.crc32(rom)
    if crc in [p[1] for p in PARCHES.values()]:
        sys.exit("Esa ROM ya está parcheada: hace falta la original.")
    if crc != ANTES:
        pista = " Parece un .smd: pásala antes a .md." if len(rom) % 1024 == 512 else ""
        sys.exit("No es la ROM que hace falta: CRC32 %08X, y tiene que ser %08X (Virtua Racing, USA).%s" % (crc, ANTES, pista))
    if os.path.exists(salida):
        sys.exit("Ya existe %s: bórralo o elige otro nombre." % salida)
    with open(os.path.join(AQUI, ips), "rb") as f:
        nueva = aplicar(rom, f.read())
    if zlib.crc32(nueva) != despues:
        sys.exit("El resultado no es el esperado: descarga otra vez el .ips.")
    with open(salida, "wb") as f:
        f.write(nueva)
    print("Listo: %s (CRC32 %08X)" % (salida, despues))


if __name__ == "__main__":
    main()
