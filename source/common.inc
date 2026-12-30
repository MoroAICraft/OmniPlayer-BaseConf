loop10:
    ld a,(modState+9)
    ld (iy+16),a
    ld a,(iy)
    cp 7
    ret nc
    ld a,(ix+9)
    cp 14
    ret nz
    ld a,(ix+11)
    cp 6
    ret nz
    ld a,(modState+9)
    ld (iy+37),a
    ret
bpm10:
    ld e,a
    ld d,0
    srl a
    ld l,a
    ld h,125
    ld bc,0
.div:
    or a
    sbc hl,de
    jr c,.out
    inc bc
    jr .div
.out:
    ld (unit10),bc
    ret
remember9:
    ld a,(ix+4)
    or a
    ret z
    ld l,(iy)
    ld h,high modFx
    ld (hl),a
    ret
offset9:
    ld a,(ix+3)
    cp 9
    ld a,0
    ret nz
    ld l,(iy)
    ld h,high modFx
    ld a,(hl)
    ret
nextorder:
 ld a,(modState+8)
 inc a
 ld hl,#c3b6
 cp (hl)
 jp nc,finish
 ld (modState+8),a
 ret
