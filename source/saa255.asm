; Appended to the SAA player, below the next 16K window.
; Both the native ports and the FM compatibility route go through send.
    device zxspectrum128
levels equ #45a3
paused equ #401f
send equ #4832
    org #4b6c
leave255:
    ld a,(paused)
    or a
    jr nz,reset255
    ; After removal of the player's IRQ. Do not write enable (R28=1).
    ld b,15
.pass:
    ld hl,levels
    ld d,0
.step:
    ld a,(hl)
    and 15
    jr z,.left
    dec (hl)
.left:
    ld a,(hl)
    and #f0
    jr z,.right
    ld a,(hl)
    sub #10
    ld (hl),a
.right:
    ld a,(hl)
    call send
    inc hl
    inc d
    ld a,d
    cp 6
    jr c,.step
    ld c,134
.wait:
    dec c
    jr nz,.wait
    djnz .pass
    jr off255
reset255:
    push de
    ld d,5
.clear:
    xor a
    call send
    dec d
    jp p,.clear
    pop de
off255:
    ld d,28
    ld a,2
    jp send
limit255:
    assert $<=#4c00
    savebin "saaoff255.bin",leave255,$-leave255
