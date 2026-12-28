| Virtua Racing Remastered (LudoAnálisis Crucial). Licencia MIT. 2 jugadores: el marcador de cada uno en su franja. Lo incluye veinte.s.

        .equ PANEL_D,   0xA000+0x6B7
        .equ CUADROS_D, 0xA000+0x6B8
        .equ LUZ_D,     LETRA+25        | dos luces por tesela: apagadas, 1 y 2 amarillas, 1 y 2 rojas
        .equ APAGADA,   VARS+0x3A

        .ifdef CLASICA
        .section .p01e200,"ax"
linea_dos:
dma_dos:
        rte
        .else
        .section .p024ca2,"ax"          | al empezar, con la pantalla apagada: jsr $2C4BC (6 bytes)
        jsr     dos_carga
        .section .p024d36,"ax"          | despacho del estado (10 bytes)
        jmp     dos_estado
        nop
        nop

        .section .p01e200,"ax"
dos_carga:
        jsr     0x2C4BC
        movem.l %d0-%d7/%a0-%a4,-(%sp)
        move.l  #0x56E00003,(%a5)
        lea     dos_dibujos,%a0
        moveq   #2*8-1,%d0
1:      move.l  (%a0)+,(%a6)
        dbra    %d0,1b
        move.l  #0x67E00003,(%a5)
        moveq   #30*8/2-1,%d0
1:      move.l  (%a0)+,(%a6)
        move.l  (%a0)+,(%a6)
        dbra    %d0,1b
        lea     dos_celdas_a,%a0
        bsr     dos_celdas
        jsr     tel_ini
        clr.w   APAGADA
        move.w  #-1,CARRERA             | desde aquí, las interrupciones son las de abajo
        bsr     dos_texto
        movem.l (%sp)+,%d0-%d7/%a0-%a4
        rts

dos_celdas:
        moveq   #3,%d1
1:      move.l  (%a0)+,(%a5)
        move.w  (%a0)+,%d2
        moveq   #26,%d0
2:      move.w  %d2,(%a6)
        addq.w  #2,%d2
        dbra    %d0,2b
        dbra    %d1,1b
        rts
        .macro  CELDAS_D uno, dos
        .long   0x440A0003
        .word   \uno
        .long   0x444A0003
        .word   \uno+1
        .long   0x4A8A0003
        .word   \dos
        .long   0x4ACA0003
        .word   \dos+1
        .endm
dos_celdas_a: CELDAS_D 0x680, 0x396
dos_celdas_v: CELDAS_D 0x397, 0x397

dos_estado:
        move.w  D8DE,%d0
        move.w  %d0,-(%sp)
        tst.w   0x30FE02                | telemetría: el SVP sigue con la imagen
        bne.s   1f
        addq.w  #1,T_CHIP
1:      lea     0x24D40,%a1
        movea.l (%a1,%d0.w),%a1
        jsr     (%a1)
        move.w  (%sp)+,%d0
        cmpi.l  #0x24D2E,0xFF0002
        bne.s   2f
        tst.w   %d0
        bne.s   1f
        bsr     dos_texto
1:      jsr     tel_dos
        cmpi.w  #16,%d0
        bne.s   1f
        jmp     0x26086
1:      rts
2:      move    %sr,-(%sp)
        move    #0x2700,%sr
        tst.w   CARRERA
        bpl.s   3f                      | (ya no es nuestra)
        clr.w   CARRERA
        tst.w   APAGADA
        beq.s   1f
        clr.w   APAGADA
        bset    #6,0xFFD8D5
        move.w  0xFFD8D4,(%a5)
1:      lea     dos_celdas_v,%a0
        bsr     dos_celdas
        .irp    fila, 0x4040, 0x4680, 0x46C0, 0x4D00
        move.l  #\fila*0x10000+3,(%a5)
        moveq   #15,%d0
1:      move.l  #0,(%a6)
        dbra    %d0,1b
        .endr
3:      move    (%sp)+,%sr
        rts

linea_dos:
        cmpi.b  #26,D864
        bne.s   9f
        cmpi.b  #7,0xC00008
        bcs.s   8f
        cmpi.b  #100,0xC00008
        bcc.s   8f
        tst.w   APAGADA
        beq.s   9f
        clr.w   APAGADA
        jsr     encender
9:      rte
8:      move.b  #27,D864
        rte

