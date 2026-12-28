| Virtua Racing Remastered (LudoAnálisis Crucial). Licencia MIT. Pantalla de datos, mando de 6 botones y coches de la repetición. Lo incluye veinte.s.

        .equ    T_N, TEL
        .equ    T_FOT, TEL+16           | fotogramas de todas ellas (largo)
        .equ    T_IMG, TEL+20           | imágenes (largo)
        .equ    T_SVP, TEL+24           | fotogramas de retraso esperando al SVP…
        .equ    T_CPU, TEL+26           | … y al 68000
        .equ    T_VF, TEL+28            | tramo en curso: fotogramas e imágenes
        .equ    T_VI, TEL+30
        .equ    T_PF, TEL+32
        .equ    T_PI, TEL+34
        .equ    T_PV, TEL+36
        .equ    T_ABC, TEL+38           | lecturas seguidas del mando con START, en pausa
        .equ    T_LINEA, TEL+0xF4
| 2 jugadores:
        .equ    T_ED, TEL+0x28          | fotogramas de la imagen en curso
        .equ    T_OV, TEL+0x2A
        .equ    T_CHIP, TEL+0x2C
        .equ    T_C, TEL+0x2E           | … y cuántas imágenes van con menos de 3, 3, 4, 5 y más
        .equ    T_LIN, TEL+0x38
        .section .p0eaa40,"ax"
rep_orden:
        tst.w   0x30FE0E                | vista de cabina: como estaba
        bne.s   9f
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        move.w  MODO,-(%sp)
        move.w  #1,MODO                 | (`coches` coloca las ruedas como en carrera)
        clr.w   CABINA
        move.l  DRAM+0x66,%d0
        lea     coches_jug,%a4
        moveq   #5,%d1                  | los dos últimos son los de la cabina
1:      cmp.w   (%a4)+,%d0
        beq.s   2f
        addq.l  #4,%a4
        dbra    %d1,1b
        bra.s   3f
2:      move.l  (%a4),DRAM+0x66
3:      jsr     coches
        move.w  (%sp)+,MODO
        movem.l (%sp)+,%d0-%d7/%a0-%a4
9:      move.w  D90A,0x30FE08
        rts
fondo_negro:
        movem.l %d1-%d2/%a0,-(%sp)
        lea     0xC00009,%a0
3:      cmpi.b  #25,-1(%a0)
        bcs.s   3b
        move.b  #0x86,%d1
        moveq   #60,%d2
1:      cmp.b   (%a0),%d1
        dbhi    %d2,1b
        moveq   #60,%d2
2:      cmp.b   (%a0),%d1
        dbls    %d2,2b
        move.w  #0x8700,-5(%a0)
        movem.l (%sp)+,%d1-%d2/%a0
        rts
filas:  movem.l %d1/%a5-%a6,-(%sp)
        lea     0xC00004,%a5
        lea     0xC00000,%a6
        move.l  #0x60000003,(%a5)
        moveq   #63,%d1
1:      move.w  %d0,(%a6)
        dbra    %d1,1b
        move.l  #0x6E000003,(%a5)
        move.w  #255,%d1
1:      move.w  %d0,(%a6)
        dbra    %d1,1b
        movem.l (%sp)+,%d1/%a5-%a6
        rts
encender_fija:
        cmpi.w  #2,MODO
        bne.s   3f
4:      cmpi.b  #16,0xC00008
        bcs.s   4b
        bra.s   2f
3:      cmpi.w  #1,MODO
        bne.s   2f
1:      cmpi.b  #8,0xC00008
        bcs.s   1b
2:      jmp     encender
        .balign 2
        .ifdef CLASICA
l_letra: LISTA  16, 0x1F7420, T_NUBES
l_nubes: LISTA  4, 0x1F7820, T_NUBES+T_PEQUE
        .else
l_letra: LISTA  40, 0x1F6F20, 0x738
l_nubes: LISTA  36, 0x1F7420, 0x4CE
        .endif
