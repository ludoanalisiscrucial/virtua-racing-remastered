| Virtua Racing Remastered (LudoAnálisis Crucial). Licencia MIT. El motor del parche. Lleva también los cambios sueltos del programa del SVP.

        .equ SOMBRA_A, 0xFF5400
        .equ SOMBRA_B, 0xFF6200
        .equ VARS,     0xFF7000
        .equ SEL,      VARS+10         | 0: escriben en A; 1: en B (la RAM empieza a cero)
        .equ FASE,     VARS+0
        .equ KF,       VARS+2          | fotogramas desde el último paso de física (0-3)
        .equ LIBRE,    VARS+0xFE
        .equ TURNO,    TEL+0x84
        .equ PEDIDA,   VARS+4
        .equ ATRASO,   VARS+6
        .equ P_JOB,    VARS+30
        .equ P_DACC,   VARS+32
        .equ P_SCROLL, VARS+36         | 0: no se toca
        .equ ESTADO,   VARS+8
        .equ BN,       VARS+14
        .equ CABINA,   VARS+12         | la imagen que se prepara es la de la vista de cabina
        .equ LN,       VARS+16         | … y se puede borrar hasta aquí (lo ya copiado)
        .equ PLANO,    VARS+18
        .equ TEL,      0xFF3000
        .equ UMBRAL_BORRAR, 3          | borrar solo si $D864 >= esto
        .equ ESCRITO,  VARS+20        | traspaso y orden de la imagen siguiente ya puestos
        .equ CAMBIO,   VARS+22         | en este fotograma se ha cambiado de búfer (FASE 0)
        .equ EDAD,     VARS+24         | fotogramas desde el último cambio de búfer
        .equ FINDMA2,  VARS+26
        .equ FINDMA,   VARS+28         | línea de la última interrupción
        .equ MAPA,     VARS+40
        .equ MAPA_V,   VARS+42
        .equ SUBIR,    VARS+44
        .equ LINEA_ON, VARS+46
        .equ AVISO,    VARS+48
        .equ CARRERA,  VARS+50
        .equ FRANJA,   VARS+64         | las 32 celdas de la franja del marcador
        .equ FRANJA2,  VARS+128        | las de la franja de arriba (cuentavueltas y marcha)
        .equ NUEVA,    VARS+52
        .equ CIELO_SIG, VARS+0xC0
        .equ CIELO,    VARS+0xD8       | … y el de la que se está copiando a la pantalla
        .equ HPREV,    VARS+0xF0       | rumbo de la imagen anterior
        .equ ACC1,     VARS+0xF2       | desplazamiento de las nubes altas y de las bajas
        .equ ACC2,     VARS+0xF4
        .equ MBUF,     VARS+0xF8
        .equ FONDO,    VARS+0xFA
        .equ MODO,     VARS+54          | 1: carrera; 2: intro (la demo de la portada, $2550A)
        .equ GUION0,   VARS+56
        .equ GUION1,   VARS+58
        .equ CORTE,    VARS+60
        .equ CTEL,     VARS+62
        .equ CTEL0,    VARS+0xFC        | … y en el anterior
        .equ VS_B,     VARS+38
        .equ SUELO,    0x30FF00
        .equ SUBE_SUELO, 16
        .equ COLOR_SUELO, 0xAA00
        .equ NUBES,    VARS+0xF6       | las nubes están en la tabla de sprites
        .ifdef CLASICA
        .equ T_NUBES,  0x5ED           | una sola nube grande (la otra, del revés) y la pequeña
        .equ T_PEQUE,  0x764-0x5ED
        .equ T_A,      0x738           | las 38 teselas propias de la imagen A
        .equ T_MAPA,   0x780           | la mitad de abajo del mapa
        .equ AGUJA_V,  FRANJA          | la aguja que está copiada
        .equ PRI_NUBE, 40
        .else
        .equ T_NUBES,  0x4CE           | sus patrones: hueco que dejó el reparto nuevo de la imagen
        .equ T_PEQUE,  32
        .equ T_A,      0x680
        .equ T_MAPA,   0x6A7
        .equ PRI_NUBE, 1
        .endif
        .equ N_NUBES,  10
        .equ NUBES_SPR, 0xFF8AC0
        .equ N_ALTAS,  5
        .equ VIENTO_1, 8
        .equ VIENTO_2, 5
        .equ MARCHAS,  0xA000+0x738    | sus patrones: primero las 7 cifras de la marcha
        .equ PANEL,    0xA000+0x762
        .equ CUADROS,  0xA000+0x763
        .equ LETRA,    0xA000+0x73F
        .equ D864,     0xFFD864
        .equ TRAMOS,   12
        .macro  LEJOS_TABLA
        .word   0x5AA0+12, 0x27FF      | Beginner
        .word   0x5AA0+LM, ZM          | Medium
        .word   0x5AA0+LE, ZE          | Expert
        .endm
        .equ LM, 11
        .equ ZM, 0x23FF
        .equ LE, 11
        .equ ZE, 0x23FF
        .equ X_LEJOS,  0x4000
        .equ DOS_CARAS, 1
        .equ Z_JUNTAS, 0x1800
        .equ LISTA,    0x30FEC0        | números de los tramos ($7F60 en el SVP)
        .equ MARCA,    0x30FEF0
        .equ UMBRAL_ESCRIBIR, 2

        .equ DRAM,     0x30EC00        | traspaso al SVP (en el bus del 68000)
        .equ D86C,     0xFFD86C        | búfer que dibuja el SVP (0: el de $300000)
        .equ D8DE,     0xFFD8DE
        .equ D8E4,     0xFFD8E4
        .equ D8E0,     0xFFD8E0        | scroll vertical: qué imagen se ve
        .equ DACC,     0xFFDACC
        .equ D90A,     0xFFD90A        | orden del SVP (2 = carrera)

        .section .p0211bc,"ax"
        tst.b   0xFFFFD906.w
        bne     9f
        movea.l 0xFFFFDAD4.w,%a0
        move.w  #0x100,0xA11100
1:      btst    #0,0xA11100
        bne.s   1b
        lea     0xA01F80,%a1
        tst.b   0xFFFFD907.w            | muestra nueva ($2117E lo pone a cero): nada listo
        bne.s   1f
        move.b  #1,0xFFFFD907.w
        move.b  #1,0x15(%a1)
        move.b  #0,0x29(%a1)
        move.b  #0,0x2A(%a1)
        tst.b   (%a1)
        bne.s   1f
        move.b  5(%a1),%d0
        cmpi.b  #0x80,%d0
        beq.s   1f
        cmpi.b  #0xBC,%d0
        bhi.s   1f
        move.b  #0,0x15(%a1)
1:      moveq   #1,%d1
2:      tst.b   (%a1)
        beq.s   3f
        tst.b   0x15(%a1)
        beq     8f
        bra.s   5f
3:      tst.b   3(%a1)                  | ha acabado (o la ha quitado la música)
        beq     7f
        tst.b   0x16(%a1)
        bne     8f
        move.b  5(%a1),%d0              | por dónde va
        tst.b   0x15(%a1)
        beq.s   4f
        tst.b   0x29(%a1)               | toca la primera
        bne     8f
        cmpi.b  #0xBC,%d0
        bcc.s   5f
        cmpi.b  #0x80,%d0
        bne     8f
        tst.b   0x2A(%a1)
        bne     8f
5:      lea     0xA01E80,%a1
        bsr.s   copia_voz
        move.b  #1,0x29(%a1)
        move.b  #0,0x15(%a1)
        bra.s   6f
4:      tst.b   0x2A(%a1)               | toca la segunda
        bne.s   8f
        cmpi.b  #0xBC,%d0
        bcs.s   5f
        bne.s   8f
        tst.b   0x29(%a1)
        bne.s   8f
5:      lea     0xA01EBC,%a1
        bsr.s   copia_voz
        move.b  #1,0x2A(%a1)
        move.b  #1,0x15(%a1)
6:      moveq   #0,%d0
        move.b  0xFFFFD86F.w,%d0
        move.l  %a0,0xFFFFDAD4.w
        lea     0xE77E0,%a0
        move.l  (%a0,%d0.w),%d0
        movea.l 0xFFFFDAD4.w,%a0
        cmpa.l  %d0,%a0
        bcc.s   7f
        dbra    %d1,2b
8:      move.w  #0,0xA11100
        rts
7:      move.w  #0,0xA11100
        jmp     0x21382
9:      rts
copia_voz:
        .rept   60
        move.b  (%a0)+,(%a1)+
        .endr
        lea     0xA01F80,%a1
        rts

        .section .p024852,"ax"          | arranque de la carrera: move.l #$248AC,$FF0002 (10 bytes)
        jsr     inicio
        nop
        nop

        .section .p0248b4,"ax"          | despacho del estado (10 bytes)
        jmp     despacho
        nop
        nop

        .section .p0248e8,"ax"          | estado 0: sin cambio de búfer ni permiso (los da FASE 0)
        nop
        nop
        nop
        nop
        nop
        nop

        .section .p024a10,"ax"          | estado 3: no pide imagen al SVP; vuelve siempre al estado 0
        bra.s   .+0x20

        .section .p025878,"ax"
        .long   trozo2_y_0c

        .section .p02c2ee,"ax"
        jmp     mapa_spr

        .section .p02c1d6,"ax"
        jsr     rumbo
        nop
        .section .p02c210,"ax"          | dibujar el mapa: lea $8600,A1 / lea $AC00,A2 (8 bytes)
        jsr     mapa
        nop

        .section .p02254a,"ax"
        jsr     cam_a1_40
        .section .p022550,"ax"
        jsr     s_a2_00
        .section .p022556,"ax"
        jsr     s_a3_80
        .section .p022ff2,"ax"
        jsr     s_a2_02
        .section .p022e46,"ax"
        jsr     s_a1_00
        .section .p02301c,"ax"          | lea $30EC2A,A2
        jsr     s_a2_2a
        .section .p020eb8,"ax"
        jsr     mando6
        .section .p022c3e,"ax"          | la misma cámara, en Free Run
        jsr     cam_a1_40
        jsr     s_a2_00
        jsr     s_a3_80
        .section .p0224b2,"ax"
        jsr     s_a1_2a
        .section .p0224b8,"ax"          | move.w $30EC0A.l,D0
        jsr     s_d0_0a
        .section .p023820,"ax"
        jsr     s_a1_2c0

        .section .p02beba,"ax"          | lea $30EC40,A2 / lea $30EC80,A3 (12 bytes)
        jsr     vista
        nop
        nop
        nop
        .section .p02c072,"ax"          | move.w #1,$30FE0E (8 bytes)
        jsr     vista_si
        nop
        .section .p02c09a,"ax"          | move.w #1,0(A3) (6 bytes)
        jsr     vista_esp
        .section .p02c124,"ax"          | move.w #0,$30ED40 / move.w #0,$30FE0E (16 bytes)
        jsr     vista_no
        nop
        nop
        nop
        nop
        nop

        .section .p020d66,"ax"          | interrupción V: move.b #27,$D864 (6 bytes) / rte
        jmp     vertical

        .section .p0248ac,"ax"
        nop
        nop
        nop
        nop

        .section .p020d7e,"ax"
        subq.b  #1,0xFFFFD864.w
        bne.s   1f
        jmp     dma_vr
1:      tst.w   CARRERA
        bne.s   2f
        rte
2:      bmi.s   3f
        jmp     linea
3:      jmp     linea_dos           | 2 jugadores (dos.s)

        .section .p0254de,"ax"
        nop
        nop
        nop
        nop
        jsr     inicio_i
        nop
        nop
        .section .p02550a,"ax"          | espera a $D864 (8) y despacho (10)
        nop
        nop
        nop
        nop
        jmp     despacho
        nop
        nop
        .section .p02553e,"ax"          | estado 0: sin cambio de búfer ni permiso
        nop
        nop
        nop
        nop
        nop
        nop
        .section .p025614,"ax"
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        .section .p02562e,"ax"          | y no le da la orden, salvo si $2C6C0 ha cambiado de bucle
        jsr     intro_orden
        nop
        rts
        .section .p02c746,"ax"
        .long   CTEL
        .section .p02c85c,"ax"
        .long   CTEL
        .section .p02c892,"ax"
        .long   CTEL
        .section .p02c8b0,"ax"
        .long   CTEL
        .section .p02ca44,"ax"
        .long   CTEL
        .section .p022e94,"ax"          | (esta cámara la usa también la carrera, al acabar)
        jsr     cam_a1_40
        jsr     s_a3_00
        jsr     s_a4_80

        .section .p03046a,"ax"
        move.w  #4,0xFFFFD8DE.w
        jmp     0x30478

        .section .p004f22,"ax"          | $2791: final de la espera del permiso (ld EXT4,0)
        .word   0x4C00, 0x7850          | bra $7850

        .section .p00f0a0,"ax"          | $7850 (hueco de 0xFF)
        .word   0x08C0, 0x0000          | ld EXT4,0        (lo que había: permiso consumido)
        .word   0x3801                  | subi 1 (unidasm lo llama addi; sumar es 0x9801)
        .word   0x4C50, 0x7856          | bra z=0,$7856
        .word   0x0065                  | ret
        .word   0x0013
        .rept   6
        .word   0x9003                  | shl                    × 64 palabras
        .endr
        .word   0x9006                  | neg
        .word   0x8800, 0x3000          | addi A,$3000
        .word   0x0023                  | ld Y,A
        .word   0x08E0, 0x7F02          | ld EXT6,$7F02          búfer ($30FE04: 0 o 0x3000)
        .word   0x08E0, 0x0018          | ld EXT6,$18
        .word   0x000C, 0x003C          | ld -,EXT4 / ld A,EXT4
        .word   0x8002                  | add A,Y
        .word   0x00E3                  | ld EXT6,A
        .word   0x08E0, 0x0818          | ld EXT6,$818           DRAM, avanza de 1 en 1
        .word   0x00C0                  | ld EXT4,-              PM4 en escritura
        .word   0x0031                  | ld A,X
        .word   0x3801                  | subi 1
        .rept   64                      | $786E
        .word   0x08C0, 0x0000          | ld EXT4,0
        .endr
        .word   0x3801                  | subi 1
        .word   0x4C70, 0x786E          | bra n=0,$786E
        .word   0x0065                  | ret

        .section .p003b7c,"ax"          | $1DBE
        .word   0x4C00, 0x7B80          | bra $7B80

        .section .p00f700,"ax"          | $7B80
        .word   0x08E0, 0x803D, 0x08E0, 0x101C, 0x00C0, 0x00C3, 0x00C3, 0x00C3   | lo que hacía $1DBE
        .word   0x08E0, 0x8047, 0x08E0, 0x101C, 0x00C0, 0x00C3
        .word   0x08E0, 0x8039, 0x08E0, 0x081C, 0x00C0
        .word   0x6800, 0x0096          | cmpi A,$96
        .word   0x4D50, 0x7B9C          | bra z=1,$7B9C
        .word   0x4C00, 0x7BA1, 0x0000, 0x0000, 0x0000          | bra $7BA1
        .word   0x08C0, 0x4C00, 0x08C0, 0x7A00, 0x0065          | $7B9C: bra $7A00 / ret
        .word   0x7874                  | $7BA1: cmpi A,$74 (la pista)
        .word   0x4D50, 0x7BA9          | bra z=1,$7BA9
        .word   0x08C0, 0x0000, 0x08C0, 0x0000, 0x0065          | nop, nop / ret
        .word   0x08C0, 0x4C00, 0x08C0, 0x7F00, 0x0065          | $7BA9: bra $7F00 / ret

        .section .p00f400,"ax"          | $7A00
        .equ    POLI, 0x7A00
