 ; Scratch stays inside the same #154c..#224b viewport and
 ; #c000..#c2ff scratch supplied to the original 64-row radix routine.
 ; A key occupies 12 bytes, followed by its source pointer and padding.
block245:
    ld de,#154c
    ld hl,#8000
    xor a
    ld (count245),a
    ld c,a
.loop:
    push bc
    push hl
    push de
    call key245
    pop hl
    pop bc
    ld a,c
    ld (de),a
    inc de
    ld a,b
    ld (de),a
    inc de
    inc de
    inc de
    push bc
    push de
    ld (newKey),hl
    ld a,(count245)
    ld b,a
    ld c,0
    or a
    jr z,.append
    ; Fast append when the input is already in collation order.
    dec a
    call compare245
    jr c,.append
    jr z,.append
    dec b
.seek:
    ld a,b
    cp c
    jr z,.place
    add a,c
    srl a
    call compare245
    jr c,.right
    jr z,.right
    ld b,a
    jr .seek
.right:
    inc a
    ld c,a
    jr .seek
.place:
    ld hl,#c000
    ld a,(count245)
    sub c
    add a,a
    ld b,0
    sla c
    add hl,bc
    ld c,a
    push hl
    add hl,bc
    dec hl
    ld d,h
    ld e,l
    inc de
    inc de
    lddr
    pop hl
    jr .put
.append:
    ld a,(count245)
    add a,a
    ld h,#c0
    ld l,a
.put:
    ld de,(newKey)
    ld (hl),e
    inc hl
    ld (hl),d
    pop de
    pop hl
    ld bc,52
    add hl,bc
    pop bc
    inc c
    ld a,c
    ld (count245),a
    ld a,(#1548)
    cp c
    jp nz,.loop
    ; Convert all pointers before writing output over the scratch keys.
    ld b,c
    ld hl,#c000
.ptr:
    ld e,(hl)
    inc hl
    ld d,(hl)
    push hl
    ld hl,12
    add hl,de
    ld e,(hl)
    inc hl
    ld d,(hl)
    pop hl
    ld (hl),d
    dec hl
    ld (hl),e
    inc hl
    inc hl
    djnz .ptr
    ld ix,#c000
    ld de,#154c
    ld a,(count245)
.out:
    ld l,(ix)
    ld h,(ix+1)
    inc ix
    inc ix
    ld bc,52
    ldir
    dec a
    jr nz,.out
    ld (count245),a
    ret
compare245:
    push bc
    ld c,a
    add a,a
    ld h,#c0
    ld l,a
    ld e,(hl)
    inc hl
    ld d,(hl)
    ld hl,(newKey)
    ld b,12
.cmp:
    ld a,(de)
    cp (hl)
    jr nz,.done
    inc hl
    inc de
    djnz .cmp
.done:
    ld a,c
    pop bc
    ret
count245: db 0
newKey: dw 0
; The very same key as the 242 block sorter and merge tree.
; Copy type, three-byte extension, eight-byte short name.
key245:
    ld bc,51
    add hl,bc
    ld a,(hl)
    ld (de),a
    inc de
    ld bc,-4
    add hl,bc
    ld bc,11
    ldi
    ldi
    ldi
    push de
    ld de,-12
    add hl,de
    pop de
    ldir
    ret
; Bypass the merge tree entirely for a single already sorted run.
merge245:
    ld hl,(#2970)
    ld a,h
    or a
    jp nz,#2471
    ld a,l
    cp 65
    jp nc,#2471
    or a
    ret z
    ld b,a
    ld a,(#2b00)
    push bc
    rst #28
    pop bc
    xor a
    ld hl,#f400
.id:
    ld (hl),a
    inc hl
    ld (hl),0
    inc hl
    inc a
    djnz .id
    ld hl,0
    ld (#297e),hl
    jp #2377
head245:
    ld de,#2986
    jp key245