| nubes_sat: sus sprites, con la imagen que acaba de cambiar
nubes_sat:
        cmpi.w  #1,MODO
        bne     9f
        bset    #2,AVISO+1              | y el fondo, a negro en la línea 23
        cmpi.w  #2,NUBES
        bne.s   9f
        move.w  #1,NUBES
        jsr     sprite0
        move.w  0xFFD8D4,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        COPIA   0x28, NUBES_SPR, 0x7200+8*PRI_NUBE, 0x83
        move.w  0xFFD8D4,(%a5)
9:      rts
        .equ LEJOS_DOS, 900
        .equ DOS_MOD, TEL+0x70
dos_orden:
        movem.l %d0-%d3/%a0-%a2,-(%sp)
        lea     0x30EC40,%a0
        lea     DOS_MOD,%a1
        move.l  #0x080FFA00+(coche_lej_azu-coches3_ini)/2,%d3
        moveq   #1,%d2
1:      lea     0x280(%a0),%a2
        move.w  2(%a2),%d0
        sub.w   2(%a0),%d0
        bpl.s   2f
        neg.w   %d0
2:      move.w  6(%a2),%d1
        sub.w   6(%a0),%d1
        bpl.s   2f
        neg.w   %d1
2:      cmp.w   %d0,%d1
        bcc.s   2f
        move.w  %d0,%d1                 | la mayor de las dos
2:      cmp.l   0x26(%a2),%d3
        beq.s   3f
        moveq   #1,%d0
        cmpi.w  #LEJOS_DOS+50,%d1       | está el entero: ¿se ha alejado?
        bcs.s   4f
        move.l  0x26(%a2),(%a1)
        move.l  %d3,0x26(%a2)
        moveq   #0,%d0
        bra.s   4f
3:      cmpi.w  #LEJOS_DOS,%d1
        bcc.s   5f
        move.l  (%a1),0x26(%a2)
        moveq   #1,%d0
4:      move.w  %d0,0x40(%a2)
        move.w  %d0,0x80(%a2)
        move.w  %d0,0xC0(%a2)
5:      lea     0x500(%a0),%a0
        addq.l  #4,%a1
        move.l  #0x080FFA00+(coche_lej_roj-coches3_ini)/2,%d3
        dbra    %d2,1b
        movem.l (%sp)+,%d0-%d3/%a0-%a2
        move.w  D90A,0x30FE08
        rts
        .pushsection .p01e200,"ax"          | (.nuevo está lleno)
        .equ MARCHA_V, TEL+0x7C         | marcha enseñada + 1 (0: ninguna) y copias que faltan
marcha_spr:
        cmpi.w  #4,D8E4
        bne     9f
        cmpi.w  #0x0101,0xFF8002
        bne     9f
        .ifndef CLASICA
        tst.b   0xFFD30F
        beq     9f
        .endif
        move.w  0xFF907C,%d0
        addq.w  #1,%d0
        cmp.b   MARCHA_V,%d0
        beq.s   1f
        move.b  %d0,MARCHA_V
        move.b  #3,MARCHA_V+1
1:      tst.b   MARCHA_V+1
        beq.s   9f
        subq.b  #1,MARCHA_V+1
        move.w  0xFFD8D4,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        COPIA   0x60, 0xFF8B40, 0x63A0, 0x82
        move.w  0xFFD8D4,(%a5)
9:      rts
| sprite0: la marcha, o nada en automático. Lo ponen los dos sitios que rehacen la tabla
sprite0:
        .ifdef CLASICA
        rts
marcador_c:
        lea     0xFF8004,%a1
        .set    n, 0
        .rept   39
        bset    #7,n(%a1)
        .set    n, n+8
        .endr
        COPIA   0xA0, 0xFF8000, 0x7200, 0x83
        COPIA   0x10, 0xFF81B8, 0x73B8, 0x83
        move.w  0xFFD8D4,(%a5)
        move.l  #0x73D20003,(%a5)       | tamaño y enlace del sprite 58, el último
        move.w  0xFF81D2,%d0
        tst.w   NUBES
        beq.s   1f
        addi.w  #PRI_NUBE,%d0
