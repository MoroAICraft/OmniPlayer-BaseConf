    device zxspectrum128
; OPL4. The table is copied from slot 0 to #7896 by the BaseConf installer.
; Retain the old 17 entries in order, and use the exact same 7-byte record.
    org #790d
cd61record:
    db "CD61",6
    dw #51bf
strict248:
    ; Called only after a full table match and a negative size check.
    ; The only recognized CD types in this table are CD81 and CD61.
    ld hl,(#c438)
    ld de,#4443
    or a
    sbc hl,de
    jp z,#67d5
    jp #68e6
    assert $ <= #7927
    ds #7927-$,0
    savebin "moon248.bin",cd61record,$-cd61record

; gpui. The normal scanner has already filled its own C000 read window.
; Both Octalyser tags enter through the same bounded width table.
    org #98fd
width248:
    ld hl,types248
    ld c,14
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
    jp tag248
.skip:
    inc hl
    djnz .skip
    inc hl
    dec c
    jr nz,.next
    jp #a0c5
types248:
    db "M.K.",4,"FLT4",4,"6CHN",6,"8CHN",8
    db "10CH",10,"12CH",12,"14CH",14,"16CH",16
    db "18CH",18,"20CH",20,"22CH",22,"24CH",24
oct248:
    db "CD61",6,"CD81",8
    assert high types248 == high ($-1)
; S3M and CD61 keep fractional ticks and round only the final 50 Hz unit.
; #A169 is cleared at #98B3. MOD uses at most 24 of the 32 loop slots.
; CD81 retains -1 for its loop detector. +1 leaves that detector off.
flag248 equ #a169
fine248:
    ld a,(#9e25)
    dec a
    jr nz,.type
    ld a,(flag248)
.type:
    dec a
    ret
    assert $ == #996e
    savebin "width248.bin",width248,$-width248
    ; Legacy GS reports no position via its ROM for a software MOD.
    ; Only CD61 joins S3M and MP3 on the existing elapsed / total bar.
    ; Test #9e2f (known length) and the zero-length guard stay in place.
    org #a302
bar248:
    ld a,(#9e25)
    cp 3
    call nz,fine248
    jr nz,#a33e
    nop
    assert $==#a30d
    savebin "bar248.bin",bar248,$-bar248
    org #a12b
tag248:
    ld b,a
    ld a,l
    cp low oct248
    ld a,b
    jp c,#996e
    ld hl,(#9e28)
    ld de,1084
    or a
    sbc hl,de
    jp c,#9dd0
    ld a,7
    sub b
    ld (flag248),a
    ld a,b
    jp #996e
    assert $<=#a14a
    ds #a14a-$,0
    savebin "tag248.bin",tag248,$-tag248
    org #9ca7
large248:
    ld a,(#9e33)
    cp 10
    sbc a,a
    ret
    assert $==#9cae
    savebin "large248.bin",large248,$-large248
    org #9d43
clock248:
    call fine248
    call nz,large248
    ld a,0
    jr nz,.put
    ld a,e
.put:
    ld (#9cc1),a
    ret
    assert $==#9d52
    savebin "clock248.bin",clock248,$-clock248

; gperr runs with gpui still in 8000. Only the MOD/S3M formatter enters.
; Reuse its token/spacing/width checks and its own string terminator.
    org #ec98
info248:
    call #da4e
    ld a,(#9e25)
    dec a
    ret nz
    ld a,(flag248)
    dec a
    ret nz
    ld hl,cdName248
    jp #da4e
cdName248: db "CD61",0
    assert $<#ed00
    savebin "info248.bin",info248,$-info248
