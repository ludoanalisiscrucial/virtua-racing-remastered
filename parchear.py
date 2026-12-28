"""parchear.py ROM [SALIDA] [--clasica]: aplica Virtua Racing Remastered v1.0.0 a tu copia de Virtua Racing (USA).

Con --clasica, la versión que conserva el marcador original (Classic HUD).

Solo necesita Python 3. A diferencia de los programas de parches IPS, comprueba la ROM antes de tocar nada y el resultado
antes de guardarlo. Tu ROM no se modifica: escribe un archivo nuevo. El .ips, en la misma carpeta que este script.

Checks the ROM (USA version) first, then writes a NEW patched file; your ROM is left untouched."""
import os
import sys
import zlib

AQUI = os.path.dirname(os.path.abspath(__file__))
ANTES = 0x7E1A324A
NORMAL = (0x46FED6FB, "Virtua_Racing_Remastered_v1.0.0.ips", "Virtua Racing Remastered v1.0.0.md")
CLASICA = (0x29C4512F, "Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips", "Virtua Racing Remastered Classic HUD v1.0.0.md")
VIEJAS = (0x87114415, 0xE13F36A6, 0xF1A9F401, 0x3EA08F56, 0xD2868049, 0x548A6BB8,
          0x9504DBA1, 0x3C2571B9, 0x6F740BB7, 0x9BA804F0,
          0x1249475E, 0x304D81D5, 0x526C7BDB, 0x5D20E378, 0x99C6FAFD, 0x9B9B1D01, 0xB9F5BA46, 0xCAF1567C, 0xEE58EDCC,
          0x097B0D91, 0x4897A130, 0xC10E1E88)       # de la v0.9 a la v0.9995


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
    args = [a for a in sys.argv[1:] if a != "--clasica"]
    if len(args) not in (1, 2):
        sys.exit(__doc__)
    despues, nombre, nueva_rom = CLASICA if "--clasica" in sys.argv else NORMAL
    entrada = args[0]
    salida = args[1] if len(args) == 2 else os.path.join(os.path.dirname(os.path.abspath(entrada)), nueva_rom)
    with open(entrada, "rb") as f:
        rom = f.read()
    crc = zlib.crc32(rom)
    if crc in (NORMAL[0], CLASICA[0]) or crc in VIEJAS:
        sys.exit("Esa ROM ya está parcheada: hace falta la original.")
    if crc != ANTES:
        pista = " Parece un .smd: pásala antes a .md." if len(rom) % 1024 == 512 else ""
        sys.exit("No es la ROM que hace falta: CRC32 %08X, y tiene que ser %08X (Virtua Racing, USA).%s" % (crc, ANTES, pista))
    if os.path.exists(salida):
        sys.exit("Ya existe %s: bórralo o elige otro nombre." % salida)
    with open(os.path.join(AQUI, nombre), "rb") as f:
        nueva = aplicar(rom, f.read())
    if zlib.crc32(nueva) != despues:
        sys.exit("El resultado no es el esperado: descarga otra vez el .ips.")
    with open(salida, "wb") as f:
        f.write(nueva)
    print("Listo: %s (CRC32 %08X)" % (salida, despues))


if __name__ == "__main__":
    main()