1:      move.w  %d0,(%a6)
        movea.l 0xFFDAD8,%a1
        cmpa.l  AGUJA_V,%a1
        beq.s   9f
        move.l  %a1,AGUJA_V
        move.w  %d4,(%a5)
        move.l  #0x93819401,(%a5)
        move.l  (%a1)+,(%a5)
        move.w  (%a1)+,(%a5)
        move.w  #0x5580,(%a5)
        move.w  #0x83,0xFFFFD8D6.w
        move.w  0xFFFFD8D6.w,(%a5)
        move.w  0xFFFFD8D4.w,(%a5)
        move.l  #0x55800003,(%a5)
        movea.l (%a1)+,%a1
        move.l  (%a1),(%a6)
9:      rts
        .endif
        move.l  #0x72000003,(%a5)
        tst.b   0xFFD30F
        beq.s   1f
        tst.b   MARCHA_V
        beq.s   1f
        move.l  #((188+128)<<16)+0x091F,(%a6)   | y, 3 x 2 teselas, y sigue en el 31
        move.l  #0xA51D0000+224+128,(%a6)
        rts
1:      move.l  #31,(%a6)
        rts
        .popsection
tel_ini:
        clr.w   MARCHA_V
        movem.l %d0/%a0,-(%sp)
        lea     TEL,%a0
        moveq   #17,%d0
1:      clr.l   (%a0)+
        dbra    %d0,1b
        clr.w   MAPA_V
        clr.w   MAPA
        movem.l (%sp)+,%d0/%a0
        rts
tel_fotograma:
        addq.w  #1,EDAD
        cmpi.w  #4,EDAD
        bcs.s   9f
        tst.w   PEDIDA
        bne.s   9f
        tst.w   0x30FE02
        bne.s   1f
        addq.w  #1,T_SVP
        rts
1:      addq.w  #1,T_CPU
9:      rts
tel_imagen:
        movem.l %d0-%d1/%a0,-(%sp)
        moveq   #0,%d0
        move.w  EDAD,%d0
        clr.w   EDAD
tel_img2:
        add.l   %d0,T_FOT
        addq.l  #1,T_IMG
        add.w   %d0,T_VF
        addq.w  #1,T_VI
        cmpi.w  #7,%d0
        bls.s   1f
        moveq   #7,%d0
1:      add.w   %d0,%d0
        lea     T_N,%a0
        addq.w  #1,0(%a0,%d0.w)
        cmpi.w  #300,T_VF
        bcs.s   9f
        move.w  T_PF,%d0                | ¿peor que el peor? VI/VF < PI/PF
        beq.s   2f
        mulu.w  T_VI,%d0
        move.w  T_VF,%d1
        mulu.w  T_PI,%d1
        cmp.l   %d1,%d0
        bcc.s   3f
2:      move.l  T_VF,T_PF
        move.w  0xFF902A,T_PV
3:      clr.l   T_VF
9:      movem.l (%sp)+,%d0-%d1/%a0
        rts
tel_dos:
        movem.l %d0-%d2/%a0,-(%sp)
        cmpi.w  #20,%d0
        bcc     9f                      | en pausa no se cuenta
        moveq   #0,%d1
        move.w  T_OV,%d1
        beq.s   1f
        sub.w   %d1,T_OV
        add.w   %d1,T_CPU
        add.w   %d1,T_ED
        tst.w   0x30FE02
        bne.s   1f
        add.w   %d1,T_CHIP
1:      addq.w  #1,T_ED
        cmpi.w  #16,%d0
        bne.s   2f
        addq.w  #1,T_SVP
        bra.s   4f
2:      moveq   #0,%d2
        move.b  0xC00008,%d2
        tst.w   %d1
        beq.s   3f
        cmpi.w  #215,%d2
        bcs.s   1f
        subq.w  #1,%d1
1:      mulu.w  #262,%d1
        add.l   %d1,%d2
3:      lea     T_LIN,%a0
        add.l   %d2,0(%a0,%d0.w)
        cmpi.w  #12,%d0
        bne.s   9f
4:      move.w  D8DE,%d1
        cmpi.w  #20,%d1
        bne.s   5f
        move.w  0xFFD924,%d1