poli:
        .macro FILA3 desp
        .word   0xB734, 0x9774, 0x97B4, 0x97F4, 0x97F0
        .rept   \desp
        .word   0x9003
        .endr
        .word   0x0435
        .endm
        .macro VERTICE bit, desp, ini, BASE
        .if \desp == 3
        .word   0x0583, 0x0587, 0x058B                          | x, y, z de EXT0
        .else                                                   | pista: menos la posición de la cámara (0074)
        .word   0x0038, 0x27C0, 0x0533, 0x0038, 0x27C1, 0x0537, 0x0038, 0x27C2, 0x053B
        .endif
        .word   0x1810                                          | ldi r0,$10
        FILA3   \desp
        .word   0x9007, 0x6712                                  | abs / cmp A,112 (límite de x)
        .word   0x4D70, (. - \ini) / 2 + \BASE + 4              | bra n=1, siguiente
        .word   0x06EF, 0xD800 + \bit, 0x0EEF                   | EF |= bit
        FILA3   \desp
        FILA3   \desp
        .word   0x6711                                          | cmp A,111 (z lejana)
        .word   0x4D70, (. - \ini) / 2 + \BASE + 6
        .word   0x06EF, 0xD800 + \bit, 0x0EEF                   | EF |= bit
        .word   0x0209, 0x0235                                  | recuperar z
        .word   0x66F4                                          | cmp A,F4 (z cercana)
        .word   0x4C70, (. - \ini) / 2 + \BASE + 4
        .word   0x06EE, 0xD800 + \bit, 0x0EEE                   | EE |= bit
        .endm
        .macro SIGUIENTE ini, BASE                              | ED - 1; quedan: otra vuelta (0032-0038) / ret
        .word   0x06ED, 0x3801, 0x0EED, 0x4D70, (. - \ini) / 2 + \BASE + 9
        .word   0x0713, 0x671B, 0x4C70, 0x0053, 0x0038, 0x0EEC
        .word   0x4C00, \BASE
        .word   0x0065
        .endm
        .macro POLIGONOS ini, BASE, desp, k
        .word   0xB800, 0x0EEF, 0x0EEE                          | EF = EE = 0
        .word   0x0D0F, \k, 0x19E0                              | (r7|11) = k; ldi r1,$E0
        VERTICE 1, \desp, \ini, \BASE
        VERTICE 2, \desp, \ini, \BASE
        VERTICE 4, \desp, \ini, \BASE
        .word   0x06EC, 0xB810                                  | ¿triángulo?
        .word   0x4C50, (tri\@ - \ini) / 2 + \BASE
        VERTICE 8, \desp, \ini, \BASE
        .word   0x18F0, 0x1C10, 0x1DFF                          | r0, r4 y r5 como los dejaba 01C5
        .if \desp == 1
        .word   0x06EF, 0xA000, 0x4850, 0x9EA0                  | si EF != 0, ver si se puede salvar
        .if DOS_CARAS
        .word   0x0711, 0xC800, 0xFFBF, 0xE800, 0x0040, 0xA6EC, 0x0EEC
        .endif
        .endif
        .word   0x06EF, 0xA000, 0x4950, 0x01EB                  | si EF = 0, call 01EB
        SIGUIENTE \ini, \BASE
tri\@:
        .word   0x18EC, 0x1C08, 0x1DFF
        .if \desp == 1
        .word   0x06EF, 0xA000, 0x4850, 0x9F00
        .if DOS_CARAS
        .word   0x0711, 0xC800, 0xFFBF, 0xE800, 0x0040, 0xA6EC, 0x0EEC
        .endif
        .endif
        .word   0x06EF, 0xA000, 0x4950, 0x02D6                  | si EF = 0, call 02D6
        SIGUIENTE \ini, \BASE
        .endm
        POLIGONOS poli, POLI, 3, 0x400

        .section .p00fe00,"ax"
        .equ    POLP, 0x7F00
polp:
        POLIGONOS polp, POLP, 1, 0x20

        .section .p010200,"ax"          | $8100
        .word   0x4800, 0x01B5          | cargar matriz y modelo (lo que había)
        .word   0x0032                  | ld A,Y
        .word   0x6800, 0x4000          | cmpi A,$4000
        .word   0x4D70, 0x8118          | bra n=1, ret
        .word   0x6800, 0x546A, 0x4D50, 0x8118
        .word   0x061B, 0x8800, 0x0200  | z + 512
        .word   0x4D70, 0x8119          | bra n=1, fuera
        .word   0x0613, 0x9007, 0x9002  | |x| / 2
        .word   0x261B                  | sub A,z
        .word   0x6800, 0x0300          | cmpi A,768
        .word   0x4C70, 0x8119          | bra n=0, fuera
        .word   0x0065                  | $8118: ret
        .word   0x0015                  | $8119: quitar la vuelta de la pila
        .word   0x4C00, 0x0012          | y al objeto siguiente
        .section .p003386,"ax"          | $19C3 (IRAM 000C): call 01B5
        .word   0x4800, 0x8100

        .section .p00272a,"ax"
        .word   10
        .section .p003178,"ax"          | $18BC
        .word   10
        .section .p001df4,"ax"
        .word   0x4C00, 0x9FE0
        .section .p013fc0,"ax"          | $9FE0: si $30FE10 es negativo, las coloca el 68000 (bolos)
        .word   0x07C0, 0xA000          | ld A,1C0 / and A,-
        .word   0x4D70, 0x9FE6          | bra n=1, volver
        .word   0x4C00, 0x0F84
        .word   0x07F0, 0x1531, 0x9801, 0x0FF0, 0x0361
        .section .p02d548,"ax"          | jsr $203EC, al empezar esa pantalla
        jsr     sega_ini
        .section .p0203d4,"ax"
        jsr     espera
        .section .p02d56e,"ax"
        jsr     espera26
        nop
        .section .p02d6a8,"ax"
        jsr     tarde_sega
        .section .p0338e0,"ax"          | bucle de $3371C: lo mismo
        jsr     tarde_otro
        .section .p024d2e,"ax"
        jsr     espera26
        nop
        | Free Run: los mismos estados que la carrera, con su tabla ($2517C)
        .section .p02514a,"ax"
        nop
        nop
        nop
        nop
        jsr     inicio_l
        nop
        nop
        .section .p02516a,"ax"          | espera a $D864 (8) y despacho (10)
        nop
        nop
        nop
        nop
        jmp     despacho
        nop
        nop
        .section .p0251a6,"ax"          | estado 0: sin cambio de búfer ni permiso
        nop
        nop
        nop
        nop
        nop
        nop
        .section .p0252a2,"ax"          | estado 3: no pide imagen al SVP; vuelve siempre al estado 0
        bra.s   .+0x20
        .section .p024d02,"ax"
        jsr     dos_orden
        nop
        .section .p024eac,"ax"
        jsr     dos_orden
        nop
        .section .p024f42,"ax"
        jsr     dos_orden
        nop
        .section .p0257ca,"ax"
        jsr     rep_orden
        nop
        .section .p02583c,"ax"
        jsr     rep_orden
        nop
        .section .p02c302,"ax"
        jmp     mapa_spr_l
        .section .p02569a,"ax"
        jsr     espera26
        nop
        .section .p02f614,"ax"
        jsr     espera26
        nop
        .section .p030416,"ax"
        jsr     espera26
        nop
        .section .p03371c,"ax"
        jsr     espera26
        nop
        .section .p02d6c8,"ax"
        .long   bolos
        .section .p02d89a,"ax"          | y al acabar, en vez de la intro ($2534A), el logo del canal
        .long   logo_canal
        .section .p02d52a,"ax"
        .long   paleta_sega
        .section .p0032d2,"ax"          | $1969: ld A,7 (tramos - 1)
        .word   0x4C00, 0x8120
        .section .p010240,"ax"          | $8120
        .word   0x08E0, (MARCA-0x300000)/2, 0x08E0, 0x0818, 0x000C, 0x003C
        .word   0x2800, 0x5AA0          | subi A,$5AA0
        .word   0x4D70, 0x8134          | bra n=1, $8134
        .word   0x7811, 0x4C70, 0x8134  | cmpi A,17 / bra n=0, $8134
        .word   0x3801, 0x0EF1          | tramos - 1
        .word   0x003C, 0x0F11, 0x0000  | z lejana, de la palabra siguiente
        .word   0x4C00, 0x196C
        .word   0x0830, 0x0007, 0x0EF1, 0x4C00, 0x196C          | $8134

        .section .p003b06,"ax"
        .word   0x4C00, 0x9E40, 0x0000, 0x0000
        .section .p013c80,"ax"          | $9E40
        .word   0x06F1, 0x3808, 0x4D70, 0x9E4C                  | ¿más de 8 tramos?
        .word   0x08E0, (LISTA-0x300000)/2, 0x08E0, 0x0818, 0x000A, 0x4C00, 0x1D87, 0x0000
        .word   0x000E, 0x08E0, 0x0818, 0x000A, 0x4C00, 0x1D87  | $9E4C

        .macro JUNTA vuelta, no
        .word   0x6711, 0x4C70, \no     | cmp A,111 / bra n=0 (lo que había)
        .word   0x4C00, \vuelta, 0x0000, 0x0000
        .endm
        .macro CASILLA donde, vuelta
        .word   0x6800, Z_JUNTAS, 0x4D70, \donde+9
        .word   0x2800, Z_JUNTAS, 0x9002, 0x8800, Z_JUNTAS
        .word   0xA716, 0x9003, 0x9003, 0x8714                  | casilla × 16 (lo que había)
        .word   0x4C00, \vuelta
        .endm
        .section .p00356a,"ax"          | $1AB5 (cuadriláteros)
        JUNTA   0x9E00, 0x0126
        .section .p0035e0,"ax"          | $1AF0 (triángulos)
        JUNTA   0x9E10, 0x015F
        .section .p013c00,"ax"          | $9E00
        CASILLA 0x9E00, 0x0105
        .section .p013c20,"ax"          | $9E10
        CASILLA 0x9E10, 0x0140

        .macro LLENA otra, no
        .word   0x0237, 0x3810, 0x0437  | casilla - 1
        .word   0x6800, 0x8000, 0x4D70, \no
        .word   0x4C00, \otra
        .endm
        .section .p00358a,"ax"          | $1AC5 (cuadriláteros): adónde va si está llena
        .word   0x9F60
        .section .p003600,"ax"          | $1B00 (triángulos)
        .word   0x9F70
        .section .p013ec0,"ax"          | $9F60
        LLENA   0x0106, 0x0126
        .section .p013ee0,"ax"          | $9F70
        LLENA   0x0141, 0x015F

        .section .p003680,"ax"          | $1B40 (IRAM 0189)
        .word   0x4C00, 0x9E90
        .section .p013d20,"ax"          | $9E90
        .word   0x06E2, 0x86E5, 0x86E8, 0x86EB, 0x9002, 0xA800, 0x7FFF, 0x9002, 0x0065

        .section .p0039de,"ax"          | $1CEF (IRAM 0338)
        .word   0x4C00, 0x9E60
        .section .p013cc0,"ax"          | $9E60
        .word   0x0232, 0x2209          | diferencia (lo que había)
        .word   0x6800, 0x2000, 0x4C70, 0x9E6E
        .word   0x87F3, 0x4A10, 0x06F4, 0x220A, 0x0023, 0x0037, 0x4C00, 0x0340
        .word   0x2800, 0x2000, 0x6800, 0x1000, 0x4D70, 0x9E76, 0x0830, 0x0FFF      | $9E6E
        .word   0x8800, 0xE100          | $9E76
        .word   0x4A10, 0x06F4, 0x220A, 0x0023, 0x0037
        .rept   8
        .word   0x9002
        .endr
        .word   0x4C00, 0x0340
        .macro SALVA x, z, ini, BASE
        .word   0x06\z, 0x6711, 0x4C70, (no\@ - \ini) / 2 + \BASE            | z lejana: fuera
        .word   0x06\x, 0x9007, 0x6712, 0x4D70, (si\@ - \ini) / 2 + \BASE     | |x| < límite: bien
        .word   0x6800, X_LEJOS, 0x4C70, (no\@ - \ini) / 2 + \BASE
        .word   0x9002, 0x9002, 0x9002, 0x9002, 0x66\z, 0x4D70, (si\@ - \ini) / 2 + \BASE   | |x| / 16 < z
no\@:   .word   0x0065
si\@:
        .endm
        .section .p013d40,"ax"          | $9EA0
salva4:
        .word   0x06EE, 0xA000, 0x4D50, 0x9EA0+5, 0x0065           | si toca el plano cercano, no: al cortarlo desbordaría
        SALVA   E0, E2, salva4, 0x9EA0
        SALVA   E3, E5, salva4, 0x9EA0
        SALVA   E6, E8, salva4, 0x9EA0
        SALVA   E9, EB, salva4, 0x9EA0
        .word   0xB800, 0x0EEF, 0x0065
        .section .p013e00,"ax"          | $9F00
