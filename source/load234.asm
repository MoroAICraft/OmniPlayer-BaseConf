    device zxspectrum128
    org #c600
; Entry for BaseConf only. Uses TIM4's 8 KiB read buffer, 4 KiB
; provider image and existing low stack. No additional mapping.
start234:
    ld a,#c3
    ld (#c15e),a
    ld hl,rate8
    ld (#c15f),hl
    call #c000
    ret nz
    ld a,(approx8)
    or a
    ret z
    push hl
    ld hl,approxtext8
    ld de,#a1aa
    ld bc,6
    ldir
    pop hl
    xor a
    ret
    include "fast234.inc"
    include "tail234.inc"
; IX points into the active header across a buffer refill.
refill234:
    push ix
    call #c34a
    pop ix
    ret
    assert $<=#d000
    savebin "early.bin",start234,$-start234
; Make room by computing the same 32-bit MOD pattern offset in DE:HL
; directly. 255*255*256 < 2^24. No extra reads; BC restored by A127.
    org #9a97
seek234:
    ld a,(#9e37)
    ld d,a
    ld e,0
    ld a,(#9e33)
    ld b,a
    ld hl,0
    xor a
.loop:
    add hl,de
    adc a,0
    djnz .loop
    ld e,a
    ld d,0
    jr #9abd
; Only on a cache miss, not on reuse of the same approximate length.
reset234:
    ld hl,#9686
    ld de,#a1aa
    ld bc,6
    ldir
    jp #a0ba
    assert $<=#9abd
    savebin "label234.bin",seek234,$-seek234