dma_dos:
        move    #0x2700,%sr
        bclr    #6,0xFFD8D5
        move.w  0xFFD8D4,(%a5)
        move.w  #1,APAGADA
        tst.b   0xFFD865
        bne.s   1f
        addq.w  #1,T_OV
        rte
1:      movem.l %d0-%d4/%a0-%a1,-(%sp)
        move.w  D8E4,%d0
        lea     dos_listas,%a0
        tst.b   D86C                    | 0: la imagen B
        bne.s   1f
        lea     16(%a0),%a0
1:      tst.w   %d0
        beq.s   2f
        cmpi.w  #4,%d0
        beq.s   3f
        cmpi.w  #8,%d0
        beq     4f
        cmpi.w  #28,%d0
        beq     5f
        cmpi.w  #16,%d0
        bne.s   1f
        cmpi.w  #0x0101,0xFF8002
        beq     dos_sprites
1:      jsr     0xFF0018
        bra     8f
2:      movea.l 4(%a0),%a1              | segundo trozo
        jsr     copiar
        bra     8f
3:      movea.l 8(%a0),%a1
        jsr     copiar
        movea.l 8(%a0),%a1
        cmpa.l  #a2_3,%a1
        bne.s   1f
        lea     a2_3b,%a1               | (las 54 que en A van aparte)
        jsr     copiar
1:      move.w  0xFFD8D4,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        COPIA   0x180, 0xFFB5DC, 0x6C3C, 0x83
        bra     7f
4:      movea.l 12(%a0),%a1             | el último, con el cambio de imagen
        jsr     copiar
        move.l  #0x40000010,(%a5)
        move.w  D8E0,(%a6)
        bra     8f
5:      cmpi.w  #4,D8DE
        bne.s   1f
        movea.l (%a0),%a1
        jsr     copiar
        jsr     paleta
1:
dos_sprites:
        move.w  0xFFD8D4,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        COPIA   0x320, 0xFF8500, 0x7400, 0x83           | mapa y puntos
        COPIA   0x80, 0xFFB1A0, 0x58A0, 0x83            | tiempos que aparecen al pasar por meta
        COPIA   0x80, 0xFFB920, 0x59A0, 0x83
        cmpi.w  #0x0101,0xFF8002
        beq.s   1f
        COPIA   0x100, 0xFF8000, 0x7200, 0x83
        bra     6f
1:      COPIA   0x60, 0xFF8B40, 0x63A0, 0x82            | la marcha de cada uno, [3] (en automático, vacía)
        COPIA   0x60, 0xFF8DC0, 0x5DC0, 0x83
        COPIA   0x54, 0xFF8120, 0x7320, 0x83            | sprites 36 a 56: marchas, tiempos, bandera, puntos y mapa
        move.l  #0x72000003,(%a5)
        move.l  #36,(%a6)
        move.l  #0x73260003,(%a5)                       | las marchas, abajo a la derecha, como en la carrera
        move.w  #224+128,(%a6)
        move.l  #0x732E0003,(%a5)
        move.w  #224+128,(%a6)
        move.l  #0x73520003,(%a5)                       | y de la bandera (42) a los puntos (49): sin las vueltas
        move.w  #0x0531,(%a6)
6:      cmpi.w  #4,D8DE
        beq.s   1f
        jsr     paleta
1:      lea     FRANJA,%a1
        move.l  #0x40400003,(%a5)       | plano A, filas 1 y 26: las de la imagen A…
        bsr.s   10f
        move.l  #0x46800003,(%a5)
        bsr.s   10f
        lea     FRANJA,%a1
        move.l  #0x46C00003,(%a5)       | … y 27 y 52, las de la B
        bsr.s   10f
        move.l  #0x4D000003,(%a5)
        bsr.s   10f
7:      move.w  0xFFD8D4,(%a5)
8:      clr.b   0xFFD865
        movem.l (%sp)+,%d0-%d4/%a0-%a1
9:      rte
10:     .rept   16
        move.l  (%a1)+,(%a6)
        .endr
        rts

dos_listas:
        .long   a2_1, a2_2, a2_3, ab_4, b2_1, b2_2, b2_3, bb_4
a2_1:   LISTA   128, 0x300000, 0x001
a2_2:   LISTA   192, 0x301000, 0x081
a2_3:   LISTA   138, 0x302800, 0x141
a2_3b:  LISTA   54, 0x303940, 0x680
ab_4:   LISTA   256, 0x304000, 0x3CD
b2_1:   LISTA   128, 0x306000, 0x1CC
b2_2:   LISTA   192, 0x307000, 0x24C
b2_3:   LISTA   192, 0x308800, 0x30C
bb_4:   LISTA   256, 0x30A000, 0x3CD

