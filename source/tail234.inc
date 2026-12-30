 ; Extra bounded sample in the last 8192 bytes. If another bitrate or
 ; unsynchronised data is encountered, restore the original complete scan.
 ; All calls use this BaseConf TIM5 image's existing handle and input page.
verifyEnd:
    ld hl,(#c490)
    ld de,(#c492)
    ld bc,8192
    or a
    sbc hl,bc
    jr nc,.seek
    dec de
.seek:
    call #c3de
    call #c34a
    jp c,#c483
    ld de,8192
    or a
    sbc hl,de
    jr nz,.rescan
    ld hl,#d000
.search:
    ld a,h
    cp #d6
    jr nc,.rescan
    ld a,(hl)
    cp 255
    jr nz,.next
    push hl
    ld b,3
.test:
    push bc
    push hl
    ld de,#c49a
    ld bc,4
    ldir
    call #c256
    pop hl
    pop bc
    jr c,.reject
    ld a,(#c4b5)
    ld de,#c4b4
    ex de,hl
    cp (hl)
    ex de,hl
    jr nz,.reject
    ld a,(#c49c)
    and #f0
    ld de,rate_index8
    ex de,hl
    cp (hl)
    ex de,hl
    jr nz,.reject
    ld de,(#c4ba)
    add hl,de
    djnz .test
    pop hl
    ld a,(rate_index8)
    ret
.reject:
    pop hl
.next:
    inc hl
    jr .search
.rescan:
    ld a,#2a
    ld (#c15e),a
    ld hl,#c4ba
    ld (#c15f),hl
    ld a,(#c48f)
    ld b,a
    ld ix,(#c48d)
    ld sp,(#c48b)
    jp #c000
