    DEVICE ZXSPECTRUM128
; BaseConf slot 0, private S3M overlay swapped in by route231.
; HL addresses this channel in the file header, IX its routing byte.
; BC and DE are both advancing output cursors. Keep them intact.
    ORG #4960
pan242:
    ld a,(#c035)
    cp #fc
    jr nz,.default
    ld a,(#67f0)       ; validated file size, third byte
    or a
    jr nz,.check
    push hl
    push de
    ld de,#c000
    or a
    sbc hl,de
    ld de,(#67ee)
    or a
    sbc hl,de
    pop de
    pop hl
    jr nc,.default
.check:
    bit 5,(hl)
    jp nz,#53bf        ; explicitly specified, even when nibble = 0
.default:
    ld a,(#c033)
    bit 7,a
    ld a,8
    ret z
    ld a,(ix+0)
    jp #53b7           ; unchanged stereo channel defaults 3 and 12
end242:
    ASSERT end242<=#4a00
    SAVEBIN "pan242.bin",pan242,end242-pan242