salva3:
        .word   0x06EE, 0xA000, 0x4D50, 0x9F00+5, 0x0065           | si toca el plano cercano, no: al cortarlo desbordaría
        SALVA   E0, E2, salva3, 0x9F00
        SALVA   E3, E5, salva3, 0x9F00
        SALVA   E6, E8, salva3, 0x9F00
        .word   0xB800, 0x0EEF, 0x0065
        .section .p01c200,"ax"          | $E100
        .set    dz, 0x2000
        .rept   0x1000
        .word   0x800000/dz
        .set    dz, dz+1
        .endr

        .include "pintado.s"

        .section .p00fc00,"ax"          | $7E00
        .equ    CASILLAS, 0x7E00
casillas:
        .rept   16
        .word   0x0038, 0x3801, 0x4870, (casilla_llena - casillas) / 2 + CASILLAS   | leer; si hay algo, call
        .endr
        .word   0x06FA, 0x3810, 0x0EFA, 0x4C70, CASILLAS
        .word   0x4C00, 0x039E
casilla_llena:                                                  | como 0380-0398
        .word   0x0EFC, 0x003E, 0x000E, 0x86FD, 0x00E3, 0x08E0, 0x0818, 0x0080, 0x0880, 0x0000
        .word   0x000E, 0x08E0, 0x0818, 0x0009
casilla_otro:
        .word   0x0039, 0x00E3, 0x000E, 0x000C, 0x4800, 0x0097
        .word   0x06FC, 0x3801, 0x0EFC, 0x4C70, (casilla_otro - casillas) / 2 + CASILLAS
        .word   0x0065

        .section .p00446a,"ax"          | IRAM 037C
        .word   0x4C00, 0x9FA0
        .section .p013f40,"ax"          | $9FA0
        .word   0xB800                  | A = 0 (también la mitad baja)
        .word   0x08E0, 0x7F02, 0x08E0, 0x0018, 0x000C, 0x003C  | búfer: 0 o 0x3000
        .rept   8
        .word   0x9002                  | 0 o 0x30
        .endr
        .word   0x8800, (SUELO-0x300000)/2
        .word   0x0013                  | X = A
        .word   0x00E3, 0x08E0, 0x0818, 0x000C
        .word   0xB800, 0x003C, 0x2800, 0x5AA7
        .word   0x4C50, CASILLAS        | bra nz
        .word   0x0031, 0x00E3, 0x08E0, 0x0818, 0x00C0, 0x08C0, 0x0000   | una vez por imagen: en la vista de cabina se pasa por
        .word   0x0031, 0x9801          | aquí dos veces (la pista y, encima, el coche)
        .word   0x00E3, 0x08E0, 0x0818, 0x000C
        .word   0x4800, 0x0097          | cargar y pintar
        .word   0x4C00, CASILLAS

| ---------------------------------------------------------------- código nuevo
        .section .nuevo,"ax"

        .macro COPIA largo, desde, orden, alta
        move.l  #0x93009400+((\largo&255)<<16)+(\largo>>8),(%a5)
        move.l  #0x95009600+(((\desde>>1)&255)<<16)+((\desde>>9)&255),(%a5)
        move.w  #0x977F,(%a5)
        move.w  #\orden,(%a5)
        move.w  #\alta,0xFFD8D6         | la última palabra de la orden, desde la RAM
        move.w  0xFFD8D6,(%a5)
        .endm
        .macro SI_NO_CARRERA adonde
        cmpi.l  #0x248AC,0xFF0002
        beq.s   77f
        cmpi.l  #0x2516A,0xFF0002
        bne.s   \adonde
77:
        .endm
        .macro SI_NO_MOTOR adonde       | ni carrera ni intro
        cmpi.l  #0x248AC,0xFF0002
        beq.s   77f
        cmpi.l  #0x2516A,0xFF0002
        beq.s   77f
        cmpi.l  #0x2550A,0xFF0002
        bne     \adonde
77:
        .endm
        .macro SOMBRA_EN reg, off
        lea     DRAM+\off,\reg
        SI_NO_MOTOR 1f
        lea     SOMBRA_A+\off,\reg
        tst.w   SEL
        beq.s   1f
        lea     SOMBRA_B+\off,\reg
1:      rts
        .endm
s_a1_40:  SOMBRA_EN %a1, 0x40
s_a2_00:  SOMBRA_EN %a2, 0x00
s_a3_80:  SOMBRA_EN %a3, 0x80
s_a3_00:  SOMBRA_EN %a3, 0x00
s_a4_80:  SOMBRA_EN %a4, 0x80
s_a1_2a:  SOMBRA_EN %a1, 0x2A
s_a1_2c0: SOMBRA_EN %a1, 0x2C0
s_d0_0a:
        move.w  DRAM+0x0A,%d0
        SI_NO_MOTOR 1f
        move.w  SOMBRA_A+0x0A,%d0
        tst.w   SEL
        beq.s   1f
        move.w  SOMBRA_B+0x0A,%d0
1:      rts

vista:  lea     DRAM+0x40,%a2
        lea     DRAM+0x80,%a3
        SI_NO_MOTOR 1f
        lea     SOMBRA_A+0x100,%a2      | a un sitio de la sombra que nadie lee
        lea     SOMBRA_A+0x80,%a3
1:      rts
vista_si:
        SI_NO_MOTOR 1f
        rts
1:      move.w  #1,0x30FE0E
        rts
vista_esp:
        SI_NO_MOTOR 1f
        rts
1:      move.w  #1,(%a3)
        rts
vista_no:
        SI_NO_MOTOR 1f
        rts
1:      move.w  #0,0x30ED40
        move.w  #0,0x30FE0E
        rts

inicio:
        move.w  #0x8700,FONDO
        move.l  #0x248AC,0xFF0002
        clr.w   LIBRE
arranca:
        move.w  #1,MODO
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        bsr     de_cero
        lea     celdas_nuevas,%a0
        bsr     celdas
        moveq   #-1,%d3
        bsr     prioridad
        move.w  #1,CARRERA
        move.w  #-1,P_JOB
        jsr     tel_ini
        nop
        nop
        nop
        move.w  #3,SUBIR
        clr.w   NUBES
        clr.w   MBUF
        clr.w   VS_B
        bsr     vaciar
        move.w  #1,PEDIDA
        movem.l (%sp)+,%d0-%d7/%a0-%a4
        rts

de_cero:
        clr.w   ESCRITO
        clr.w   CORTE
        bsr     copiar_sombras
        moveq   #0,%d7                  | y la memoria del SVP con lo de este paso, sin interpolar
        bsr     escribir
        clr.w   FASE
        clr.w   KF
        clr.w   CAMBIO
        clr.w   EDAD
        clr.w   BN
        clr.w   LN
        clr.w   ATRASO
        clr.w   AVISO
        rts

inicio_l:
        move.w  #0x8700,FONDO
        move.w  #1,LIBRE
        move.l  #0x2516A,0xFF0002
        bsr     arranca
        move.w  D90A,0x30FE08
        rts
inicio_i:
        clr.w   LIBRE
        move.w  #2,MODO
        move.l  #0x2550A,0xFF0002
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        move.w  0x30FE10,CTEL
        move.w  CTEL,CTEL0
        bsr     de_cero
        move.w  0xFFD088,%d0
        move.w  %d0,GUION0
        move.w  %d0,GUION1
        move.w  #-1,P_JOB
        move.w  #1,PEDIDA
        move.w  #2,CARRERA
        movem.l (%sp)+,%d0-%d7/%a0-%a4
        move.w  D90A,0x30FE08
        rts
intro_orden:
        cmpi.l  #0x2550A,0xFF0002
        beq.s   1f
        move.w  D90A,0x30FE08
        move.w  CTEL,0x30FE10
1:      rts

despacho:
        move.w  D8DE,%d0
        move.w  %d0,ESTADO
        cmpi.w  #12,%d0
        bne.s   1f
        eori.w  #1,SEL                  | el estado 3 escribe el paso nuevo en la otra sombra
        cmpi.w  #2,MODO
        bne.s   1f
        move.w  CTEL,CTEL0
        clr.w   CORTE
        move.w  GUION1,%d1
        cmp.w   GUION0,%d1
        beq.s   7f
        move.w  #1,CORTE
7:      move.w  %d1,GUION0
        move.w  0xFFD088,GUION1
1:      lea     0x248BE,%a1
        tst.w   LIBRE
        beq.s   6f
        lea     0x2517C,%a1
6:      cmpi.w  #2,MODO
        bne.s   7f
        lea     0x2551C,%a1
7:
        movea.l (%a1,%d0.w),%a1
        jsr     (%a1)
        cmpi.w  #12,ESTADO              | KF
        bne.s   2f
        clr.w   KF
        bra.s   3f
2:      cmpi.w  #20,ESTADO              | en pausa se queda la imagen que hay: ni avanza ni se cambia
        beq.s   3f
        cmpi.w  #3,KF
        bcc.s   3f
        addq.w  #1,KF
3:      SI_NO_MOTOR 8f
        tst.w   ATRASO
        bne.s   4f
        cmpi.w  #20,ESTADO
        beq   9f
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        .ifndef CLASICA
        tst.w   ESTADO                  | una vez por paso, tras el estado 0 (el más corto)
        bne.s   5f
        cmpi.w  #1,MODO
        bne.s   5f
        bsr     texto
        .endif
5:      bsr     trabajo
        movem.l (%sp)+,%d0-%d7/%a0-%a4
        tst.w   ATRASO
        beq   9f
4:      subq.w  #1,ATRASO
        bra     despacho
8:      cmpi.w  #1,MODO
        bne.s   9f
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        move    %sr,-(%sp)
        move    #0x2700,%sr
        move.l  #0x40020010,0xC00004    | el fondo, en su sitio
        move.w  #0,0xC00000
        moveq   #0,%d0                  | y sus filas vacías, vacías
        jsr     filas
        move    (%sp)+,%sr
        move.w  #0,SUELO
        move.w  #0,SUELO+0x60
        lea     celdas_vr,%a0
        bsr     celdas
        moveq   #0,%d3
        bsr     prioridad
        movem.l (%sp)+,%d0-%d7/%a0-%a4
9:      rts

celdas:
        move    %sr,-(%sp)
        move    #0x2700,%sr
        moveq   #3,%d1
1:      move.l  (%a0)+,0xC00004
        move.w  (%a0)+,%d2
        moveq   #18,%d0
2:      move.w  %d2,0xC00000
        addq.w  #2,%d2
        dbra    %d0,2b
        dbra    %d1,1b
        move    (%sp)+,%sr
        rts
        .macro CELDAS uno, dos
        .long   0x440A0003
        .word   \uno
        .long   0x444A0003
        .word   \uno+1
        .long   0x4A8A0003
        .word   \dos
        .long   0x4ACA0003
        .word   \dos+1
        .endm
celdas_nuevas: CELDAS 0x8000+T_A, 0x8396
celdas_vr:     CELDAS 0x397, 0x397

prioridad:
        lea     0xC00004,%a2
        lea     0xC00000,%a3
        lea     tramos_celdas,%a0
        andi.w  #0x8000,%d3
        moveq   #(tramos_fin-tramos_celdas)/8-1,%d5
1:      move    %sr,-(%sp)
        move    #0x2700,%sr
        move.l  (%a0)+,(%a2)
        move.w  (%a0)+,%d0
        or.w    %d3,%d0
        move.w  (%a0)+,%d6
2:      move.w  %d0,(%a3)
        addq.w  #2,%d0
        dbra    %d6,2b
        move    (%sp)+,%sr
        dbra    %d5,1b
        rts
        .macro TRAMO fila, y, col, tesela, cuantas
        .long   (0x4000+((0xC000+(\fila)*64+(\col)*2)&0x3FFF))*0x10000+3
        .word   \tesela, \cuantas-1
        .endm
        .macro CELDAS_IMAGEN fila0, base
        .irp    y, 0,1,2,3,4,5,6,7,8,9,10,11,12,13
        TRAMO   \fila0+\y, \y, 0, \base+(\y/2)*64+(\y&1), 16
        TRAMO   \fila0+\y, \y, 16, \base+(\y/2)*64+(\y&1)+32, 16
        .endr
        .irp    y, 14,15
        TRAMO   \fila0+\y, \y, 0, \base+448+(\y&1), 5
        TRAMO   \fila0+\y, \y, 24, 0x3BD+(\y&1), 8
        .endr
        .irp    y, 16,17,18,19,20,21,22,23
        TRAMO   \fila0+\y, \y, 0, 0x3BD-496+(\y/2)*64+(\y&1), 16
        TRAMO   \fila0+\y, \y, 16, 0x3BD-496+(\y/2)*64+(\y&1)+32, 16
        .endr
        .endm
        .section .p1fef00,"ax"          | (.nuevo está lleno)
tramos_celdas:
        CELDAS_IMAGEN 2, 0x001
        CELDAS_IMAGEN 28, 0x1CC
tramos_fin:
s_a1_00:  SOMBRA_EN %a1, 0x00
s_a2_02:  SOMBRA_EN %a2, 0x02
s_a2_2a:  SOMBRA_EN %a2, 0x2A
cam_a1_40:
        cmpi.w  #1,MODO
        bne.s   2f
        move.w  %d0,-(%sp)
        tst.w   0xFFD0C0
        sne     %d0
        ext.w   %d0
        clr.w   CORTE
        cmp.w   PLANO,%d0
        beq.s   1f
        move.w  #1,CORTE
        move.w  %d0,PLANO
1:      move.w  (%sp)+,%d0
2:      jmp     s_a1_40
mando6:
        btst    #15,%d0
        beq.s   1f
        cmpa.w  #0xFFFFD8CC,%a0
        bne.s   2f
        bset    #0,0xFFD87C
        bra.s   1f
2:      bset    #1,0xFFD87C
1:      cmpa.w  #0xFFFFD8CC,%a0
        bne.s   3f
        jsr     tel_mando
3:      move.b  (%a0),%d2
        move.w  %d0,%d1
        eor.b   %d0,%d2
        rts
leer_vram:
        moveq   #15,%d3
1:      move.l  %d2,(%a5)
        move.w  (%a6),%d0
        move.l  %d2,(%a5)
        cmp.w   (%a6),%d0
        dbeq    %d3,1b
        rts
