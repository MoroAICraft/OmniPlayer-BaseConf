; Enter after the original size>=132 test. IX=length, DE=132,
; HL=length-132, A=last extension byte. Leave .TS untouched.
    device zxspectrum128
    ; Retired tail of the old MIDI multiply, after span's RET.
    org #56b2
pos255:
    ld b,a
    ld hl,#8083
    xor a
.loop:
    cp (hl)
    jr nc,.step
    ld a,(hl)
.step:
    inc hl
    djnz .loop
    ld c,a
    inc bc               ; one more than the largest pattern
    ld a,(hl)
    inc hl
    inc a                ; mandatory #ff sentinel
    ret
    assert $<=#56c5
    savebin "pos255.bin",pos255,$-pos255
    org #5fc9
gate255:
    cp '2'
    jp nz,#415b
    push hl
    ld a,(#8001)
    or a
    jr z,.bad
    ld e,a
    sbc hl,de
    jr c,.bad
    call pos255
    jr nz,.bad
    or a
    res 7,h
    ex de,hl
    ld hl,(#8063)
    sbc hl,de
    jr c,.bad
    add hl,de
    ex de,hl
    ld h,b
    ld l,c
    add hl,hl
    add hl,bc
    add hl,hl             ; 6 * (max pattern + 1)
    add hl,de
    jr c,.bad
    ex de,hl
    push ix
    pop hl
    sbc hl,de
    jr c,.bad
    pop hl
    jp #415b
.bad:
    pop hl
    jp #6239
gateEnd255:
    assert $<=#6004
    savebin "gate255.bin",gate255,$-gate255
