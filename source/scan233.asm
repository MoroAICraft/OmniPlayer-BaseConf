    device zxspectrum128
    org #98fd
; gpui works on its own C000 read window. No driver pages mapped here.
; Match exact signatures. The existing row walker uses a 32-bit file seek
; and exactly 256 * width bytes per pattern, never over 6144.
width:
    ld hl,types
    ld c,12
.next:
    ld de,#c438
    ld b,4
.cmp:
    ld a,(de)
    cp (hl)
    jr nz,.skip
    inc hl
    inc de
    djnz .cmp
    ld a,(hl)
    jp #996e
.skip:
    inc hl
    djnz .skip
    inc hl
    dec c
    jr nz,.next
    jp #a0c5
eight:
    ld a,8
    jp #996e
types:
    db "M.K.",4,"FLT4",4,"6CHN",6,"8CHN",8
    db "10CH",10,"12CH",12,"14CH",14,"16CH",16
    db "18CH",18,"20CH",20,"22CH",22,"24CH",24
; Select the low byte of the quotient for wide MOD and for S3M.
; Older MOD paths retain the previous truncation.
fine233:
    ld a,(#9e25)
    cp 2
    ret z
    ld a,(#9e33)
    cp 10
    sbc a,a
    or a
    ret
    assert $<=#996e
    savebin "width233.bin",width,$-width
; Reuse 24 bytes at the end of one resident message, never extend the
; copy beyond 7fe2. Narrow modules retain native timer setup and poll.
    org #7afc
message:
    db "Low OPL4 RAM",0
set233:
    ld b,a
    ld a,(#71b1)
    cp 10
    ld a,b
    jp c,#4f80
    jp #7b24
wait233:
    ld a,(#71b1)
    cp 10
    jp c,#4fae
    jp #7b51
    assert $<=#7b24
    savebin "mode233.bin",message,$-message
