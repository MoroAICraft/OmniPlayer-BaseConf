    device zxspectrum128
    include "layout232.inc"
; Duration scan only. Keep the 210 guard (entry+0), md_unknown,
; end-of-track maximum, division, rounding and output. No extra storage.
; md_events[0] keeps the effective tick-zero tempo for other tracks.
; The next three bytes hold the running tempo, initialized to 500000.
prev equ state+76
    org writer+6
point:
    ld hl,now
    call span
    jr nz,save
    ld hl,state+8
    ld de,state+73
    ld bc,3
    ldir
save:
    ld hl,state+8
    ld de,prev
    ld bc,3
    ldir
    ret
    assert $<=writer+42
    savebin "point.bin",point,$-point
    org finish+5
last:
    ld hl,state+11
    call span
    ld hl,state+42
    ld de,state+34
    ld bc,8
    ldir
    ld hl,(state+59)
    ld a,h
    or l
    ret z
    ld (state+50),hl
    ld hl,0
    ld (state+52),hl
    call divide
    jp finish+#60
initial:
    ld a,(state)
    or a
    ret nz
    inc a
    ld (state),a
    ld de,500000%65536
    ld a,500000/65536
    ld (state+73),de
    ld (state+75),a
    ld (prev),de
    ld (prev+2),a
    ret
    assert $<=finish+#60
    savebin "last.bin",last,$-last
; Accumulate (ticks_now - previous) * tempo into 64 bits, one division
; at the end. 32-bit total ticks * 24-bit tempo fits even at the limits.
    org finish+#a4
span:
    call initial
    ld de,state+19
    ld bc,4
    ldir
    ld hl,(state+19)
    ld de,(state+15)
    or a
    sbc hl,de
    ld (state+26),hl
    ld hl,(state+21)
    ld de,(state+17)
    sbc hl,de
    ld (state+28),hl
    ld hl,state+19
    ld de,state+15
    ld bc,4
    ldir
    xor a
    ld hl,state+30
    ld b,4
.zero:
    ld (hl),a
    inc hl
    djnz .zero
    ld hl,prev
    ld de,state+23
    ld bc,3
    ldir
    ld b,24
.loop:
    push bc
    ld hl,state+25
    srl (hl)
    dec hl
    rr (hl)
    dec hl
    rr (hl)
    jr nc,.shift
    ld hl,state+26
    ld de,state+42
    ld b,8
    or a
.add:
    ld a,(de)
    adc a,(hl)
    ld (de),a
    inc hl
    inc de
    djnz .add
.shift:
    ld hl,state+26
    ld b,8
    or a
.bit:
    rl (hl)
    inc hl
    djnz .bit
    pop bc
    djnz .loop
    ld hl,(now)
    ld de,(now+2)
    ld a,h
    or l
    or d
    or e
    ret
    assert $<=divide
    savebin "span.bin",span,$-span