encender:
        movem.l %d0-%d2/%a0,-(%sp)
        bset    #6,0xFFD8D5
        move.w  0xFFD8D4,%d0
        lea     0xC00009,%a0
        move.b  #0x86,%d1
        moveq   #60,%d2
1:      cmp.b   (%a0),%d1
        dbhi    %d2,1b
        moveq   #60,%d2
2:      cmp.b   (%a0),%d1
        dbls    %d2,2b
        move.w  %d0,-5(%a0)
        movem.l (%sp)+,%d0-%d2/%a0
        rts
        .section .nuevo,"ax"

        .macro LISTA teselas, desde, tesela
        .word   0x9300+((\teselas*16+1)&255), 0x9400+((\teselas*16+1)>>8)
        .word   0x9500+(((\desde+2)>>1)&255), 0x9600+(((\desde+2)>>9)&255), 0x9700+((\desde+2)>>17)
        .word   0x4000+((\tesela*32)&0x3FFF), 0x80+((\tesela*32)>>14)
        .word   0x4000+((\tesela*32)&0x3FFF), (\tesela*32)>>14
        .long   \desde
        .endm
a_1:    LISTA   136, 0x300000, 0x001
        LISTA   132, 0x301100, 0x089
a_2:    LISTA   132, 0x302180, 0x10D
        LISTA   58, 0x303200, 0x191
a_2b:   LISTA   38, 0x303940, T_A
a_3:    LISTA   136, 0x303E00, 0x3BD
        LISTA   136, 0x304F00, 0x445
b_1:    LISTA   136, 0x306000, 0x1CC
        LISTA   132, 0x307100, 0x254
b_2:    LISTA   132, 0x308180, 0x2D8
        LISTA   96, 0x309200, 0x35C
b_3:    LISTA   136, 0x309E00, 0x3BD
        LISTA   136, 0x30AF00, 0x445

copiar:
        move.w  #0x8134,(%a5)
        move.l  (%a1)+,(%a5)
        move.l  (%a1)+,(%a5)
        move.w  (%a1)+,(%a5)
        move.w  (%a1)+,(%a5)
        move.w  #0x0A,0xA15006
        move.w  (%a1)+,0xFFFFD8D6.w
        move.w  0xFFFFD8D6.w,(%a5)
        move.w  #0,0xA15006
        move.w  0xFFFFD8D4.w,(%a5)
        move.l  (%a1)+,(%a5)
        movea.l (%a1)+,%a1
        move.l  (%a1),(%a6)
        rts

horario:
        lea     reparto_c,%a1
        cmpi.w  #2,MODO
        bne.s   1f
        lea     reparto_i,%a1
1:      bclr    #1,AVISO+1
        clr.w   P_SCROLL
        cmpi.w  #20,ESTADO
        bne.s   2f
        move.w  #0x0C,P_JOB
        rts
2:      move.w  FASE,%d0
        beq     fase0
        cmpi.w  #1,%d0
        beq     fase1
        move.w  2(%a1),LN
        move.w  #8,P_JOB
        clr.w   FASE
        tst.b   D86C
        bne.s   1f
        move.w  #0xD1,P_SCROLL
        move.l  20(%a1),P_DACC
        rts
1:      move.w  #1,P_SCROLL
        move.l  24(%a1),P_DACC
        rts

fase1:
        move.w  (%a1),LN
        move.w  #4,P_JOB
        move.w  #2,FASE
        move.l  12(%a1),P_DACC
        tst.b   D86C
        beq.s   1f
        move.l  16(%a1),P_DACC
1:      rts

fase0:
        tst.w   CAMBIO
        bne.s   1f
        move.w  #0x6000,LN              | la imagen anterior ya está copiada entera
        move.w  #0x0C,P_JOB
        bset    #1,AVISO+1
        rts
1:      move.w  #0,P_JOB
        move.w  #1,FASE
        move.l  4(%a1),P_DACC
        tst.b   D86C
        beq.s   2f
        move.l  8(%a1),P_DACC
2:      rts

reparto_c: .word 0x2180, 0x3E00
        .long   b_1, a_1, b_2, a_2, b_3, a_3
reparto_i: .word 310*32, 458*32
        .long   0x35A0C, 0x359CA, 0x35A22, 0x359E0, 0x35A38, 0x359F6

trabajo:
        tst.w   PEDIDA                  | (solo al arrancar)
        bne.s   2f
        tst.w   ESCRITO
        bne.s   2f
        cmpi.b  #UMBRAL_ESCRIBIR,D864
        bcs.s   9f
        tst.w   0x30FE06
        bne.s   2f
        move.w  KF,%d7
        addq.w  #1,%d7
        sub.w   EDAD,%d7
        bpl.s   3f
        moveq   #0,%d7
3:      bsr     escribir
        move.w  D90A,0x30FE08
        move.w  #1,ESCRITO
2:      cmpi.b  #UMBRAL_BORRAR,D864     | (con signo: de la línea 207 a la 215 es negativo)
        blt.s   9f
        move    #0x2700,%sr             | que no cambie el búfer mientras se elige qué borrar
        move.w  BN,%d2
        move.w  LN,%d3
        sub.w   %d2,%d3
        bls.s   4f
        bsr.s   borrar
        bra.s   trabajo
4:      move    #0x2300,%sr
        tst.w   PEDIDA                  | nada que borrar: esperar solo si falta escribir el traspaso
        bne.s   9f
        tst.w   ESCRITO
        bne.s   9f
        move.w  #100,%d0
5:      dbra    %d0,5b
        bra     trabajo
9:      rts

borrar:
        cmpi.w  #512,%d3
        bls.s   1f
        move.w  #512,%d3
1:      add.w   %d3,%d2
        move.w  %d2,BN
        lea     0x306000,%a0
        tst.b   D86C
        beq.s   2f
        lea     0x300000,%a0
2:      move    #0x2300,%sr
        adda.w  %d2,%a0                 | hacia atrás desde el final del bloque
        lsr.w   #6,%d3
        subq.w  #1,%d3
        moveq   #0,%d0
        moveq   #0,%d1
        moveq   #0,%d4
        moveq   #0,%d5
        moveq   #0,%d6
        moveq   #0,%d7
        suba.l  %a1,%a1
        suba.l  %a2,%a2
3:      movem.l %d0-%d1/%d4-%d7/%a1-%a2,-(%a0)
        movem.l %d0-%d1/%d4-%d7/%a1-%a2,-(%a0)
        dbra    %d3,3b
        rts

previo:
        cmpi.w  #20,ESTADO
        beq     9f
        jsr     tel_fotograma           | addq.w #1,EDAD
        tst.w   FASE
        bne     9f
        clr.w   CAMBIO
cambiar:
        tst.w   PEDIDA                  | la primera imagen: no hay ninguna terminada
        bne.s   1f
        tst.w   ESCRITO
        beq     9f
        tst.w   0x30FE02                | ¿ha terminado el SVP?
        beq     9f
        move.w  #0,0x30FE02
        clr.w   ESCRITO
1:      .irp    n, 0,4,8,12,16,20
        move.l  CIELO_SIG+\n,CIELO+\n
        .endr
        cmpi.w  #1,MODO
        bne     1f
        movem.l %d0-%d2/%a0-%a2,-(%sp)  | sus sprites de nubes, listos para copiar
        lea     nubes_tabla,%a0
        lea     CIELO+2,%a1
        lea     NUBES_SPR,%a2
        move.w  CIELO+22,%d1
        moveq   #N_NUBES-1,%d2
87:     move.w  (%a0)+,%d0
        sub.w   %d1,%d0                 | suben y bajan con el fondo
        tst.w   (%a1)
        bpl.s   88f
        moveq   #0,%d0
88:     move.w  %d0,(%a2)+
        move.l  (%a0)+,(%a2)+
        move.w  (%a1)+,(%a2)+
        dbra    %d2,87b
        movem.l (%sp)+,%d0-%d2/%a0-%a2
1:
        clr.w   PEDIDA
        jsr     tel_imagen              | clr.w EDAD
        move.w  #1,CAMBIO
        tst.b   D86C
        beq.s   3f
        clr.b   D86C
        move.w  #0,0x30FE04
        bra.s   4f
3:      move.b  #1,D86C
        move.w  #0x3000,0x30FE04
4:      move.l  %d0,-(%sp)
        move.w  #0x6000+127,%d0
        sub.w   BN,%d0
        lsr.w   #7,%d0
        addq.w  #1,%d0
        move.w  %d0,0x30FE06
        clr.w   BN
        clr.w   LN
        move.l  (%sp)+,%d0
9:      rts

cuenta:
        moveq   #0,%d0
        move.b  0xC00008,%d0
        move.w  %d0,FINDMA
        cmpi.w  #224,%d0
        bcs.s   1f
        moveq   #0,%d0
1:      addq.w  #1,%d0
        lsr.w   #3,%d0
        neg.w   %d0
        addi.w  #27,%d0
        move.b  %d0,D864
        rts

vertical:
        move.b  #27,D864
        SI_NO_MOTOR 1f
        cmpi.w  #2,MODO
        beq.s   2f
4:      cmpi.b  #0xE0,0xC00008
        bcs.s   5f
        cmpi.b  #0xEB,0xC00008
        bcs.s   4b
5:      move.w  FONDO,0xC00004
2:      move.l  %d0,-(%sp)
        bsr     cuenta
        move.w  FINDMA,FINDMA2
        move.l  (%sp)+,%d0
1:      rte

linea:
        SI_NO_MOTOR 6f
        tst.b   D864
        bpl.s   2f
        cmpi.b  #0x80,D864
        beq     dma_carrera
        rte
2:      cmpi.b  #2,D864
        bhi.s   3f
        cmpi.w  #2,MODO
        beq.s   7f
        move.w  #0x8700,0xC00004
        move.l  #0x40020010,0xC00004    | y bajo ella, las filas vacías 26 y 27 del plano B
        move.w  #8,0xC00000
7:      move.l  %d0,-(%sp)
        bsr     cuenta
        move.l  (%sp)+,%d0
        tst.b   D864
        beq.s   dma_carrera
        cmpi.b  #1,D864
        bne.s   1f
        move.b  #0x81,D864
1:      rte
3:      tst.w   AVISO
        bne     aviso
        rte
6:      clr.w   MARCA                   | sin tramos de más
        cmpi.w  #2,MODO
        beq.s   8f
        move.w  #0x8700,0xC00004
8:
        clr.w   CARRERA
        btst    #0,AVISO+1
        beq.s   7f
        bset    #6,0xFFD8D5
        move.w  0xFFD8D4,0xC00004
7:      clr.w   AVISO
        rte

dma_carrera:
        move.b  #27,D864
        move    #0x2700,%sr
        movem.l %d0-%d4/%a0-%a1/%a5-%a6,-(%sp)
        lea     0xC00004,%a5
        lea     0xC00000,%a6
        bclr    #6,0xFFD8D5             | pantalla apagada
        move.w  0xFFD8D4,(%a5)
        move.w  P_JOB,%d0
        bmi     2f
        move.w  %d0,D8E4
        move.l  P_DACC,DACC
        move.w  P_SCROLL,%d1
        beq     1f
        move.w  %d1,D8E0
1:      cmpi.w  #2,MODO
        beq     20f
        cmpi.w  #0x0C,%d0
        beq     11f
        movea.l P_DACC,%a1
        bsr     copiar
        move.w  FONDO,(%a5)
        cmpi.w  #4,%d0
        bne.s   1f
        jsr     paleta
1:
        movea.l P_DACC,%a1
        lea     22(%a1),%a1             | la otra mitad
        bsr     copiar
        movea.l P_DACC,%a1
        cmpa.l  #a_2,%a1
        bne.s   1f
        lea     44(%a1),%a1             | y el tercer trozo, que va a otro sitio
        bsr     copiar
1:
        cmpi.w  #4,%d0
        beq     11f
        tst.w   %d0
        beq     12f
        bra     13f
11:
        cmpi.w  #20,ESTADO
        bne.s   14f
        jsr     paleta
14:     tst.b   0xFFD865
        beq     22f
        cmpi.w  #2,MODO
        beq     21f
        bsr     marcador
        bra     4f
22:     cmpi.w  #1,MODO
        bne     4f
        bsr     franjas
        bra     4f
21:     jsr     0x259B2
        bra     4f
20:     cmpi.w  #0x0C,%d0               | intro: el trozo de una vez
        beq     11b
        cmpi.w  #4,%d0
        bne.s   1f
        jsr     trozo_partido
        bra     11b
1:      movea.l P_DACC,%a1
        bsr     copiar
        tst.w   %d0
        beq     4f
        move.l  #0x40000010,(%a5)       | cambio de imagen, con el fondo donde mira la cámara
        move.w  D8E0,(%a6)
        move.l  #0x6C020003,(%a5)
        move.w  CIELO,(%a6)
        bra     4f
12:     bra     4f
13:     move.l  #0x40000010,(%a5)       | trozo 3: además, el cambio de imagen ($258A4) y su cielo
        move.w  D8E0,(%a6)
        lea     CIELO,%a1
        move.l  #0x6C020003,(%a5)
        move.w  (%a1)+,(%a6)
        move.w  CIELO+22,VS_B
        cmpi.w  #0x0101,0xFF8002        | las nubes, solo con el marcador normal
        bne     4f
        move.w  #2,NUBES
        bra     4f
2:      tst.b   0xFFD865
        beq     4f
        jsr     0xFF0018
4:      cmpi.w  #1,MODO
        bne.s   1f
        move.l  #0x40020010,(%a5)       | en cada fotograma: `linea` lo quita para la franja de abajo
        move.w  VS_B,(%a6)
1:      tst.b   0xFFD865
        bne     5f
        cmpi.w  #3,ATRASO
        bcc     5f
        addq.w  #1,ATRASO
5:      clr.b   0xFFD865
        moveq   #0,%d0
        move.b  0xC00008,%d0
        move.w  %d0,LINEA_ON
        cmpi.w  #2,MODO
        beq     6f
        subq.w  #1,%d0
        cmpi.w  #100,%d0                | encender_fija espera a la 9
        bcs     7f
        bset    #0,AVISO+1
        bra     8f
6:      cmpi.w  #100,%d0
        bcs     7f
        bset    #0,AVISO+1
        bra     8f
7:      jsr     encender_fija
8:      jsr     nubes_sat
        bsr     previo
        bsr     horario
        movem.l (%sp)+,%d0-%d4/%a0-%a1/%a5-%a6
        rte