| dos_texto: las 32 celdas de cada franja, en FRANJA (jugador 1) y FRANJA2 (jugador 2)
dos_texto:
        movem.l %d0-%d5/%a0-%a4,-(%sp)
        lea     FRANJA,%a1              | la misma plantilla para los dos
        moveq   #1,%d1
1:      lea     dos_plantilla,%a0
        moveq   #15,%d0
2:      move.l  (%a0)+,(%a1)+
        dbra    %d0,2b
        dbra    %d1,1b
        lea     FRANJA,%a4
        lea     0xFF9000,%a0
        lea     0xFFD866,%a3
        bsr.s   dos_uno
        lea     FRANJA2,%a4
        lea     0xFF9F00,%a0
        lea     0xFFD876,%a3
        bsr.s   dos_uno
        lea     FRANJA,%a0              | las celdas vacías que deja `cifra` son las de la carrera
        moveq   #63,%d0
1:      cmpi.w  #PANEL,(%a0)+
        bne.s   2f
        move.w  #PANEL_D,-2(%a0)
2:      dbra    %d0,1b
        movem.l (%sp)+,%d0-%d5/%a0-%a4
        rts
| a4, su franja; a0, su coche; a3, su tiempo
dos_uno:
        lea     0x356AA,%a1             | número → BCD
        moveq   #0,%d1                  | vuelta en la que va y cuántas son
        move.b  0xFFD310,%d1
        move.w  0x2A(%a0),%d2
        addq.w  #1,%d2
        cmp.w   %d1,%d2
        bls.s   1f
        move.w  %d1,%d2
1:      lea     4*2(%a4),%a2
        jsr     vueltas
        lea     7*2(%a4),%a2
        moveq   #0,%d2
        move.b  0xFFD310,%d2
        jsr     vueltas
        moveq   #0,%d2                  | tiempo de la vuelta
        move.b  (%a3),%d2
        lea     11*2(%a4),%a2
        jsr     cifra
        moveq   #0,%d0
        move.b  1(%a3),%d0
        subi.w  #0xC4,%d0
        lea     0x355B8,%a1
        lea     13*2(%a4),%a2
        jsr     numero
        moveq   #0,%d0
        move.b  2(%a3),%d0
        subi.w  #0xC4,%d0
        lea     0x35632,%a1
        lea     16*2(%a4),%a2
        jsr     numero
        move.w  0x80(%a0),%d0
        subi.w  #6000,%d0
        bpl.s   1f
        moveq   #0,%d0
1:      moveq   #10,%d1
        lsr.w   %d1,%d0
        cmp.w   %d1,%d0
        bls.s   1f
        move.w  %d1,%d0
1:      lea     19*2(%a4),%a2
2:      tst.w   %d0
        ble.s   4f
        move.w  #LUZ_D+2,%d2
        subq.w  #2,%d0
        bpl.s   1f
        subq.w  #1,%d2
1:      lea     23*2(%a4),%a1
        cmpa.l  %a1,%a2
        bcs.s   1f
        addq.w  #2,%d2
1:      move.w  %d2,(%a2)+
        cmpa.l  %a1,%a2
        bls.s   2b
4:      lea     0x356AA,%a1             | velocidad
        move.w  4(%a0),%d0
        add.w   %d0,%d0
        move.w  (%a1,%d0.w),%d1
        move.w  %d1,%d2
        lsr.w   #8,%d2
        lea     25*2(%a4),%a2
        jsr     cifra
        jmp     dos

        .balign 4
dos_plantilla:
        .word   CUADROS_D, LETRA+18, LETRA+19, PANEL_D, PANEL_D, LETRA+10, PANEL_D, PANEL_D
        .word   LETRA+15, LETRA+16, LETRA+17, PANEL_D, LETRA+11, PANEL_D, PANEL_D, LETRA+12
        .word   PANEL_D, PANEL_D, PANEL_D, LUZ_D, LUZ_D, LUZ_D, LUZ_D, LUZ_D
        .word   PANEL_D, PANEL_D, PANEL_D, PANEL_D, LETRA+20, LETRA+21, LETRA+22, CUADROS_D
