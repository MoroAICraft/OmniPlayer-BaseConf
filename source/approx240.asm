    device zxspectrum128
    include "abi240.inc"
    org end235
; The input hook runs with the decoder buffer mapped at #8000.
; Do not access any UI fields here. The first read length still
; includes these bytes. Exclude the validated leading ID3 tag.
tag240:
    xor a
    ld (dirty240),a
    call tag235
    ld hl,(#56d8)
    ld de,(gap8)
    or a
    sbc hl,de
    ld (bytes240),hl
    ld hl,(#56da)
    ld de,(gap8+2)
    sbc hl,de
    ld (bytes240+2),hl
    ret
; makeInfo8 already computes mean kbps on changes and each 256 frames.
rate240:
    call avg8
    ld (mean240),hl
    ld a,1
    ld (dirty240),a
    ret
; Only called when gpui is mapped. Keep precise lengths, including
; indexed streams and the full-pass timing path. EOF wins.
show240:
    ld a,(refined)
    or a
    ret nz
    ld a,(dirty240)
    or a
    ret z
    xor a
    ld (dirty240),a
    call forecast240
    ld a,(refined)
    ret
forecast240:
    ld a,(#9e25)
    cp 3
    ret nz
    ld a,(#9e2f)
    or a
    ret z
    ld hl,(#a1aa)
    ld de,#7041
    or a
    sbc hl,de
    ret nz
    ld a,(broken8)
    or a
    ret nz
    ld a,(variable8)
    or a
    ret z
    ld hl,(frameCount8+1)
    ld a,h
    or l
    ret z
    ld hl,(mean240)
    ld a,h
    or l
    ret z
; 32-bit payload / (mean * 125). A sixteen-step unsigned division,
; discarding results outside the two-digit minute field.
    ld b,h
    ld c,l
    add hl,hl
    add hl,bc
    ex de,hl
    ld h,b
    ld l,c
    dup 7
    add hl,hl
    edup
    or a
    sbc hl,de
    ld b,h
    ld c,l
    ld hl,(bytes240+2)
    or a
    sbc hl,bc
    ret nc
    add hl,bc
    ld de,(bytes240)
    ld a,16
.bit:
    sla e
    rl d
    adc hl,hl
    jr c,.wrap
    or a
    sbc hl,bc
    jr nc,.one
    add hl,bc
    jr .next
.wrap:
    or a
    sbc hl,bc
.one:
    inc e
.next:
    dec a
    jr nz,.bit
    ld hl,5999
    or a
    sbc hl,de
    ret c
    ld hl,(#9e44)
    or a
    sbc hl,de
    ret z
; Form seconds * 50 in A:HL. Do not retreat behind the current time.
    ex de,hl
    push hl
    ld b,h
    ld c,l
    xor a
    dup 3
    add hl,hl
    rla
    edup
    ld d,h
    ld e,l
    add hl,hl
    rla
    add hl,de
    adc a,0
    add hl,bc
    adc a,0
    add hl,hl
    rla
    ld de,(elapsed)
    ld bc,(elapsed+2)
    or a
    sbc hl,de
    sbc a,c
    jr c,.skip
    inc b
    dec b
    jr nz,.skip
    ld b,a
    or h
    or l
    jr z,.skip
    ld a,b
    add hl,de
    adc a,c
    ld (#ba88),hl
    ld (#ba8a),a
    pop hl
    ld (#9e44),hl
    jp paint240
.skip:
    pop hl
    ret
bytes240: dd 0
mean240: dw 0
dirty240: db 0
end240:
    assert end240 < #8000
    savebin "ext240.bin",end235,end240-end235