marcador:
        move.w  0xFFD8D4,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        tst.w   SUBIR
        beq     1f
        subq.w  #1,SUBIR
        bne     10f
        COPIA   0x80, 0xFF8500, 0x7400, 0x83
        move.l  #0x20800003,%d2         | celda 0 de la fila 2 del plano B
        jsr     leer_vram
        movea.w %d0,%a0
        move.w  %d0,%d1
        lsr.w   #8,%d1
        lsr.w   #1,%d1
        andi.w  #0x30,%d1               | su paleta
        andi.l  #0x7FF,%d0
        lsl.l   #7,%d0
        lsr.w   #2,%d0
        swap    %d0
        move.l  %d0,%d2
        jsr     leer_vram
        andi.w  #15,%d0
        or.w    %d1,%d0
        ori.w   #0x8700,%d0
        move.w  %d0,FONDO
        move.w  %a0,%d0
        jsr     filas
        .ifndef CLASICA
        lea     salpicadero,%a1
        move.l  #0x6C400003,(%a5)
        .rept   16
        move.l  (%a1)+,(%a6)
        .endr
        .endif
        bra     2f
10:     lea     l_letra,%a1
        cmpi.w  #2,SUBIR
        beq.s   10f
        lea     l_nubes,%a1
10:
        bsr     copiar
        move.w  %d4,(%a5)
        bra     2f
1:
        .ifdef CLASICA
        move.l  0xFFDAD8,%d0
        cmp.l   AGUJA_V,%d0
        bne     3f
        .endif
        jsr     tiempo_vuelta
        bne     3f
5:      move.w  MAPA,%d0
        beq     2f
        subq.w  #1,MAPA
        tst.w   MBUF                    | (ya señala a la siguiente)
        beq.s   1f
        subq.w  #2,%d0
        beq.s   0f
        bcs.s   7f
        COPIA   0xB0, 0xFF8600, 0x7500, 0x83
        bra     2f
0:      COPIA   0xB0, 0xFF8760, 0x7660, 0x83
        bra     2f
7:
        .ifdef CLASICA
        COPIA   0x60, 0xFF88C0, 0x77C0, 0x83    | 4 teselas menos: detrás va la mitad de abajo de Expert
        .else
        COPIA   0xA0, 0xFF88C0, 0x77C0, 0x83
        .endif
        bra     2f
1:      subq.w  #2,%d0
        .ifdef CLASICA
        beq.s   0f
        bcs.s   2f
        COPIA   0x100, 0xFF8600, 0x7000, 0x83
        bra     2f
0:      cmpi.w  #2,0xFFD8FC
        bne.s   2f
        COPIA   0xC0, 0xFF8800, 0x7880, 0x83
        .else
        beq.s   0f
        bcs.s   7f
        COPIA   0xB0, 0xFF8600, 0x54E0, 0x83
        bra     2f
0:      COPIA   0xB0, 0xFF8760, 0x5640, 0x83
        bra.s   2f
7:      COPIA   0x80, 0xFF88C0, 0x57A0, 0x83
        .endif
2:
3:      cmpi.w  #0x0101,0xFF8002
        beq     0f
        clr.w   NUBES
        lea     0xFF8004,%a1            | con prioridad: la imagen ahora la tiene
        moveq   #63,%d0
10:     bset    #7,(%a1)
        addq.l  #8,%a1
        dbra    %d0,10b
        COPIA   0x100, 0xFF8000, 0x7200, 0x83
        move.w  0xFFD8D4,(%a5)
        bra     4f
0:
        .ifdef CLASICA
        jsr     marcador_c
        .else
        .irp    n, 31,32,33,34,35,36,37,38           | los de los avisos no traen prioridad; los del mapa, sí
        bset    #7,0xFF8004+8*\n
        .endr
        COPIA   0x24, 0xFF80F8, 0x72F8, 0x83    | con el marcador: avisos y tu punto (31-39) y el mapa (55-58)
        COPIA   0x10, 0xFF81B8, 0x73B8, 0x83
        move.w  0xFFD8D4,(%a5)
        move.l  #0x73D20003,(%a5)       | tamaño y enlace del sprite 58, el último
        move.w  0xFF81D2,%d0
        tst.w   NUBES
        beq.s   1f
        addq.w  #1,%d0
1:      move.w  %d0,(%a6)
        tst.w   NUBES
        bne     4f                      | (el 0 ya enlaza con las nubes, y la última con el 31)
        jsr     sprite0
        .endif
4:
franjas:
        jsr     marcha_spr
        .ifdef CLASICA
        rts
        .else
        cmpi.w  #4,D8E4
        bne.s   9f
        tst.b   D86C
        beq.s   6f
        bclr    #0,NUEVA+1
        beq.s   9f
        move.l  #0x40400003,(%a5)       | plano A, fila 1 (encima de la imagen A)…
        lea     FRANJA2,%a1
        bsr.s   5f
        move.l  #0x46800003,(%a5)       | … y fila 26 (debajo)
        bra.s   7f
6:      bclr    #1,NUEVA+1
        beq.s   9f
        move.l  #0x46C00003,(%a5)       | filas 27 y 52: la imagen B
        lea     FRANJA2,%a1
        bsr.s   5f
        move.l  #0x4D000003,(%a5)
7:      lea     FRANJA,%a1
5:      .rept   16
        move.l  (%a1)+,(%a6)
        .endr
9:      rts
        .endif

mapa:
        SI_NO_CARRERA 1f
        addq.l  #4,%sp                  | vuelve a quien pidió dibujarlo
        rts
1:      lea     0xFFFF8600,%a1
        lea     0xFFFFAC00,%a2
        rts
        .macro MAPA_QUE                 | A2, la ficha del mapa de este circuito (mapa.py)
        move.w  0xFFFFD8FC.w,%d5
        btst    #7,0xFFFFFDC8.w
        beq.s   88f
        addq.w  #3,%d5
88:     lsl.w   #5,%d5
        lea     mapas,%a2
        adda.w  %d5,%a2
        .endm
rumbo:  SI_NO_CARRERA 1f
        MAPA_QUE
        move.w  (%a2),%d0
1:      move.w  %d0,0xFFFFA008.w
        mulu.w  #72,%d0
        rts
mapa_spr_l:                             | Free Run entra por aquí: sin rivales, A1 es el sprite 40
        SI_NO_CARRERA 1f
        lea     15*8(%a1),%a1
        bra.s   mapa_spr
1:      moveq   #8,%d0
2:      move.l  (%a0)+,(%a1)+
        move.l  (%a0)+,(%a1)+
        add.w   %d1,-2(%a1)
        add.w   %d2,-8(%a1)
        tst.b   -5(%a1)
        beq.s   3f
        subi.b  #15,-5(%a1)
3:      dbra    %d0,2b
        rts
mapa_spr:
        SI_NO_CARRERA 1f
        bra.s   2f
1:      bra     4f
2:
        movem.l %d0-%d7/%a0-%a6,-(%sp)
        MAPA_QUE
        move.w  2(%a2),%d3
        sub.w   %d1,%d3
        move.w  4(%a2),%d4
        sub.w   %d2,%d4
        lea     -16*8(%a1),%a3
        move.w  #0x100,%d0
        add.w   %d4,%d0
        move.w  %d0,(%a3)
        move.w  #0x148,%d0
        btst    #7,0xFFFFFDC8.w         | (circuito en espejo)
        beq.s   1f
        addi.w  #32,%d0
1:      add.w   %d3,%d0
        move.w  %d0,6(%a3)
        move.b  #55,3(%a3)
        movem.w 6(%a2),%d5-%d6          | los cuatro sprites
        cmpi.w  #3,MAPA_V
        beq.s   1f
        moveq   #0,%d6
1:      lea     20(%a2),%a4
        move.w  %d6,(%a1)+
        move.w  (%a4)+,(%a1)+
        move.w  #0x87A8,(%a1)+
        move.w  %d5,(%a1)+
        move.w  %d6,(%a1)+
        move.w  (%a4)+,(%a1)+
        move.w  #0x87B8,(%a1)+
        addi.w  #32,%d5
        move.w  %d5,(%a1)+
        addi.w  #32,%d6
        move.w  %d6,(%a1)+
        move.w  (%a4)+,(%a1)+
        move.w  #0x8000+T_MAPA,(%a1)+
        subi.w  #32,%d5
        move.w  %d5,(%a1)+
        move.w  %d6,(%a1)+
        move.w  (%a4)+,(%a1)+
        move.w  (%a4)+,(%a1)+
        addi.w  #32,%d5
        move.w  %d5,(%a1)+
        tst.w   MAPA                    | la mitad anterior aún no se ha copiado
        bne     9f
        cmpi.w  #3,MAPA_V
        beq.s   1f
        addq.w  #1,MAPA_V
1:      sub.w   6(%a2),%d3              | de sprite a punto del lienzo
        sub.w   8(%a2),%d4
        addq.w  #1,%d4                  | (la primera fila del punto está vacía)
        movea.l 16(%a2),%a0
        move.w  10(%a2),%d7             | ancho
        moveq   #4,%d6                  | alto, en teselas
        tst.w   MBUF
        beq.s   1f
        move.w  %d7,%d0
        lsl.w   #7,%d0
        adda.w  %d0,%a0
        move.w  12(%a2),%d6
        subi.w  #32,%d4
1:      eori.w  #1,MBUF
        lea     0xFFFF8600,%a1
        move.w  %d7,%d0
        mulu.w  %d6,%d0
        subq.w  #1,%d0
1:      .rept   8
        move.l  (%a0)+,(%a1)+
        .endr
        dbra    %d0,1b
        tst.w   LIBRE                   | sin rivales
        bne     8f
        lsl.w   #3,%d6                  | alto, en puntos
        move.w  %d6,%d5
        lsl.w   #2,%d5                  | bytes por columna
        lsl.w   #3,%d7
        subq.w  #6,%d7                  | última x en la que cabe un punto
        lea     16*8(%a3),%a3
        moveq   #14,%d2
1:      subq.l  #8,%a3
        move.w  6(%a3),%d0
        add.w   %d3,%d0
        cmp.w   %d7,%d0
        bhi.s   7f
        lea     puntos,%a0
        move.w  4(%a3),%d1              | color (patrón 0x7A4-0x7A7): 640 bytes cada uno
        andi.w  #3,%d1
        mulu.w  #640,%d1
        adda.l  %d1,%a0
        moveq   #7,%d1                  | desplazamiento: 80 cada uno
        and.w   %d0,%d1
        lsl.w   #4,%d1
        adda.w  %d1,%a0
        add.w   %d1,%d1
        add.w   %d1,%d1
        adda.w  %d1,%a0
        lsr.w   #3,%d0                  | columna
        mulu.w  %d5,%d0
        lea     0xFFFF8600,%a1
        adda.w  %d0,%a1
        move.w  (%a3),%d1
        add.w   %d4,%d1
        moveq   #4,%d0                  | cinco filas
2:      cmp.w   %d6,%d1                 | las de fuera de esta mitad, no
        bcc.s   3f
        move.w  %d1,-(%sp)
        add.w   %d1,%d1
        add.w   %d1,%d1
        lea     0(%a1,%d1.w),%a4
        lea     0(%a4,%d5.w),%a5
        move.l  (%a0)+,%d1
        and.l   %d1,(%a4)
        move.l  (%a0)+,%d1
        or.l    %d1,(%a4)
        move.l  (%a0)+,%d1
        and.l   %d1,(%a5)
        move.l  (%a0)+,%d1
        or.l    %d1,(%a5)
        move.w  (%sp)+,%d1
        addq.w  #1,%d1
        dbra    %d0,2b
        bra.s   7f
3:      lea     16(%a0),%a0
        addq.w  #1,%d1
        dbra    %d0,2b
7:      dbra    %d2,1b
8:      move.w  #3,MAPA
9:      movem.l (%sp)+,%d0-%d7/%a0-%a6
        rts
4:      moveq   #8,%d0
2:      move.l  (%a0)+,(%a1)+
        move.l  (%a0)+,(%a1)+
        add.w   %d1,-2(%a1)
        add.w   %d2,-8(%a1)
        dbra    %d0,2b
        rts

texto:
        clr.w   NUEVA
        cmpi.w  #0x0101,0xFF8002
        beq.s   2f
vaciar: lea     FRANJA,%a0
        moveq   #0,%d1
        tst.w   SUBIR                   | sin sus patrones aún: en negro
        bne.s   3f
        move.l  #PANEL<<16+PANEL,%d1
3:      moveq   #15,%d0
1:      move.l  %d1,(%a0)+
        dbra    %d0,1b
        moveq   #15,%d0
1:      clr.l   (%a0)+
        dbra    %d0,1b
        tst.w   %d1
        beq.s   3f
        move.w  #CUADROS,FRANJA
        move.w  #CUADROS,FRANJA+31*2
3:
        move.w  #3,NUEVA
        rts
2:      lea     FRANJA,%a0
        moveq   #31,%d0
        lea     plantilla,%a1
        tst.w   LIBRE
        beq.s   3f
        lea     plantilla_l,%a1
3:      move.l  (%a1)+,(%a0)+
        dbra    %d0,3b
        moveq   #0,%d0
        move.w  0xFF9080,%d0
        subi.w  #6000,%d0
        bcs.s   7f
        lsr.w   #8,%d0
        cmpi.w  #44,%d0
        bls.s   5f
        moveq   #44,%d0
5:      lea     FRANJA2+4*2,%a2
        moveq   #0,%d1                  | celda (2 luces)
6:      tst.w   %d0
        ble.s   7f
        move.w  #LETRA+27,%d2           | dos encendidas
        cmpi.w  #2,%d0
        bcc.s   8f
        subq.w  #1,%d2                  | una
8:      cmpi.w  #17,%d1                 | zona roja
        bcs.s   9f
        addq.w  #2,%d2
9:      move.w  %d2,(%a2)+
        addq.w  #1,%d1
        subq.w  #2,%d0
        bra.s   6b
7:      tst.b   0xFFD30F                | marcha: AT o el número
        beq.s   9f
        move.w  0xFF907C,%d0
        addi.w  #MARCHAS,%d0
        move.w  %d0,FRANJA2+30*2