5:      tst.w   %d1
        bne.s   9f
        moveq   #0,%d1
        move.w  T_CHIP,%d1
        clr.w   T_CHIP
        subq.w  #2,%d1
        bpl.s   6f
        moveq   #0,%d1
6:      cmpi.w  #4,%d1
        bls.s   7f
        moveq   #4,%d1
7:      add.w   %d1,%d1
        lea     T_C,%a0
        addq.w  #1,0(%a0,%d1.w)
        movem.l (%sp)+,%d0-%d2/%a0
        movem.l %d0-%d1/%a0,-(%sp)
        moveq   #0,%d0
        move.w  T_ED,%d0
        clr.w   T_ED
        bra     tel_img2                | (recupera los registros y vuelve)
9:      movem.l (%sp)+,%d0-%d2/%a0
        rts
        .equ    T_PESO, 2
tel_mando:                              | D0 = botones del mando 1
        cmpi.l  #0x24D2E,0xFF0002       | 2 jugadores: cualquiera de los dos mandos
        bne.s   2f
        .ifdef CLASICA
        bra.s   8f
        .endif
        tst.b   0xFFD8CE
        bmi.s   1f
        tst.b   %d0                     | START es el bit 7: vale con cualquier otro botón apretado
        bpl.s   8f
        bra.s   1f
2:      tst.b   %d0
        bpl.s   8f
        cmpi.w  #1,MODO                 | solo en nuestros bucles
        bne.s   8f
1:      addq.w  #1,T_ABC
        cmpi.w  #20,0xFFD8DE
        beq.s   3f
        addq.w  #T_PESO,T_ABC
3:
        cmpi.w  #180,T_ABC
        bcc     tel_pagina
        rts
8:      clr.w   T_ABC
        rts

        .macro  TLIN n, t               | empieza la línea n con un texto
        lea     88f(%pc),%a0
        move.w  #\n,%d0
        bsr     tel_linea
        bra.s   89f
88:     .asciz  "\t"
        .align  2
89:
        .endm
        .macro  TTX t
        lea     88f(%pc),%a0
        bsr     tel_cadena
        bra.s   89f
88:     .asciz  "\t"
        .align  2
89:
        .endm
        .macro  TW dir
        move.w  \dir,%d1
        bsr     tel_hex4
        .endm
        .macro  TFILA dir
        lea     \dir,%a0
        bsr     tel_cuatro
        .endm

tel_pagina:
        move.w  #0x2700,%sr
        lea     0xFFF000,%sp
        lea     0xC00004,%a5
        lea     0xC00000,%a6
        move.w  #0x100,0xA11100
        move.w  #0x100,0xA11200
        move.b  #0x9F,0xC00011
        move.b  #0xBF,0xC00011
        move.b  #0xDF,0xC00011
        move.b  #0xFF,0xC00011
        move.w  (%a5),%d7
        move.w  #0xFFFF,%d0
1:      move.w  (%a5),%d1
        btst    #1,%d1
        dbeq    %d0,1b
        lea     tel_regs(%pc),%a0
        moveq   #18,%d0
1:      move.w  (%a0)+,(%a5)
        dbra    %d0,1b
        move.l  #0x40000000,(%a5)       | VRAM a cero
        move.w  #0x3FFF,%d0
        moveq   #0,%d1
1:      move.l  %d1,(%a6)
        dbra    %d0,1b
        move.l  #0x40000010,(%a5)
        move.l  %d1,(%a6)
        move.l  #0xC0000000,(%a5)
        moveq   #31,%d0
1:      move.l  #0x02000EEE,(%a6)
        dbra    %d0,1b
        move.l  #0x40000000,(%a5)       | letras: 1 bit por punto -> color 1
        lea     tel_letras(%pc),%a0
        move.w  #59*8-1,%d2
2:      move.b  (%a0)+,%d1
        moveq   #7,%d3
        moveq   #0,%d0
3:      lsl.l   #4,%d0
        add.b   %d1,%d1
        bcc.s   4f
        addq.b  #1,%d0
