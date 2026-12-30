; 262. Foreground only; 260 fixed ramp and pause gate stay in place.
 ; Reuse quotient and remainder of the existing unsigned divider for
 ; both digits. Same IX locals, 8-byte label, end check and unknown time.
 DEVICE ZXSPECTRUM128
 ORG #6ed0
label262:
 ; First division by 60 has already returned DE=minutes, HL=seconds.
 pop bc
 pop bc
 push de
 ld c,l
 push bc
 ld hl,#6f77
 ld de,#7833
 ld bc,8
 ldir
 ld iy,#6f7e
 ld l,(ix-2)
 ld h,(ix-1)
 call digits262
 ld (#783b),hl
 pop bc
 ld a,':'
 ld (#783d),a
 ld l,c
 ld h,0
 call digits262
 ld (#783e),hl
 jr #6f44
digits262:
 ld de,10
 call #6f85
 ld a,l
 add a,'0'
 ld h,a
 ld a,e
 add a,'0'
 ld l,a
 ret
 ; At entry A=(R8..R10&31)-1 >= 15. Never convert a silent fixed
 ; level, a one-shot or a channel with either waveform gate enabled.
 ; No restart of R13, no IRQ, no change to the pause/silence path.
env262:
 cp 15
 jp c,#6ff9
 inc a
 jp z,#7001
 ld a,13
 out (c),a
 nop
 nop
 in a,(c)
 ; Only repeating descending saw; a rising phase could be silent.
 cp 8
 jp nz,#7001
 ld a,7
 out (c),a
 nop
 nop
 in a,(c)
 ld b,e
.test:
 rrca
 djnz .test
 ld b,#ff
 and 9
 cp 9
 jp nz,#7001
 out (c),e
 ld a,13
 jp #6ff9
 ASSERT $<=#6f44
 ds #6f44-$,0
 SAVEBIN "label262.bin",label262,$-label262
