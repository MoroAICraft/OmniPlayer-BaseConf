    DEVICE ZXSPECTRUM128
    org #10e8
    jr #10fa
gate:
    ld a,(#50)
    push af
    push bc
    ld a,(#2b01)
    rst #28
    pop bc
    call entry
    pop af
    rst #28
    ret
    assert $==#10fa
    savebin "nameGate.bin",#10e8,$-#10e8
    org #a75
draw:
    ld b,1
    call gate
    jr #a89
idle:
    ; #01f2 loads playing state. Never intercept the self-checking
    ; YM host CALL at #01fd. No paging on the music branch.
    or a
    jp nz,#01f7
    ld b,3
    call gate
    jp #01fd
    defs #a89-$
    savebin "nameRow.bin",draw,$-draw
    org #f600
entry:
    push ix
    push iy
    call execute
    pop iy
    pop ix
    ret
execute:
    ld a,b
    cp 7
    jp nc,persist273
    or a
    jp z,pack
    dec a
    jp z,drawGP
    dec a
    jp z,footer
    dec a
    jp z,ticker
    dec a
    cp 1
    jp z,drawUI
    jp nc,title
    xor a
    ld (page),a
    ld (offset),a
    ld (offset+1),a
    ld (armed),a
    ret
; Directory page 1 tail holds this program, page 3 holds the directory
; engine. Only #3800..#3fff of already-owned pages 0,2,4..63 are used
; for the middle bytes. No extra allocation or I/O. Pointers stay with
; records through the sort. Page 0 Help ends below #3800.
page: db 0
offset: dw 0
map:
    or a
    jr z,.ready
    inc a
    cp 2
    jr z,.ready
    inc a
.ready:
    cp 64
    jr nc,.bad
    ld l,a
    ld h,#2b
    ld a,(hl)
    or a
    jr z,.bad
    push bc
    rst #20
    pop bc
    or a
    ret
.bad:
    scf
    ret
; First 26 bytes kept for F. +26..29 tail, +30..33 unsigned size,
; +34..35 reference, +36 marker|upper page bit|length, +37 NUL.
; Only records above 26 use this. DE points at byte 37.
pack:
    ld hl,26-37
    add hl,de
    push hl
    pop ix
    ld hl,(#345e)
    ld (ix+4),l
    ld (ix+5),h
    ld hl,(#3460)
    ld (ix+6),l
    ld (ix+7),h
    ld hl,#3474+26
    ld bc,38
    xor a
    cpir
    ld a,63
    sub c
    cp 64
    jr c,.len
    ld a,63
.len:
    ld (ix+10),a
    set 7,(ix+10)
    push ix
    pop de
    ld hl,#3474+26
    cp 31
    jr nc,.tail
    sub 26
    ld c,a
    ld b,0
    ldir
    ret
.tail:
    sub 30
    ld c,a
    ld b,0
    add hl,bc
    push bc
    ld bc,4
    ldir
    pop bc
    ld hl,(offset)
    add hl,bc
    ld a,(page)
    ld d,a
    ld a,h
    cp 8
    jr c,.space
    inc d
    ld h,b
    ld l,c
.space:
    push hl
    push de
    ld a,(#4a)
    push af
    ld a,d
    call map
    jr c,.no
    pop af
    pop de
    pop hl
    push af
    ld a,d
    ld (page),a
    ld (offset),hl
    or a
    sbc hl,bc
    push ix
    push hl
    ld de,#b800
    add hl,de
    ex de,hl
    ld hl,#3474+26
    ldir
    pop hl
    pop ix
    pop af
    rst #20
    ld a,(page)
    bit 5,a
    jr z,.low
    set 6,(ix+10)
.low:
    rlca
    rlca
    rlca
    and #f8
    or h
    ld (ix+8),l
    ld (ix+9),a
    ret
.no:
    pop af
    pop de
    pop hl
    ld (ix+10),#80
    ret

; Expand only the visible rows. IX is always a viewport address.
expand:
    push ix
    pop hl
    ld de,name
    ld bc,26
    ldir
    ld a,(ix+36)
    and 63
    ld (length),a
    or a
    jr z,fallback
    cp 31
    jr nc,.read
    sub 26
    ld c,a
    ldir
    ret
.read:
    sub 30
    ld c,a
    ld a,(#4a)
    ld (prior),a
    ld l,(ix+34)
    ld a,(ix+35)
    and 7
    ld h,a
    add hl,bc
    bit 3,h
    jr nz,fallback
    ld a,(ix+35)
    rrca
    rrca
    rrca
    and 31
    bit 6,(ix+36)
    jr z,.go
    add a,32
.go:
    call map
    jr c,fallback
    ld l,(ix+34)
    ld a,(ix+35)
    and 7
    or #b8
    ld h,a
    ldir
    ld a,(prior)
    rst #20
    jr tail
fallback:
    ld a,32
    ld (length),a
    ld a,'.'
    ld (de),a
    inc de
    ld (de),a
    inc de
tail:
    push ix
    pop hl
    ld bc,26
    add hl,bc
    ld bc,4
    ldir
    ret

; Decimal, no signed arithmetic. Rebuild only long rows.
size:
    bit 7,(ix+51)
    jr nz,.file
    ld hl,folder
    ld de,line+32
    ld bc,5
    ldir
    ld a,31
    ret
.file:
    ld l,(ix+30)
    ld h,(ix+31)
    ld e,(ix+32)
    ld d,(ix+33)
    ld iy,line+36
    ld c,35
.again:
    ld b,32
    xor a
.loop:
    add hl,hl
    rl e
    rl d
    rla
    cp 10
    jr c,.next
    sub 10
    inc l
.next:
    djnz .loop
    add a,'0'
    ld (iy),a
    dec iy
    ld a,d
    or e
    or h
    or l
    ld a,c
    ret z
    dec c
    jr .again
folder: db "(DIR)"
prepare:
    ld a,(ix+36)
    bit 7,a
    jr z,.ordinary
    cp #ff
    jr z,.ordinary
    call expand
    call clear
    call size
    ld b,a
    ld a,(length)
    cp b
    jr c,.whole
    jr z,.whole
    ld a,b
    ld (width),a
    jr fit
.whole:
    ld (width),a
    jr copy
.ordinary:
    push ix
    pop hl
    ld de,line
    ld bc,38
    ldir
    ld a,26
    ld (width),a
    xor a
    ld (length),a
    ret
clear:
    ld hl,line
    ld de,line+1
    ld bc,37
    ld (hl),32
    ldir
    ret
fit:
    sub 10
    ld hl,name
    ld de,line
    ld b,0
    ld c,a
    ldir
    ld a,'.'
    ld (de),a
    inc de
    ld (de),a
    inc de
    ld hl,name-8
    ld a,(length)
    ld c,a
    add hl,bc
    ld c,8
    ldir
    ret
copy:
    ld c,a
    ld b,0
    ld hl,name
    ld de,line
    ldir
    ret

drawUI:
    ld a,(#84d2+1)
    cp #15
    ld b,38
    jp nz,#83d8
    ld a,(#84d6)
    ld c,a
    jp left
drawGP:
    push hl
    ld a,h
    cp #23
    jr nc,.right
    call left
    jr .restore
.right:
    ld b,38
    call emit
.restore:
    pop hl
    ld de,52
    add hl,de
    ret
left:
    push hl
    pop ix
    push bc
    call prepare
    pop bc
    ld hl,line
    ld a,(#0a22)
    cp c
    jr z,plain
    bit 7,(ix+51)
    jr z,plain
    ld a,(width)
    ld e,a
    ld d,0
    add hl,de
.trim:
    dec hl
    dec e
    ld a,(hl)
    cp 33
    jr nc,.ext
    ld a,e
    or a
    jr nz,.trim
    jr plain
.ext:
    ld b,4
.scan:
    ld a,(hl)
    cp '.'
    jr z,.dot
    dec hl
    dec e
    jr z,plain
    djnz .scan
    jr plain
.dot:
    ld a,4
    sub b
    inc a
    cp 3
    jr c,plain
    ld h,a
    ld a,e
    or a
    jr z,plain
    add a,h
    cp 39
    jr nc,plain
    push af
    ld b,e
    ld c,h
    ld hl,line
    call emit
    ld a,(#3f3f)
    cp 1
    ld e,#45
    jr nz,.shade
    ld e,#4d
.shade:
    call color
    ld b,c
    call emit
    ld e,#0f
    call color
    pop de
    ld a,38
    sub d
    ret z
    ld b,a
    jp emit
plain:
    ld hl,line
    ld b,38
emit:
    ld a,(hl)
    or a
    jr nz,.go
    ld a,32
.go:
    push bc
    push hl
    rst #10
    pop hl
    pop bc
    inc hl
    djnz emit
    ret
color:
    push bc
    push hl
    ld d,0
    ld c,#f7
    call #3f00
    pop hl
    pop bc
    ret
title:
    ld a,h
    cp #23
    jp nc,#0cb5
    push hl
    pop ix
    bit 7,(ix+36)
    jp z,#0cb5
    call makeFooter
    ld hl,line
    ld b,38
    jp emit
makeFooter:
    call prepare
    ld a,(width)
    ld b,a
    ld a,(length)
    cp b
    ret c
    ret z
    call clear
    ld a,(length)
    cp 39
    jp c,copy
    ld a,38
    jp fit
footer:
    xor a
    ld (armed),a
    ld (current),hl
    push hl
    pop ix
    call makeFooter
    ld a,(length)
    cp 39
    jp c,plain
    sub 38
    ld (maximum),a
    xor a
    ld (shift),a
    ld hl,name
    ld de,scroll
    ld bc,64
    ldir
    ; Keep .xx or .xxx in a fixed position as the title moves.
    ld a,(length)
    ld c,a
    ld hl,scroll
    add hl,bc
    ld b,4
    ld a,38
.scan:
    dec hl
    dec a
    ld c,a
    ld a,(hl)
    cp '.'
    jr z,.found
    ld a,c
    djnz .scan
    ld c,38
.found:
    ld a,c
    ld (span),a
    ld a,65
    call waitTicks
    jp plain
waitTicks:
    ld (armed),a
    ld c,#f1
    call 5
    ld (last),hl
    ret
ticker:
    ld a,(armed)
    or a
    ret z
    ld a,(#154b)
    or a
    ret nz
    ld a,(#1548)
    or a
    jr z,stop
    ld a,(#1549)
    call #a12
    ld de,#154c
    add hl,de
    ld de,(current)
    or a
    sbc hl,de
    jr nz,stop
    ld c,#f1
    call 5
    ld de,(last)
    or a
    sbc hl,de
    ld a,(armed)
    ld e,a
    ld d,0
    or a
    sbc hl,de
    ret c
    ld hl,scroll
    ld a,(shift)
    ld e,a
    ld d,0
    add hl,de
    ld a,(span)
    ld c,a
    ld b,0
    ld de,line
    ldir
    ld a,(maximum)
    ld c,a
    add hl,bc
    ld a,(shift)
    ld c,a
    or a
    sbc hl,bc
    ld a,(span)
    ld c,a
    ld a,38
    sub c
    jr z,.nodot
    ld c,a
    ldir
.nodot:
    ld e,#4f
    call color
    ld de,#1601
    ld c,#f8
    call 5
    call plain
    ld a,(maximum)
    ld hl,shift
    cp (hl)
    jr z,stop
    inc (hl)
    ld a,10
    jp waitTicks
stop:
    xor a
    ld (armed),a
    ret
last: dw 0
current: dw 0
maximum: db 0
span: db 0
shift: db 0
length: db 0
width: db 0
armed: db 0
prior: db 0
name: defs 64
scroll: defs 64
line: defs 38
    include "persist273.inc"
    include "nameVersion.inc"
    dw #bf00+nameVersion
limit:
    assert $ <= #ffff
    savebin "names266.bin",entry,$-entry