4:      dbra    %d3,3b
        move.l  %d0,(%a6)
        dbra    %d2,2b

        .ifdef CLASICA
        TLIN    1,"VIRTUA RACING REMASTERED V1.0.0 CLASSIC"
        .else
        TLIN    1,"VIRTUA RACING REMASTERED V1.0.0"
        .endif
        TLIN    2,"TELEMETRIA: HAZ UNA FOTO Y MANDALA"
        TLIN    4,"MODO "
        cmpi.l  #0x24D2E,0xFF0002
        bne.s   3f
        TTX     "2 JUGADORES"
        bra.s   2f
3:      tst.w   LIBRE
        bne.s   1f
        TTX     "CARRERA"
        bra.s   2f
1:      TTX     "FREE RUN"
2:      TTX     "  CIRCUITO "
        moveq   #0,%d1
        move.w  0xFFD8FC,%d1
        addq.w  #1,%d1
        bsr     tel_dec
        TTX     "  VISTA "
        moveq   #0,%d1
        move.w  0xFFD04A,%d1
        bsr     tel_dec
        TLIN    5,"CONSOLA "
        move.b  0xA10001,%d1
        bsr     tel_hex2
        move.w  #600,%d6
        btst    #0,%d7
        bne.s   1f
        TTX     " 60 HZ"
        bra.s   2f
1:      TTX     " 50 HZ"
        move.w  #500,%d6
2:      btst    #0,0xFFD87C
        bne.s   1f
        TTX     "  MANDO DE 3 BOTONES"
        bra.s   2f
1:      TTX     "  MANDO DE 6 BOTONES"
2:      TLIN    7,"IMAGENES POR SEGUNDO  "
        move.l  T_IMG,%d1
        move.l  T_FOT,%d2
        bsr     tel_fps
        TLIN    8,"PEOR TRAMO DE 5 S     "
        moveq   #0,%d1
        move.w  T_PI,%d1
        moveq   #0,%d2
        move.w  T_PF,%d2
        bsr     tel_fps
        TTX     "  VUELTA "
        moveq   #0,%d1
        move.w  T_PV,%d1
        addq.w  #1,%d1
        bsr     tel_dec
        TLIN    9,"IMAGENES "
        move.l  T_IMG,%d1
        bsr     tel_dec
        TTX     "  FOTOGRAMAS "
        move.l  T_FOT,%d1
        bsr     tel_dec
        cmpi.l  #0x24D2E,0xFF0002
        bne     1f
        TLIN    11,"DURAN 4 (15 FPS)  "
        move.w  T_N+8,%d1
        bsr     tel_parte
        TLIN    12,"DURAN 5 (12 FPS)  "
        move.w  T_N+10,%d1
        bsr     tel_parte
        TLIN    13,"DURAN 6 (10 FPS)  "
        move.w  T_N+12,%d1
        bsr     tel_parte
        TLIN    14,"DURAN 7 O MAS     "
        move.w  T_N+14,%d1
        bsr     tel_parte
        TLIN    15,"CHIP "
        .irp    n, 0, 1, 2, 3, 4
        move.w  #\n,%d1
        addi.w  #18,%d1                 | cifras 2 a 6 (2: hasta 2; 6: 6 o más)
        bsr     tel_pon
        TTX     ":"
        moveq   #0,%d1
        move.w  T_C+2*\n,%d1
        bsr     tel_dec
        TTX     " "
        .endr
        TLIN    16,"CONSOLA, LINEAS "
        .irp    n, 0, 4, 8, 12
        move.l  T_LIN+\n,%d1
        move.l  T_IMG,%d2
        bsr     tel_media
        TTX     " "
        .endr
        bra     2f
1:      TLIN    11,"DURAN 3 (20 FPS)  "
        move.w  T_N+6,%d1
        bsr     tel_parte
        TLIN    12,"DURAN 4 (15 FPS)  "
        move.w  T_N+8,%d1
        bsr     tel_parte
        TLIN    13,"DURAN 5 (12 FPS)  "
        move.w  T_N+10,%d1
        bsr     tel_parte
        TLIN    14,"DURAN 6 (10 FPS)  "
        move.w  T_N+12,%d1
        bsr     tel_parte
        TLIN    15,"DURAN 7 O MAS     "
        move.w  T_N+14,%d1
        bsr     tel_parte
