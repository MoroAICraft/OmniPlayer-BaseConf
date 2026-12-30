begin244:
    xor a
    ld (lastExt),a
    ld hl,totals
    ld (hl),a
    ld de,totals+1
    ld bc,7
    ldir
    ret
end244:
    ld a,(#4a)
    push af
    ld a,(#358e)
    rst #20
    ld hl,totals
    ld de,#8450
    ld bc,8
    ldir
    pop af
    rst #20
    ret
totals: defs 6
files244: dw 0
; Entries are the compiled gpui table, including short AY, YM and TS.
; GPL is tested separately by the original caller. Cache only a hit.
allowed244:
    ld hl,lastExt
    ld a,(hl)
    cp c
    jr nz,.lookup
    inc hl
    ld a,(hl)
    cp d
    jr nz,.lookup
    inc hl
    ld a,(hl)
    cp e
    jr z,.ok
.lookup:
    ld hl,formats
.test:
    ld a,(hl)
    or a
    jr z,.bad
    cp c
    inc hl
    jr nz,.skip2
    ld a,(hl)
    cp d
    inc hl
    jr nz,.skip
    ld a,(hl)
    cp e
    inc hl
    jr nz,.test
    ld a,c
    ld (lastExt),a
    ld a,d
    ld (lastExt+1),a
    ld a,e
    ld (lastExt+2),a
.ok:
    xor a
    ld (#1342),a
    ret
.skip2:
    inc hl
.skip:
    inc hl
    jr .test
.bad:
    ld a,1
    ld (#1342),a
    or a
    ret
lastExt: db 0,0,0
formats: incbin "formats244.bin"
row244:
    ; DE points to the 38-character display field, HL to the long
    ; or fallback short name. The 13-byte key is already in place.
    ld b,26
.copy:
    ld a,(hl)
    or a
    jr z,.pad
    ld (de),a
    inc hl
    inc de
    djnz .copy
    IFDEF withNames
    ld a,(hl)
    push af
    ENDIF
    jr .sep
.pad:
    IFDEF withNames
    push af
    ENDIF
    ld a,32
.blanks:
    ld (de),a
    inc de
    djnz .blanks
.sep:
    ld a,32
    ld (de),a
    inc de
    push de
    call #1147
    pop de
    cp #ff
    jr z,.file
    push af
    ld hl,dirLabel
    ld bc,10
    ldir
    jr .done
.file:
    push af
    ld hl,files244
    inc (hl)
    jr nz,.size
    inc hl
    inc (hl)
.size:
    ld hl,(totals)
    ld bc,(#345e)
    add hl,bc
    ld (totals),hl
    ld hl,(totals+2)
    ld bc,(#3460)
    adc hl,bc
    ld (totals+2),hl
    jr nc,.high
    ld hl,(totals+4)
    inc hl
    ld (totals+4),hl
.high:
    ld a,b
    or c
    jr nz,.large
    ld hl,pad5
    ld bc,5
    ldir
    ld hl,(#345e)
    ld a,32
    ld (padDigit),a
    ld bc,-10000
    call digit244
    ld bc,-1000
    call digit244
    ld bc,-100
    call digit244
    ld bc,-10
    call digit244
    ld a,l
    add a,'0'
    ld (de),a
    inc de
.done:
    IFDEF withNames
    ; Fast path up to 26 stays in this bank. HL in row244 was selected
    ; from LNAME or FNAME, the latter cannot exceed twelve characters.
    pop bc
    pop af
    push bc
    or a
    jr z,.short
    push de
    ld b,0
    call #10ea
    pop de
.short:
    ENDIF
    xor a
    ld (de),a
    pop af
    ret
.large:
    ; Keep gpui's unsigned 32-bit conversion on the less frequent path.
    push de
    ld a,(#358e)
    rst #20
    ld hl,#345e
    call #813b
    call #ab62
    ld hl,#8467
    ld de,bigSize
    ld bc,10
    ldir
    ld a,(#0ff7)
    rst #20
    pop de
    ld hl,bigSize
    ld bc,10
    ldir
    jr .done
digit244:
    ld a,'0'-1
.again:
    inc a
    add hl,bc
    jr c,.again
    or a
    sbc hl,bc
    cp '0'
    jr nz,.nz
    ld a,(padDigit)
    jr .out
.nz:
    push af
    ld a,'0'
    ld (padDigit),a
    pop af
.out:
    ld (de),a
    inc de
    ret
dirLabel: db "     (DIR)"
pad5: db "     "
padDigit: db 32
bigSize: defs 10