dos_dibujos:
        .long   0x11111111, 0x11111111, 0x11111111, 0x88888888, 0x88888888, 0x88888888, 0x88888888, 0x88888888
        .long   0x11111111, 0x11111111, 0x11111111, 0x11551155, 0x11551155, 0x55115511, 0x55115511, 0x11551155
        .long   0x11111111, 0x11111111, 0x11111111, 0x88444488, 0x84488448, 0x84488448, 0x84488448, 0x88444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x88884488, 0x88444488, 0x88884488, 0x88884488, 0x88444448
        .long   0x11111111, 0x11111111, 0x11111111, 0x84444488, 0x88888448, 0x88444488, 0x84488888, 0x84444448
        .long   0x11111111, 0x11111111, 0x11111111, 0x84444488, 0x88888448, 0x88444488, 0x88888448, 0x84444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x84488448, 0x84488448, 0x84444448, 0x88888448, 0x88888448
        .long   0x11111111, 0x11111111, 0x11111111, 0x84444448, 0x84488888, 0x84444488, 0x88888448, 0x84444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x88444488, 0x84488888, 0x84444488, 0x84488448, 0x88444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x84444448, 0x88888448, 0x88884488, 0x88448888, 0x88448888
        .long   0x11111111, 0x11111111, 0x11111111, 0x88444488, 0x84488448, 0x88444488, 0x84488448, 0x88444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x88444488, 0x84488448, 0x88444448, 0x88888448, 0x88444488
        .long   0x11111111, 0x11111111, 0x11111111, 0x88888844, 0x88888448, 0x88884488, 0x88844888, 0x88448888
        .long   0x11111111, 0x11111111, 0x11111111, 0x88448888, 0x88448888, 0x88488888, 0x88888888, 0x88888888
        .long   0x11111111, 0x11111111, 0x11111111, 0x84488448, 0x84488448, 0x84888488, 0x88888888, 0x88888888
        .long   0x11111111, 0x11111111, 0x11111111, 0x88555955, 0x8B595959, 0x8B555959, 0x8B5AAA5A, 0xBA5AAA55
        .long   0x11111111, 0x11111111, 0x11111111, 0x59555918, 0x59599918, 0x59555918, 0x5AAA5188, 0x5A555188
        .long   0x11111111, 0x11111111, 0x11111111, 0x88B95559, 0x8B999599, 0x8B999599, 0x8BAAA5AA, 0xBAAAA5AA
        .long   0x11111111, 0x11111111, 0x11111111, 0x59599959, 0x59559559, 0x59595959, 0x5A5AAA5A, 0x5A5AAA5A
        .long   0x11111111, 0x11111111, 0x11111111, 0x55599918, 0x59999918, 0x55999918, 0x5AAAA188, 0x555AA188
        .long   0x11111111, 0x11111111, 0x11111111, 0x88599955, 0x8B599959, 0x8B599955, 0x8B5AAA5A, 0xBA555A5A
        .long   0x11111111, 0x11111111, 0x11111111, 0x59555918, 0x59595918, 0x59555918, 0x5A5AA188, 0x5A5AA188
        .long   0x11111111, 0x11111111, 0x11111111, 0x88B59595, 0x8B959595, 0x8B955995, 0x8BA5A5A5, 0xBAA5A5A5
        .long   0x11111111, 0x11111111, 0x11111111, 0x99959995, 0x59559995, 0x95959959, 0xAAA5A5AA, 0xAAA5A5AA
        .long   0x11111111, 0x11111111, 0x11111111, 0x95959918, 0x95959918, 0x95559918, 0xA5A5A188, 0xA5A5A188
        .long   0x11111111, 0x11111111, 0x11111111, 0x55585558, 0x58585858, 0x55885558, 0x58585888, 0x58585888
        .long   0x11111111, 0x11111111, 0x11111111, 0x58885888, 0x55855888, 0x58585888, 0x58885888, 0x58885888
        .long   0x11111111, 0x11111111, 0x11111111, 0x77787778, 0x77787778, 0x77787778, 0x77787778, 0x77787778
        .long   0x11111111, 0x11111111, 0x11111111, 0x44487778, 0x44487778, 0x44487778, 0x44487778, 0x44487778
        .long   0x11111111, 0x11111111, 0x11111111, 0x44484448, 0x44484448, 0x44484448, 0x44484448, 0x44484448
        .long   0x11111111, 0x11111111, 0x11111111, 0x99987778, 0x99987778, 0x99987778, 0x99987778, 0x99987778
        .long   0x11111111, 0x11111111, 0x11111111, 0x99989998, 0x99989998, 0x99989998, 0x99989998, 0x99989998
        .endif