9:      lea     0x356AA,%a1             | número → BCD, con A donde no va nada
        tst.w   LIBRE
        beq.s   3f
        move.w  0xFF902A,%d2            | Free Run: vuelta en la que vas y cuántas son ($2BC50)
        addq.w  #1,%d2
        moveq   #0,%d1
        move.b  0xFFD310,%d1
        cmp.w   %d1,%d2
        bls.s   2f
        move.w  %d1,%d2
2:      lea     FRANJA+4*2,%a2
        bsr     vueltas
        lea     FRANJA+7*2,%a2
        move.w  %d1,%d2
        bsr     vueltas
        bra.s   4f
3:      moveq   #0,%d0
        move.b  0xFFD30C,%d0            | puesto
        lea     FRANJA+3*2,%a2
        bsr     numero
        move.w  0xFFD054,%d0            | tiempo que queda
        bpl.s   5f
        moveq   #0,%d0
5:      lea     FRANJA+12*2,%a2
        bsr     numero
4:      moveq   #0,%d2
        move.b  0xFFD866,%d2            | vuelta: minutos…
        lea     FRANJA+17*2,%a2
        bsr     cifra
        moveq   #0,%d0
        move.b  0xFFD867,%d0            | … segundos y centésimas (cuentan desde $C4)
        subi.w  #0xC4,%d0
        lea     0x355B8,%a1
        lea     FRANJA+19*2,%a2
        bsr.s   numero
        moveq   #0,%d0
        move.b  0xFFD868,%d0
        subi.w  #0xC4,%d0
        lea     0x35632,%a1
        lea     FRANJA+22*2,%a2
        bsr.s   numero
        lea     0x356AA,%a1
        move.w  0xFF9004,%d0            | velocidad
        add.w   %d0,%d0
        move.w  (%a1,%d0.w),%d1
        move.w  %d1,%d2
        lsr.w   #8,%d2
        lea     FRANJA+25*2,%a2
        bsr.s   cifra
        bsr.s   dos
        move.w  #3,NUEVA
        rts
vueltas:                                | d2 (hasta 99), alineado a la derecha en (a2)
        add.w   %d2,%d2
        move.w  (%a1,%d2.w),%d2
        move.w  %d2,-(%sp)
        lsr.w   #4,%d2
        subq.l  #2,%a2
        bsr     cifra
        move.w  (%sp)+,%d2
        bra     cifra
numero: add.w   %d0,%d0
        move.w  (%a1,%d0.w),%d1
dos:    move.w  %d1,%d2
        lsr.w   #4,%d2
        bsr.s   cifra
        move.w  %d1,%d2
cifra:  andi.w  #15,%d2
        cmpi.w  #10,%d2
        bcs.s   1f
        move.w  #PANEL,(%a2)+
        rts
1:      addi.w  #LETRA,%d2
        move.w  %d2,(%a2)+
        rts

        .balign 4
plantilla:
        .word   CUADROS, LETRA+13, LETRA+14, PANEL, PANEL, LETRA+10, LETRA+1, LETRA+6, PANEL, LETRA+15, LETRA+16, LETRA+17, PANEL, PANEL, PANEL, LETRA+18, LETRA+19, PANEL, LETRA+11, PANEL, PANEL, LETRA+12, PANEL, PANEL, PANEL, PANEL, PANEL, PANEL, LETRA+20, LETRA+21, LETRA+22, CUADROS
        .word   0, LETRA+23, LETRA+24, 0
        .rept   22
        .word   LETRA+25
        .endr
        .word   0, LETRA+30, LETRA+31, 0, LETRA+32, 0

plantilla_l:                            | Free Run: LAP n / n, TIME de la vuelta y velocidad
        .word   CUADROS, LETRA+18, LETRA+19, PANEL, PANEL, LETRA+10, PANEL, PANEL, PANEL, PANEL, PANEL, PANEL, PANEL, LETRA+15, LETRA+16, LETRA+17, PANEL, PANEL, LETRA+11, PANEL, PANEL, LETRA+12, PANEL, PANEL, PANEL, PANEL, PANEL, PANEL, LETRA+20, LETRA+21, LETRA+22, CUADROS
        .word   0, LETRA+23, LETRA+24, 0
        .rept   22
        .word   LETRA+25
        .endr
        .word   0, LETRA+30, LETRA+31, 0, LETRA+32, 0
salpicadero:                            | PANEL y CUADROS
        .long   0x66666666, 0x88888888, 0x88888888, 0x88888888, 0x88888888, 0x88888888, 0x88888888, 0x88888888
        .long   0x66666666, 0x55115511, 0x55115511, 0x11551155, 0x11551155, 0x55115511, 0x55115511, 0x11551155

aviso:                                  | linea, con algo pendiente
        btst    #0,AVISO+1
        beq.s   4f
        cmpi.b  #7,0xC00008
        bcs.s   4f
        cmpi.b  #100,0xC00008
        bcc.s   4f
        cmpi.w  #2,MODO                 | en la intro, en la 15
        bne.s   1f
        cmpi.b  #15,0xC00008
        bcs.s   4f
1:      bclr    #0,AVISO+1
        jsr     encender_fija
4:      btst    #2,AVISO+1
        beq.s   7f
        cmpi.b  #20,0xC00008
        bcs.s   7f
        cmpi.b  #100,0xC00008
        bcc.s   7f
        bclr    #2,AVISO+1
        jsr     fondo_negro
7:      btst    #1,AVISO+1
        beq.s   6f
        movem.l %d0/%a1,-(%sp)
        bsr     cambiar
        tst.w   CAMBIO
        beq.s   5f
        bsr     horario
5:      movem.l (%sp)+,%d0/%a1
6:      rte

        .section .p01e200,"ax"          | (.nuevo está lleno)
dma_vr:
        move.b  #27,0xFFFFD864.w
        tst.w   CARRERA
        bpl.s   2f
        jmp     dma_dos
2:
        tst.b   0xFFFFD865.w
        beq.s   1f
        move    #0x2700,%sr
        bclr    #6,0xFFFFD8D5.w
        move.w  0xFFFFD8D4.w,(%a5)
        movem.l %d0/%d4/%a1,-(%sp)
        jsr     0xFF0018
        tst.w   PAL_PEND
        beq.s   3f
        cmpi.b  #0xC0,0xC00008
        bcs.s   3f
        cmpi.b  #0xF3,0xC00008
        bcc.s   3f
        jsr     paleta
3:      move.b  #0,0xFFFFD865.w
        bset    #6,0xFFFFD8D5.w
        move.w  0xFFFFD8D4.w,(%a5)
        movem.l (%sp)+,%d0/%d4/%a1
        move    #0x2300,%sr
1:      rte

        .section .p1f6f20,"ax"
marchas:
        .long   0x00000000, 0x00000000, 0x00000000, 0x00040000, 0x00440000, 0x00040000, 0x00040000, 0x00444000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00444000, 0x00004000, 0x00444000, 0x00400000, 0x00444000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00444000, 0x00004000, 0x00044000, 0x00004000, 0x00444000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00404000, 0x00404000, 0x00444000, 0x00004000, 0x00004000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00444000, 0x00400000, 0x00444000, 0x00004000, 0x00444000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00444000, 0x00400000, 0x00444000, 0x00404000, 0x00444000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00444000, 0x00004000, 0x00004000, 0x00040000, 0x00040000
letra:
        .long   0x66666666, 0x88444888, 0x84484488, 0x84484488, 0x84484488, 0x84484488, 0x84484488, 0x88444888
        .long   0x66666666, 0x88844888, 0x88444888, 0x88844888, 0x88844888, 0x88844888, 0x88844888, 0x88444488
        .long   0x66666666, 0x84444888, 0x88884488, 0x88884488, 0x88444888, 0x84488888, 0x84488888, 0x84444488
        .long   0x66666666, 0x84444888, 0x88884488, 0x88884488, 0x88444888, 0x88884488, 0x88884488, 0x84444888
        .long   0x66666666, 0x88844488, 0x88484488, 0x84484488, 0x84484488, 0x84444488, 0x88884488, 0x88884488
        .long   0x66666666, 0x84444488, 0x84488888, 0x84444888, 0x88884488, 0x88884488, 0x84484488, 0x88444888
        .long   0x66666666, 0x88444888, 0x84488888, 0x84444888, 0x84484488, 0x84484488, 0x84484488, 0x88444888
        .long   0x66666666, 0x84444488, 0x88884488, 0x88884488, 0x88844888, 0x88844888, 0x88448888, 0x88448888
        .long   0x66666666, 0x88444888, 0x84484488, 0x84484488, 0x88444888, 0x84484488, 0x84484488, 0x88444888
        .long   0x66666666, 0x88444888, 0x84484488, 0x84484488, 0x84484488, 0x88444488, 0x88884488, 0x88444888
        .long   0x66666666, 0x88888488, 0x88884488, 0x88884888, 0x88844888, 0x88848888, 0x88448888, 0x88488888
        .long   0x66666666, 0x88448888, 0x88448888, 0x88848888, 0x88488888, 0x88888888, 0x88888888, 0x88888888
        .long   0x66666666, 0x84484488, 0x84484488, 0x88488488, 0x84884888, 0x88888888, 0x88888888, 0x88888888
        .long   0x66BBBBBB, 0x88B99999, 0x88555955, 0x8B595959, 0x8B555959, 0x8B5AAA5A, 0xBA5AAA55, 0xBAAAAAAA
        .long   0xBBBBBBBB, 0x99999991, 0x59555918, 0x59599918, 0x59555918, 0x5AAA5188, 0x5A555188, 0xAAAAA188
        .long   0x66BBBBBB, 0x88B99999, 0x88B95559, 0x8B999599, 0x8B999599, 0x8BAAA5AA, 0xBAAAA5AA, 0xBAAAAAAA
        .long   0xBBBBBBBB, 0x99999999, 0x59599959, 0x59559559, 0x59595959, 0x5A5AAA5A, 0x5A5AAA5A, 0xAAAAAAAA
        .long   0xBBBBBBBB, 0x99999991, 0x55599918, 0x59999918, 0x55999918, 0x5AAAA188, 0x555AA188, 0xAAAAA188
        .long   0x66BBBBBB, 0x88B99999, 0x88599955, 0x8B599959, 0x8B599955, 0x8B5AAA5A, 0xBA555A5A, 0xBAAAAAAA
        .long   0xBBBBBBBB, 0x99999991, 0x59555918, 0x59595918, 0x59555918, 0x5A5AA188, 0x5A5AA188, 0xAAAAA188
        .long   0x66BBBBBB, 0x88B99999, 0x88B59595, 0x8B959595, 0x8B955995, 0x8BA5A5A5, 0xBAA5A5A5, 0xBAAAAAAA
        .long   0xBBBBBBBB, 0x99999999, 0x99959995, 0x59559995, 0x95959959, 0xAAA5A5AA, 0xAAA5A5AA, 0xAAAAAAAA
        .long   0xBBBBBBBB, 0x99999991, 0x95959918, 0x95959918, 0x95559918, 0xA5A5A188, 0xA5A5A188, 0xAAAAA188
        .long   0x00000000, 0x00000000, 0x00000000, 0x55505550, 0x50505050, 0x55005550, 0x50505000, 0x50505000
        .long   0x00000000, 0x00000000, 0x00000000, 0x50005000, 0x55055000, 0x50505000, 0x50005000, 0x50005000
        .long   0x00000000, 0x00000000, 0x00000000, 0x77707770, 0x77707770, 0x77707770, 0x77707770, 0x77707770
        .long   0x00000000, 0x00000000, 0x00000000, 0x44407770, 0x44407770, 0x44407770, 0x44407770, 0x44407770
        .long   0x00000000, 0x00000000, 0x00000000, 0x44404440, 0x44404440, 0x44404440, 0x44404440, 0x44404440
        .long   0x00000000, 0x00000000, 0x00000000, 0x99907770, 0x99907770, 0x99907770, 0x99907770, 0x99907770
        .long   0x00000000, 0x00000000, 0x00000000, 0x99909990, 0x99909990, 0x99909990, 0x99909990, 0x99909990
        .long   0x00000000, 0x00000000, 0x00000000, 0x55505550, 0x50005000, 0x50505500, 0x50505000, 0x55505550
        .long   0x00000000, 0x00000000, 0x00000000, 0x55505550, 0x50505050, 0x55505500, 0x50505050, 0x50505050
        .long   0x00000000, 0x00000000, 0x00000000, 0x44404440, 0x40400400, 0x44400400, 0x40400400, 0x40400400

        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000404, 0x00004434
        .long   0x00000004, 0x00400040, 0x00000404, 0x00404040, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00404040, 0x04044304, 0x34343440
        .long   0x04434343, 0x40343323, 0x04044343, 0x44443434, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x40404040, 0x00000000, 0x40404040, 0x43040404, 0x40404040
        .long   0x42323232, 0x23222323, 0x32434343, 0x34404040, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x40404040, 0x04040404, 0x44404434, 0x43433343, 0x34342323
        .long   0x32222222, 0x23232223, 0x43444343, 0x40404040, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x40000000, 0x00000000, 0x40404040, 0x43440400, 0x22232334
        .long   0x32324344, 0x23233434, 0x43040404, 0x40404444, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x30404000
        .long   0x00000000, 0x40400040, 0x04000000, 0x34404000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00004040
        .long   0x00040403, 0x00403433, 0x00040404, 0x00004040, 0x00000000, 0x00000040, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000040, 0x04040404, 0x34343434
        .long   0x43334343, 0x23233323, 0x43434343, 0x40004434, 0x00000404, 0x00000040, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000404, 0x40304434, 0x43444343, 0x34332222
        .long   0x43434343, 0x34343433, 0x32434343, 0x23232334, 0x04040000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000400, 0x00404440, 0x00000000, 0x30404040, 0x43433232, 0x22222222
        .long   0x42322222, 0x23222323, 0x43434304, 0x34404000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x04040000, 0x40404040, 0x00040004, 0x40343434, 0x32323343, 0x23343334
        .long   0x43440404, 0x34404040, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x04040000, 0x34344040, 0x43044404, 0x34404040
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x40000000, 0x00000000, 0x40000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000044, 0x00000000, 0x00000000
        .long   0x00000000, 0x00000000, 0x00000000, 0x40004034, 0x00040443, 0x30404434, 0x04000000, 0x00000000
        .long   0x00000000, 0x00404040, 0x04044400, 0x23243000, 0x44040000, 0x40000000, 0x00000000, 0x00000000
        .long   0x00000000, 0x40000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000

        .include "coches.s"
        .include "bolos.s"
        .include "logo.s"
        .include "choque.s"
        .include "mapa.s"
        .include "cartela.s"            | REMASTERED, en la cartela de la intro (cartela.py)

        .section .nuevo,"ax"