2:      TLIN    17,"ESPERAS AL CHIP SVP  "
        moveq   #0,%d1
        move.w  T_SVP,%d1
        bsr     tel_dec
        TLIN    18,"ESPERAS A LA CONSOLA "
        moveq   #0,%d1
        move.w  T_CPU,%d1
        bsr     tel_dec
        TLIN    20,"ROM "               | suma de toda la ROM, como la de la cabecera
        lea     0x200,%a0
        moveq   #0,%d1
        move.l  #(0x200000-0x200)/2,%d2
1:      add.w   (%a0)+,%d1
        subq.l  #1,%d2
        bne.s   1b
        move.w  %d1,%d3
        bsr     tel_hex4
        cmp.w   0x18E,%d3
        beq.s   2f
        TTX     " MAL"
        bra.s   3f
2:      TTX     " BIEN"
3:      TLIN    21,"MEM "               | memoria del SVP: palabra, byte par y byte impar
        lea     0x31FF00,%a1
        move.w  #0x1234,(%a1)
        nop
        TW      (%a1)
        TTX     " "
        move.b  #0x56,(%a1)
        nop
        TW      (%a1)
        TTX     " "
        move.b  #0x78,1(%a1)
        nop
        TW      (%a1)
        TLIN    22,"DMA "
        move.l  #0x11112222,(%a1)
        move.l  #0x33334444,4(%a1)
        move.l  #0x31FF00,%d2
        bsr     tel_dma
        TTX     " "
        move.l  #tel_muestra,%d2
        bsr     tel_dma
        TLIN    23,""
        TFILA   0xFF7000
        TLIN    24,""
        TFILA   0xFF7010
        TLIN    26,"PARA SALIR, PULSA RESET"
1:      bra.s   1b

tel_fps:
1:      cmpi.l  #0xFFFF,%d2             | que quepan en 16 bits
        bls.s   2f
        lsr.l   #1,%d1
        lsr.l   #1,%d2
        bra.s   1b
2:      tst.w   %d2
        beq.s   9f
        mulu.w  %d6,%d1
        divu.w  %d2,%d1
        andi.l  #0xFFFF,%d1
        divu.w  #10,%d1
        move.l  %d1,-(%sp)
        andi.l  #0xFFFF,%d1
        bsr     tel_dec
        moveq   #14,%d1                 | .
        bsr     tel_pon
        move.w  (%sp),%d1
        addq.l  #4,%sp
        addi.w  #16,%d1
        bra     tel_pon
9:      moveq   #13,%d1                 | -: aún no hay datos
        bra     tel_pon
| tel_media: D1 / D2, sin decimales
tel_media:
1:      cmpi.l  #0xFFFF,%d2
        bls.s   2f
        lsr.l   #1,%d1
        lsr.l   #1,%d2
        bra.s   1b
2:      tst.w   %d2
        beq.s   3f
        divu.w  %d2,%d1
        andi.l  #0xFFFF,%d1
        bra     tel_dec
3:      moveq   #13,%d1
        bra     tel_pon
| tel_parte: D1.w y su tanto por ciento de las imágenes
tel_parte:
        moveq   #0,%d3
        move.w  %d1,%d3
        moveq   #0,%d1
        move.w  %d3,%d1
        bsr     tel_dec
        TTX     "  "
        move.l  %d3,%d1
        mulu.w  #100,%d1
        move.l  T_IMG,%d2
        beq.s   9f
        cmpi.l  #0xFFFF,%d2
        bhi.s   9f
        divu.w  %d2,%d1
        andi.l  #0xFFFF,%d1
        bsr.s   tel_dec
        moveq   #5,%d1                  | %
        bra     tel_pon
9:      rts
| tel_dec: D1 en decimal, sin ceros delante (hasta 655359)
tel_dec:
        moveq   #0,%d0
        move.w  %d0,-(%sp)              | fin
1:      divu.w  #10,%d1
        swap    %d1
        move.w  %d1,%d0
        addi.w  #16,%d0
        move.w  %d0,-(%sp)
        clr.w   %d1
        swap    %d1
        tst.w   %d1
        bne.s   1b
