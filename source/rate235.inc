    ld a,(header8+1)
    and #fe
    ld (spec8),a
    and #18
    ld de,57600                 ; 1152 samples per frame, 50 UI ticks/s
    ld b,0
    cp #18
    jr z,.rate
    ld de,28800                 ; MPEG2/2.5, 576 samples
    ld b,3
    or a
    jr nz,.rate
    ld b,6
.rate:
    ld (inc8),de
    ld a,(header8+2)
    and 12
    rrca
    rrca
    add a,b
    ld (index8),a
    ld l,a
    ld h,0
    add hl,hl
    push hl
    ld de,rates8
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    ld (sr8),de
    pop hl
    add hl,hl
    add hl,hl
    add hl,hl
    add hl,hl
    ld de,frameLens8
    add hl,de
    ld (row8),hl
    ld a,(header8+3)
    rlca
    rlca
    and 3
    ld (mode8),a