| sombras: a1 = la de SEL (último paso), a0 = la otra (paso anterior)
sombras:
        lea     SOMBRA_A,%a1
        lea     SOMBRA_B,%a0
        tst.w   SEL
        beq.s   1f
        exg     %a0,%a1
1:      rts

copiar_sombras:
        bsr     sombras
        lea     DRAM,%a2
        move.w  #0xDC0/4-1,%d0
1:      move.l  (%a2)+,%d1
        move.l  %d1,(%a0)+
        move.l  %d1,(%a1)+
        dbra    %d0,1b
        rts

        .macro DISC off
        move.w  \off(%a3),\off(%a2)
        .endm

        .macro INTERP off, kf
        move.w  \off(%a0),%d0
        move.w  \off(%a1),%d1
        sub.w   %d0,%d1
        move.w  %d1,%d2
        bpl.s   1f
        neg.w   %d2
1:      cmpi.w  #0x2000,%d2             | salto grande (recolocación): sin interpolar
        bcs.s   2f
        move.w  \off(%a3),\off(%a2)
        bra.s   3f
2:
        .if \kf == 1
        asr.w   #2,%d1
        .endif
        .if \kf == 2
        asr.w   #1,%d1
        .endif
        .if \kf == 3
        move.w  %d1,%d2
        asr.w   #2,%d2
        sub.w   %d2,%d1
        .endif
        add.w   %d1,%d0
        move.w  %d0,\off(%a2)
3:
        .endm

        .macro ANGULO off, kf, rueda=0
        move.w  \off(%a0),%d0
        move.w  \off(%a1),%d1
        sub.w   %d0,%d1
        lsl.w   #4,%d1
        .if \kf == 1
        asr.w   #6,%d1
        .endif
        .if \kf == 2
        asr.w   #5,%d1
        .endif
        .if \kf == 3
        asr.w   #4,%d1
        move.w  %d1,%d2
        asr.w   #2,%d2
        sub.w   %d2,%d1
        .endif
        add.w   %d1,%d0
        .if \rueda
        tst.w   CABINA
        beq.s   1f
        add.w   %d0,%d0
1:
        .endif
        move.w  %d0,\off(%a2)
        .endm

        .macro VARIANTE kf
        .irp off, 0x42,0x44,0x46,0x04,0x06
        INTERP \off, \kf
        .endr
        .irp off, 0x48,0x4A,0x4C,0x08,0x0A,0x0C
        ANGULO \off, \kf
        .endr
        .irp off, 0x8A,0xCA
        ANGULO \off, \kf, 1
        .endr
        .irp off, 0x88,0xC8,0x108,0x2A,0x2C,0x2E,0x30,0x32,0x34,0x36,0x38
        DISC \off
        .endr
        lea     0x2C0(%a0),%a0
        lea     0x2C0(%a1),%a1
        lea     0x2C0(%a2),%a2
        lea     0x2C0(%a3),%a3
        moveq   #14,%d6
4:      move.w  (%a0),%d0               | ¿visible en los dos pasos?
        cmp.w   (%a1),%d0
        bne     6f                      | aparece o desaparece: todo de un paso
        tst.w   %d0
        bne.s   5f
        move.w  #0,(%a2)                | invisible: solo los indicadores
        move.w  #0,0x40(%a2)
        move.w  #0,0x80(%a2)
        bra     7f
5:      .irp off, 2,4,6
        INTERP \off, \kf
        .endr
        .irp off, 8,0xA,0xC
        ANGULO \off, \kf
        .endr
        .irp off, 0,0x26,0x28,0x40,0x42,0x44,0x46,0x48,0x80,0x82,0x84,0x86,0x88
        DISC \off
        .endr
        bra.s   7f
6:      .irp off, 0,2,4,6,8,0xA,0xC,0x26,0x28,0x40,0x42,0x44,0x46,0x48,0x80,0x82,0x84,0x86,0x88
        DISC \off
        .endr
7:      lea     0xC0(%a0),%a0
        lea     0xC0(%a1),%a1
        lea     0xC0(%a2),%a2
        lea     0xC0(%a3),%a3
        dbra    %d6,4b
        rts
        .endm

escribir:
        cmpi.w  #2,MODO
        bne.s   3f
        move.w  CTEL,%d0                | la cartela de la intro
        move.w  %d0,%d1
        sub.w   CTEL0,%d1
        move.w  %d1,%d2
        addi.w  #32,%d2
        cmpi.w  #64,%d2
        bcc.s   2f                      | puesta de golpe: tal cual
        moveq   #4,%d2
        sub.w   %d7,%d2
        muls.w  %d2,%d1
        asr.w   #2,%d1
        sub.w   %d1,%d0
2:      move.w  %d0,0x30FE10
3:
        tst.w   CORTE                   | cambio de plano: la imagen es de un paso o del otro
        beq.s   1f
        lsr.w   #1,%d7
        beq.s   1f
        moveq   #4,%d7
1:      bsr     escribir_datos
        bsr     coches
        move.w  DRAM+0x0A,%d0
        move.w  HPREV,%d2
        move.w  %d0,HPREV
        sub.w   %d0,%d2
        lsl.w   #4,%d2
        asr.w   #4,%d2                  | lo girado, por el lado corto
        neg.w   %d0
        asr.w   #4,%d0
        btst    #7,0xFFFDC8
        beq.s   1f
        neg.w   %d0
        neg.w   %d2
1:      lea     CIELO_SIG,%a1
        move.w  %d0,(%a1)+
        move.w  %d2,%d1
        add.w   %d1,%d1
        addi.w  #VIENTO_1,%d1
        add.w   ACC1,%d1
        move.w  %d1,ACC1
        move.w  %d2,%d0
        asr.w   #1,%d0
        add.w   %d2,%d0
        addi.w  #VIENTO_2,%d0
        add.w   ACC2,%d0
        move.w  %d0,ACC2
        lsr.w   #4,%d1
        lsr.w   #4,%d0
        lea     nubes_x,%a0
        moveq   #N_ALTAS-1,%d2
        bsr     2f
        move.w  %d0,%d1
        moveq   #N_NUBES-N_ALTAS-1,%d2
        bsr     2f
        move.w  DRAM+0x08,%d0
        lsl.w   #4,%d0
        asr.w   #4,%d0
        muls.w  #118,%d0
        asr.l   #8,%d0
        asr.l   #2,%d0
        subq.w  #4,%d0                  | (un poco por encima: tapa las juntas)
        cmpi.w  #-7,%d0
        bge.s   4f
        moveq   #-7,%d0
4:      cmpi.w  #80,%d0
        ble.s   4f
        moveq   #80,%d0
4:      neg.w   %d0
        move.w  %d0,(%a1)
        lea     SUELO,%a1
        tst.b   D86C                    | el búfer en el que se va a pintar es el otro
        bne.s   4f
        lea     0x60(%a1),%a1
4:      move.w  #0,(%a1)
        moveq   #3,%d1
        and.w   0x30EC26,%d1
        subq.w  #1,%d1
        bne.s   9f                      | en Medium y Expert, abajo hay mar
        addi.w  #SUBE_SUELO-1,%d0
        move.w  DRAM+0x0C,%d1
        lsl.w   #4,%d1
        asr.w   #4,%d1
        muls.w  #242,%d1
        asr.l   #8,%d1
        asr.l   #2,%d1
        move.w  %d0,%d2
        add.w   %d1,%d0
        sub.w   %d1,%d2                 | y derecho
        bsr.s   8f
        exg     %d0,%d2
        bsr.s   8f
        move.w  %d0,%d1
        add.w   %d2,%d1
        cmpi.w  #-190,%d1
        ble.s   9f
        lea     2(%a1),%a2
        move.w  #COLOR_SUELO,(%a2)+
        move.w  #-128,(%a2)+
        move.w  %d2,(%a2)+
        move.w  #127,(%a2)+
        move.w  %d0,(%a2)+
        move.w  #127,(%a2)+
        move.w  #-95,(%a2)+
        move.w  #-128,(%a2)+
        move.w  #-95,(%a2)+
        move.w  #0x5AA7,(%a1)
9:      rts
8:      cmpi.w  #-95,%d0
        bge.s   7f
        moveq   #-95,%d0
7:      cmpi.w  #95,%d0
        ble.s   7f
        moveq   #95,%d0
7:      rts
2:      move.w  (%a0)+,%d3
        add.w   %d1,%d3
        andi.w  #511,%d3
        cmpi.w  #96,%d3
        bls.s   4f
        cmpi.w  #384,%d3
        bcs.s   3f
4:      ori.w   #0x8001,%d3
3:      move.w  %d3,(%a1)+
        dbra    %d2,2b
        rts

        .macro  NUBE y, tam, enlace, dibujo
        .word   \y+128, \tam+\enlace, 0x4000+T_NUBES+\dibujo
        .endm
nubes_tabla:
        .ifdef CLASICA
        NUBE    46, 0x0D00, 41, 0
        NUBE    46, 0x0D00, 42, 8
        NUBE    50, 0x0D00, 43, 0x808
        NUBE    50, 0x0D00, 44, 0x800
        NUBE    64, 0x0C00, 45, T_PEQUE
        NUBE    68, 0x0C00, 46, T_PEQUE
        NUBE    62, 0x0D00, 47, 0x808
        NUBE    62, 0x0D00, 48, 0x800
        NUBE    72, 0x0C00, 49, T_PEQUE
        NUBE    74, 0x0C00, 0, T_PEQUE
        .else
        NUBE    20, 0x0D00, 2, 0
        NUBE    20, 0x0D00, 3, 8
        NUBE    36, 0x0D00, 4, 16
        NUBE    36, 0x0D00, 5, 24
        NUBE    25, 0x0C00, 6, 32
        NUBE    50, 0x0C00, 7, 32
        NUBE    52, 0x0D00, 8, 16
        NUBE    52, 0x0D00, 9, 24
        NUBE    62, 0x0C00, 10, 32
        NUBE    70, 0x0C00, 0, 32
        .endif
nubes_x: .word  40, 72, 270, 302, 420, 30, 190, 222, 330, 460

escribir_datos:
        bsr     sombras
        lea     DRAM,%a2
        movea.l %a0,%a3
        cmpi.w  #2,%d7
        bcs.s   1f
        movea.l %a1,%a3
1:      clr.w   CABINA
        move.l  0x66(%a3),%d0
        lea     coches_jug,%a4
        moveq   #7,%d1
4:      cmp.w   (%a4)+,%d0
        beq.s   6f
        addq.l  #4,%a4
        dbra    %d1,4b
        bra.s   7f
6:      move.l  (%a4),%d0
        cmpi.w  #2,%d1                  | los dos últimos son los de la cabina
        bcc.s   7f
        move.w  #1,CABINA
7:      move.l  %d0,0x66(%a2)
        moveq   #3,%d1
        and.w   0x30EC26,%d1
        subq.w  #1,%d1
        cmpi.w  #2,%d1
        bls.s   5f
        moveq   #1,%d1
5:      add.w   %d1,%d1
        add.w   %d1,%d1
        lea     lejos(%pc),%a4
        moveq   #0x1F,%d2
        and.w   (%a4,%d1.w),%d2    | los tramos de más
        subq.w  #8,%d2
        move.w  0x0A(%a3),%d0
        asl.w   #4,%d0
        neg.w   %d0
        sub.w   0xFF901E,%d0
        addi.w  #0x2000,%d0
        rol.w   #2,%d0
        andi.w  #3,%d0
        beq.s   8f
        btst    #0,%d0
        beq.s   9f
        lsr.w   #1,%d2
        bra.s   9f
8:      moveq   #0,%d2
9:      move.w  0x2A(%a3),%d0
        sub.w   %d2,%d0
        move.w  0xFFD07A,%d2
        tst.w   %d0
        bpl.s   5f
        add.w   %d2,%d0
5:
        .set    k, 0
        .rept   TRAMOS
        move.w  %d0,LISTA+k
        .set    k, k+2
        addq.w  #1,%d0
        cmp.w   %d2,%d0
        blt.s   5f
        moveq   #0,%d0
5:
        .endr
        move.w  2(%a4,%d1.w),%d0
        cmpi.w  #1,MODO
        bne.s   5f
        cmpi.w  #3,0xFFD04A             | 0 cerca, 1 cabina, 2 detrás, 3 aérea
        bne.s   5f
        andi.w  #0xFFBF,%d0
5:      move.w  %d0,MARCA+2
        move.w  (%a4,%d1.w),MARCA
        add.w   %d7,%d7
        move.w  2f(%pc,%d7.w),%d7
        jmp     2f(%pc,%d7.w)
2:      .word   v0-2b, v1-2b, v2-2b, v3-2b, v4-2b
lejos:  LEJOS_TABLA
v4:     movea.l %a1,%a0                 | KF = 4: todo de SOMBRA
v0:     movea.l %a0,%a1                 | KF = 0: todo de PREVIA
        VARIANTE 2
v1:     VARIANTE 1
v2:     VARIANTE 2
v3:     VARIANTE 3

        .equ    BOLO, FRANJA
sega_ini:
        clr.w   BOLO
        moveq   #0,%d0
        move.w  %d0,0x30EE00            | coche, carretera y sombras, apagados
        move.w  %d0,0x30EE40
        move.w  %d0,0x30EE80
        jmp     0x203EC
bolos:  move.w  BOLO,%d0
        cmpi.w  #BOLOS_N,%d0
        bcc     9f
        addq.w  #1,BOLO
        move.w  %d0,-(%sp)
        beq     1f
        subq.w  #3,%d0                  | paleta: blanco, y cinco pasos hasta la de la escena
        bcs.s   3f
        cmpi.w  #5,%d0
        bcc.s   3f
        lsl.w   #5,%d0
        lea     bolos_pal,%a1
        adda.w  %d0,%a1
        lea     0xFFFF8480.w,%a2
        jsr     0x244FE
        move.w  0xFFFF8480.w,%d0
        move.w  %d0,%d1
        swap    %d1
        move.w  %d0,%d1
        moveq   #7,%d0