2:      move.w  (%sp)+,%d1
        beq.s   3f
        bsr     tel_pon
        bra.s   2b
3:      rts

| tel_dma: D2 = origen (bytes); copia 4 palabras a $6000 y las escribe en la línea
tel_dma:    move.w  4(%sp),%d1              | (relleno)
        move.l  %d6,-(%sp)
        move.w  #0x8174,(%a5)
        lsr.l   #1,%d2
        move.w  #0x9304,(%a5)
        move.w  #0x9400,(%a5)
        move.w  #0x9500,%d1
        move.b  %d2,%d1
        move.w  %d1,(%a5)
        lsr.l   #8,%d2
        move.w  #0x9600,%d1
        move.b  %d2,%d1
        move.w  %d1,(%a5)
        lsr.l   #8,%d2
        andi.b  #0x7F,%d2
        move.w  #0x9700,%d1
        move.b  %d2,%d1
        move.w  %d1,(%a5)
        move.l  #0x60000081,TEL+0xF0
        move.w  TEL+0xF0,(%a5)
        move.w  TEL+0xF2,(%a5)
        move.w  #0xFFFF,%d0
1:      move.w  (%a5),%d1
        btst    #1,%d1
        dbeq    %d0,1b
        move.w  #0x8164,(%a5)
        move.l  #0x20000001,(%a5)       | leer $6000
        move.l  (%a6),%d3
        move.l  (%a6),%d4
        move.l  TEL+0xF4,(%a5)           | y volver a donde escribía la línea
        move.l  %d3,%d1
        bsr     tel_hex8
        move.l  %d4,%d1
        bsr     tel_hex8
        move.l  (%sp)+,%d6
        rts

tel_linea:  moveq   #0,%d1                  | celda (1, fila) del plano A en $C000
        move.w  %d0,%d1
        lsl.w   #7,%d1
        addq.w  #2,%d1
        ori.w   #0x4000,%d1
        swap    %d1
        move.w  #3,%d1
        move.l  %d1,TEL+0xF4
        move.l  %d1,(%a5)
tel_cadena: moveq   #0,%d1
        move.b  (%a0)+,%d1
        beq.s   1f
        subi.w  #32,%d1
        bsr.s   tel_pon
        bra.s   tel_cadena
1:      rts
tel_pon:    move.w  %d1,(%a6)
        addi.l  #0x20000,TEL+0xF4
        rts
tel_hex8:   bsr.w   tel_hexa
tel_hexa:   swap    %d1                     | primero la mitad de arriba, luego la de abajo
tel_hex4:   move.l  %d1,-(%sp)
        rol.w   #8,%d1
        bsr.s   tel_hex2
        rol.w   #8,%d1
        bsr.s   tel_hex2
        move.l  (%sp)+,%d1
        rts
tel_hex2:   move.l  %d1,-(%sp)
        lsr.b   #4,%d1
        bsr.s   tel_hex1
        move.l  (%sp),%d1
        bsr.s   tel_hex1
        move.l  (%sp)+,%d1
        rts
tel_hex1:   andi.w  #15,%d1
        cmpi.w  #10,%d1
        bcs.s   1f
        addq.w  #7,%d1
1:      addi.w  #16,%d1
        bra.s   tel_pon
tel_cuatro: moveq   #3,%d2
1:      move.w  (%a0)+,%d1
        bsr.s   tel_hex4
        move.w  (%a0)+,%d1
        bsr.s   tel_hex4
        moveq   #0,%d1
        bsr.s   tel_pon
        dbra    %d2,1b
        rts
        .align  2
tel_regs:   .word   0x8004,0x8164,0x8230,0x8300,0x8407,0x8578,0x8700,0x8AFF,0x8B00,0x8C81,0x8D3C,0x8F02,0x9001,0x9100,0x9200,0x8600,0x8800,0x8900,0x8E00
        .align  16
tel_muestra: .word 0xA1A1,0xB2B2,0xC3C3,0xD4D4
tel_letras: .incbin "letras.bin"
        .align  2
