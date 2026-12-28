| Virtua Racing Remastered (LudoAnálisis Crucial). Licencia MIT. Las cargas de paleta y el tiempo de la vuelta. Lo incluye veinte.s.

        .equ    PAL_PEND, TEL+0x86      | imágenes que lleva esperando la paleta de los menús
        .equ    PAL_HV, TEL+0x88
        .section .p0ec000,"ax"
paleta:
        tst.b   0xFFFFD862.w
        beq.s   9f
        bsr.s   tarde
        bcs.s   9f
        move.w  %d4,-(%sp)
        move.w  0xFFFFD8D4.w,%d4
        bset    #4,%d4
        move.w  %d4,(%a5)
        move.l  #0x93409400,(%a5)
        move.l  #0x954096C2,(%a5)
        bsr.s   carga
        move.w  (%sp)+,%d4
9:      rts
paleta_vr:
        bsr.s   tarde
        bcs.s   1f
carga:  move.b  0xC00008,PAL_HV+1
        clr.w   PAL_PEND
        move.w  #0x977F,(%a5)
        move.w  #0xC000,(%a5)
        move.w  #0x0080,0xFFFFD8D6.w
        move.w  0xFFFFD8D6.w,(%a5)
1:      move.w  0xFFFFD8D4.w,(%a5)
        rts
tarde:
        move.b  0xC00008,PAL_HV
        cmpi.b  #0xC0,PAL_HV
        bcs.s   1f
        cmpi.b  #0xF3,PAL_HV
        bcs.s   2f
1:      addq.w  #1,PAL_PEND
        cmpi.w  #4,PAL_PEND
        rts
2:      bsr.s   borde
        cmp.b   %d0,%d0
        rts
borde:  cmpi.b  #0xC0,0xC00008
        bcs.s   1f
        cmpi.b  #0xE9,0xC00008
        bcs.s   borde
1:      rts

trozo_menu:
        jsr     trozo_partido
        jsr     0x25946                 | el desplazamiento por líneas
        jsr     0x25E6C
        clr.w   PAL_PEND
        rts
trozo_partido:                          | también el trozo 2 de la intro
        lea     m_a,%a1
        cmpi.l  #0x359E0,0xFFFFDACC.w
        beq.s   1f
        lea     m_b,%a1
1:      move.l  %a1,-(%sp)
        jsr     copiar
        jsr     paleta
        movea.l (%sp)+,%a1
        lea     22(%a1),%a1
        jsr     copiar
        rts
        .balign 2
m_a:    LISTA   112, 0x3026C0, 0x137
        LISTA   36, 0x3034C0, 0x1A7
m_b:    LISTA   112, 0x3086C0, 0x302
        LISTA   36, 0x3094C0, 0x372

tiempo_vuelta:
        move.l  #0x58A00083,%d0
        tst.w   LIBRE
        bne.s   1f
        move.l  0xFFFFD254.w,%d0
        beq.s   9f
1:      addq.w  #1,TURNO
        moveq   #3,%d1
        and.w   TURNO,%d1
        beq.s   2f
        moveq   #0,%d1
        rts
2:      move.l  #0x93809400,(%a5)
        move.l  #0x95D096D8,(%a5)
        move.w  #0x977F,(%a5)
        move.w  %d0,0xFFFFD8D6.w
        swap    %d0
        move.w  %d0,(%a5)
        move.w  0xFFFFD8D6.w,(%a5)
        moveq   #1,%d1
9:      rts

        .irp    d, 025eb8, 025f66, 026040, 0262f8
        .section .p\d,"ax"
        jsr     paleta_vr
        bra.s   .+16
        .endr
        .section .p025914,"ax"
        jsr     paleta
        bra.s   .+0x2C