2:      move.l  %d1,(%a2)+
        dbra    %d0,2b
        bra.s   3f
1:      bsr     blanco
        move.w  #0x8000,0x30FE10
        move.l  #0x080F0000+0xBC80+(coche_sega-coches_ini)/2,0x30EE26
        move.l  #0x080F0000+0xBC80+(coche_pista-coches_ini)/2,0x30EE66
        move.l  #0x080F0000+0xBC80+(coche_huella-coches_ini)/2,0x30EEA6
3:      move.w  (%sp)+,%d0
        cmpi.w  #BOLOS_GOLPE-12,%d0
        bne.s   1f
        clr.l   0xFFFFD902.w
        clr.w   0xFFFFD908.w
        move.b  #0xFF,0xFFFFD87F.w
1:      cmpi.w  #BOLOS_GOLPE-11,%d0
        bne.s   2f
        move.w  %d0,-(%sp)
        move.b  #29,0xFFFFD86E.w
        jsr     0x21102
        move.l  #choque,0xFFFFDAD4.w
        move.w  (%sp)+,%d0
2:      mulu.w  #11*14,%d0
        lea     bolos_rec,%a2
        adda.l  %d0,%a2
        lea     0x30EC00,%a1
        moveq   #10,%d1
4:      move.l  (%a2)+,(%a1)
        move.l  (%a2)+,4(%a1)
        move.l  (%a2)+,8(%a1)
        move.w  (%a2)+,12(%a1)
        lea     0x40(%a1),%a1
        dbra    %d1,4b
        cmpi.w  #BOLOS_N,BOLO           | y otro destello
        bcs.s   5f
blanco: lea     0xFFFF8480.w,%a1
        moveq   #31,%d1
6:      move.l  #0x0EEE0EEE,(%a1)+
        dbra    %d1,6b
5:      rts
9:      move.b  #3,0xFFFFD086.w         | fuera (sin fundido: el logo del canal sale del blanco)
        rts
1:      cmpi.l  #0x2D56E,0xFF0002
        bne.s   espera
        tst.b   0xFFFFD86F.w
        beq.s   espera
        jsr     0x211BC
        cmpi.l  #choque_fin,0xFFFFDAD4.w
        bcs.s   4f
        cmpi.l  #choque_fin+120,0xFFFFDAD4.w
        bhi.s   4f
        jsr     0x21382                 | se acabó
4:
        move.w  #350,%d7                | cada 20 líneas
2:      tst.b   0xFFFFD865.w
        beq.s   9f
        dbra    %d7,2b
espera: tst.b   0xFFFFD865.w
        bne.s   1b
9:      rts
espera26:
        cmpi.b  #26,0xFFFFD864.w
        bhi.s   espera26
        cmpi.b  #22,0xFFFFD864.w
        bcs.s   espera26
        rts
        .section .p0ea800,"ax"          | (aparte: .nuevo está lleno)
tarde_sega:
        clr.w   0xFFFFD8DE.w
        jmp     0x2D7F2
tarde_otro:
        clr.w   0xFFFFD8DE.w
        jmp     0x338EE
logo_canal:
        move.w  #0x2700,%sr
        jsr     0x21382                 | si queda sonido, fuera
        bclr    #6,0xFFFFD8D5.w         | pantalla apagada: se ve el color de fondo
        move.w  0xFFFFD8D4.w,(%a5)
        clr.w   0xFFFFD90A.w
        moveq   #0,%d0
        move.l  %d0,0xFFFF8000.w        | ni sprites ni desplazamientos
        move.l  %d0,0xFFFF8004.w
        move.l  %d0,0xFFFFD8E0.w
        move.l  %d0,0xFFFFB5A0.w
        move.w  #0x10,0xFFFFD8E4.w
        move.l  #0x72000003,(%a5)
        move.l  %d0,(%a6)
        move.l  %d0,(%a6)
        move.l  #0x6C000003,(%a5)
        move.l  %d0,(%a6)
        move.l  #0x40000010,(%a5)
        move.l  %d0,(%a6)
        move.l  #0x40000000,(%a5)       | tesela 0, vacía, y las del logo detrás
        .rept   8
        move.l  %d0,(%a6)
        .endr
        lea     logo_teselas,%a1
        move.w  #LOGO_T*8-1,%d1
1:      move.l  (%a1)+,(%a6)
        dbra    %d1,1b
        move.l  #0x40000003,(%a5)       | planos A y B vacíos
        move.w  #0xBFF,%d1
1:      move.l  %d0,(%a6)
        dbra    %d1,1b
        move.l  #0x40000003,%d2         | la pantalla entera, 32 x 28
        lea     logo_mapa,%a1
        moveq   #27,%d3
2:      move.l  %d2,(%a5)
        moveq   #15,%d1
1:      move.l  (%a1)+,(%a6)
        dbra    %d1,1b
        addi.l  #0x400000,%d2
        dbra    %d3,2b
        bset    #6,0xFFFFD8D5.w
        move.w  0xFFFFD8D4.w,(%a5)
        lea     logo_pal,%a3
        bsr.s   hacia
        move.w  #110,%d6
3:      jsr     0x2457C                 | un fotograma
        move.w  %d6,-(%sp)
        jsr     0x20E54                 | y el mando
        move.w  (%sp)+,%d6
        btst    #7,0xFFFFD8CD.w         | START: fuera ya
        bne.s   4f
        dbra    %d6,3b
4:      lea     negro,%a3
        bsr.s   hacia
        jsr     borde
        lea     0xFFFF8480.w,%a1
        move.l  #0xC0000000,(%a5)       | hace caso a START
        moveq   #31,%d1
        moveq   #0,%d0
1:      move.l  %d0,(%a1)+
        move.l  %d0,(%a6)
        dbra    %d1,1b
        move.l  #0x2534A,0xFF0002
        rts
hacia:  moveq   #7,%d6
1:      moveq   #2,%d5
2:      jsr     0x2457C
        dbra    %d5,2b
        lea     0xFFFF8480.w,%a1
        movea.l %a3,%a2
        jsr     borde
        move.l  #0xC0000000,(%a5)
        moveq   #15,%d5
3:      move.w  (%a1),%d0
        move.w  (%a2)+,%d1
        .irp    n, 0x00E,0x0E0,0xE00
        move.w  %d0,%d2
        move.w  %d1,%d3
        andi.w  #\n,%d2
        andi.w  #\n,%d3
        cmp.w   %d3,%d2
        beq.s   5f
        bcs.s   4f
        subi.w  #\n & 0x222,%d0
        bra.s   5f
4:      addi.w  #\n & 0x222,%d0
5:
        .endr
        move.w  %d0,(%a1)+
        move.w  %d0,(%a6)
        dbra    %d5,3b
        dbra    %d6,1b
        rts
negro:  .fill   16, 2, 0
paleta_sega:                            | la de $1D3320 y, del 10 al 12, rojo, granate y amarillo
        .word   0, 0xE80, 0, 0x222, 0x444, 0x666, 0x888, 0xAAA, 0xCCC, 0xEEE, 0x22E, 0x008, 0x0CE, 0, 0, 0
        .fill   48, 2, 0

        .section .nuevo,"ax"
        .equ    VOL_Y, 170
        .equ    VOL_Z, 128
        .equ    CERCA, 500              | a menos de esto (en x y en z), detallado
        .macro  MODELO reg, nombre
        move.l  #0x080F0000+0xBC80+(coche_\nombre-coches_ini)/2,\reg
        .endm
coches: lea     DRAM,%a2
        move.w  CABINA,0x30FE0E
        move.w  #0,0x30ED40
        tst.w   CABINA
        beq     8f
        move.w  #-24,0x82(%a2)
        move.w  #24,0xC2(%a2)
        MODELO  0xA6(%a2), del_ci
        MODELO  0xE6(%a2), del_cd
        move.w  0x8A(%a2),%d0           | ángulo de las ruedas, hasta ±480
        lsl.w   #4,%d0
        asr.w   #4,%d0
        move.w  %d0,%d2
        bpl.s   2f
        neg.w   %d0
2:      lsr.w   #2,%d0
        andi.w  #0xFFFC,%d0
        cmpi.w  #31*4,%d0
        bls.s   2f
        moveq   #31*4,%d0
2:      lea     giro_volante,%a1
        move.w  (%a1,%d0.w),%d1
        move.w  2(%a1,%d0.w),%d0
        tst.w   %d2
        bmi.s   2f
        neg.w   %d1
2:      lea     0x10E(%a2),%a1
        move.w  %d0,(%a1)+
        move.w  %d1,(%a1)+
        clr.l   (%a1)+
        neg.w   %d1
        move.w  %d1,(%a1)+
        move.w  %d0,(%a1)+
        clr.w   (%a1)+
        move.w  #-VOL_Y*4,(%a1)+        | VOL_Y por debajo del ojo…
        clr.l   (%a1)+
        move.w  #4096,(%a1)+
        move.w  #VOL_Z*4,(%a1)+         | … y VOL_Z por delante
        MODELO  0x126(%a2), volante
        move.w  #1,0x100(%a2)
        bra.s   3f
8:      cmpi.w  #1,MODO
        bne.s   2f
        move.w  #-20,0x82(%a2)          | ($B5534)
        move.w  #20,0xC2(%a2)
        clr.w   0x102(%a2)
        move.w  #8,0x104(%a2)
        move.w  #-80,0x106(%a2)
2:      MODELO  0xA6(%a2), del_i
        MODELO  0xE6(%a2), del_d
        MODELO  0x126(%a2), tras
3:      move.w  0x42(%a2),%d4
        move.w  0x46(%a2),%d5
        lea     0x2C0(%a2),%a2
        lea     0xFF91C4,%a0
        lea     0xBC42C,%a1
        lea     coches_riv,%a3
        moveq   #2,%d3                  | detallados, como mucho
        moveq   #14,%d6
4:      tst.w   (%a2)
        beq     9f
        move.w  2(%a0),%d2              | equipo x 16
        cmpi.w  #1,(%a0)
        beq.s   5f
        move.l  4(%a1,%d2.w),0x26(%a2)
        move.w  #0,0x40(%a2)            | sin ruedas aparte
        move.w  #0,0x80(%a2)
        bra.s   9f
5:      move.w  2(%a2),%d0
        sub.w   %d4,%d0
        bpl.s   6f
        neg.w   %d0
6:      move.w  6(%a2),%d1
        sub.w   %d5,%d1
        bpl.s   7f
        neg.w   %d1
7:      or.w    %d1,%d0                 | (criba barata; la cuenta exacta, detrás)
        cmpi.w  #1024,%d0
        bcc.s   8f
        cmpi.w  #CERCA,%d1
        bcc.s   8f
        move.w  2(%a2),%d0
        sub.w   %d4,%d0
        addi.w  #CERCA,%d0
        cmpi.w  #2*CERCA,%d0
        bcc.s   8f
        subq.w  #1,%d3
        bmi.s   8f
        lsr.w   #2,%d2
        move.l  (%a3,%d2.w),0x26(%a2)
        MODELO  0x66(%a2), del_riv
        MODELO  0xA6(%a2), tras
        bra.s   9f
8:      move.l  (%a1,%d2.w),0x26(%a2)
        move.l  #0x080875CE,0x66(%a2)
        move.l  #0x0808766B,0xA6(%a2)
9:      lea     0xC0(%a2),%a2
        lea     0x100(%a0),%a0
        dbra    %d6,4b
        rts
        .macro  JUG viejo, nombre
        .word   \viejo
        .long   0x080F0000+0xBC80+(coche_\nombre-coches_ini)/2
        .endm
        .macro  DOS p, ini, nombre
        .long   0x080F0000+\p+(coche_\nombre-\ini)/2
        .endm
        .macro  TABLA_DOS p, ini, c, cab_g, cab
        DOS     \p, \ini, \c\()_g2
        DOS     \p, \ini, \c\()_g2_v
        DOS     \p, \ini, \c\()_g1
        DOS     \p, \ini, \c\()_g1_v
        DOS     \p, \ini, \c
        DOS     \p, \ini, \c\()_v
        .long   \cab_g
        DOS     \p, \ini, \c\()_g2_v
        .long   \cab_g
        DOS     \p, \ini, \c\()_g1_v
        .long   \cab
        DOS     \p, \ini, \c\()_v
        .endm
        .pushsection .p022950,"ax"
        TABLA_DOS 0, coches2_ini, roj, 0x080865CC, 0x080866DE
        TABLA_DOS 0, coches2_ini, azu, 0x080855F1, 0x08085700
        .popsection
        .balign 2
coches_jug:
        JUG     0x4CE5, jug
        JUG     0x4F47, jug_v
        JUG     0x43AB, jug_g1
        JUG     0x460D, jug_g1_v
        JUG     0x4855, jug_g2
        JUG     0x4AAA, jug_g2_v
        JUG     0x4179, cab             | vista de cabina: entero y sin medio alerón
        JUG     0x406A, cab_g
giro_volante:                           | seno y coseno: de 0 a 52 grados
        .word   0, 4096
        .word   119, 4094
        .word   238, 4089
        .word   357, 4080
        .word   476, 4068
        .word   594, 4053
        .word   711, 4034
        .word   828, 4011
        .word   945, 3986
        .word   1060, 3956
        .word   1175, 3924
        .word   1288, 3888
        .word   1401, 3849
        .word   1512, 3807
        .word   1622, 3761
        .word   1731, 3712
        .word   1838, 3660
        .word   1944, 3605
        .word   2048, 3547
        .word   2150, 3486
        .word   2251, 3422
        .word   2349, 3355
        .word   2446, 3285
        .word   2540, 3213
        .word   2633, 3138
        .word   2723, 3060
        .word   2811, 2979
        .word   2896, 2896
        .word   2979, 2811
        .word   3060, 2723
        .word   3138, 2633
        .word   3213, 2540
coches_riv:
        .irp    n, 0,1,2,3
        .long   0x080F0000+0xBC80+(coche_riv\n-coches_ini)/2
        .endr

trozo2_y_0c:
        cmpi.l  #0x30416,0xFF0002       | menú de modos: además, lo del trabajo 0x10
        bne.s   1f
        jmp     trozo_menu
1:      jmp     0x258E2
        .include "telemetria.s"
        .include "paleta.s"
        .include "dos.s"
