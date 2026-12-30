    DEVICE ZXSPECTRUM128
    include "abi243.inc"
; gpcat base is loaded at #2250. Allocate the normal four pages FIRST.
; Reuse the tail of the fourth one. Its 256 x 52 bytes and the 256
; index words end at #75ff. #7600..#76ff reserved (Help on page 0).
    org #226b
initDir:
    ld a,(#44)
    push af
    ld a,(#2b03)
    rst #18
    ld de,#3ee1
    ld ix,#7700-#1351
    ld hl,dirEnd-#7700+#1351
    call #3ebb
    jr nz,.bad
    ld hl,(signature)
    ld de,#dc00+buildDir
    or a
    sbc hl,de
    jr nz,.bad
    IFDEF withNames
    call init266
    ELSE
    call initOrig
    ENDIF
    pop af
    rst #18
    xor a
    ret
.bad:
    pop af
    rst #18
    jp #22dc
    IF buildDir >= 246
up246:
    ld a,1
    jr move246
down246:
    ld a,2
move246:
    ld (moveKind),a
    jp #0799
afterUp:
    ld a,0
hit246 EQU afterUp+1
    or a
    jp z,#07d0
    ld a,(#1549)
    ret
    ENDIF
    assert $ <= #22b0
    defs #22b0-$
gateDir:
    ld a,(#44)
    push af
    ld a,(#2b03)
    rst #18
    call enterDir
    pop af
    rst #18
    ret
    IF buildDir >= 246
keyOp:
    push af
keyPushed:
    ld a,(#01f3)
    or a
    jr nz,.skip
    push bc
    ld a,(#44)
    push af
    ld a,(#2b03)
    rst #18
    call key246
    pop af
    rst #18
    pop bc
.skip:
    pop af
    jp #2c69
moveKind: db 0
held: db 0
    ENDIF
    assert $ <= #22dc
    defs #22dc-$
    savebin "gate243.bin",initDir,$-initDir
    IF buildDir >= 246
    org #24a1
keyGate:
    push af
    ld a,h
    cp 2
    jr nz,.normal
    ld a,l
    cp #62
    jr nz,.normal
    pop af
    cp 'r'
    jp z,keyOp
    push af
    ld a,(held)
    or a
    jp nz,keyPushed
.normal:
    pop af
    jp #2c69
    assert $ <= #24c2
    defs #24c2-$
    savebin "key246.bin",#24a1,$-#24a1
    ENDIF
    org #7700
initOrig:
    incbin "install243.bin"
enterDir:
    IF buildDir >= 246
    push ix
    push iy
    call begin246
    jr c,.restored
    ENDIF
    xor a
    ld (phase),a
    ld (batch),a
    ld a,25
    ld (delay),a
    call clock
    ld (last),hl
    IF buildDir >= 244
    IFDEF withNames
    ld b,4
    call #10ea
    ENDIF
    call begin244
    ENDIF
    call #22f1
    IF buildDir >= 247
    call complete247
    ENDIF
    IF buildDir >= 244
    IF buildDir >= 246
.restored:
    pop iy
    pop ix
    ENDIF
    call end244
    ENDIF
    ret
clock:
    ld c,#f1
    jp 5
update:
    ld a,(#01f3)
    or a
    ret nz
    call clock
    ld de,(last)
    push hl
    or a
    sbc hl,de
    ld a,(delay)
    ld e,a
    ld d,0
    or a
    sbc hl,de
    pop hl
    ret c
    ld (last),hl
    ld a,13
    ld (delay),a
    xor a
    ret
readEntry:
    IF buildDir >= 246
    ld a,(nmark)
    cp 5
    call c,stampEntry
    ENDIF
    ld a,(batch)
    inc a
    and 15
    ld (batch),a
    call z,showRead
    ld hl,(#3467)
    ret
showRead:
    call update
    ret nz
    ret c
    ld a,(phase)
    or a
    jr nz,.count
    ld a,1
    ld (phase),a
    call labelColor
    ld hl,readText
    call #0cb5
    ld e,7
    call color
    ld hl,units
    call #0cb5
.count:
    IF buildDir >= 244
    ld hl,(files244)
    ELSE
    ld a,(#4a)
    push af
    ld a,(#358e)
    rst #20
    ld hl,(#8456)
    pop af
    rst #20
    ENDIF
    ld a,27
    jp number
left:
    ld (#297e),hl
    ld a,l
    and 63
    ret nz
    push hl
    call showSort
    pop hl
    ret
showSort:
    call update
    ret nz
    ret c
    ld a,(phase)
    cp 2
    jr z,.pos
    ld a,2
    ld (phase),a
    call labelColor
    ld hl,sortText
    call #0cb5
    ld e,7
    call color
    ld hl,slash
    call #0cb5
    ld hl,(#2970)
    ld a,(#134a)
    or a
    jr z,.root
    dec hl
.root:
    ld a,33
    call number
.pos:
    ld hl,(#2970)
    ld de,(#297e)
    or a
    sbc hl,de
    jr z,.zero
    ld a,(#134a)
    or a
    jr z,.zero
    dec hl
.zero:
    ld a,24
    jp number
labelColor:
    ld a,1
    call position
    ld e,13
color:
    ld a,(#3f3f)
    cp 1
    jr z,.blue
    ld a,e
    and 7
    bit 3,e
    jr z,.keep
    or #40
.keep:
    ld e,a
    jr .set
.blue:
    bit 3,e
    jr z,.gray
    set 6,e
.gray:
    set 3,e
.set:
    ld c,#f7
    jp 5
position:
    ld e,a
    ld d,22
    ld c,#f8
    jp 5
number:
    push hl
    call position
    ld e,15
    call color
    pop hl
    ld de,digits
    ld b,' '
    push ix
    ld ix,powers
    ld a,4
.loop:
    push af
    ld a,'0'-1
    push bc
    ld c,(ix)
    ld b,(ix+1)
.next:
    inc a
    or a
    sbc hl,bc
    jr nc,.next
    add hl,bc
    pop bc
    cp '0'
    jr nz,.nz
    ld a,b
    jr .save
.nz:
    ld b,'0'
.save:
    ld (de),a
    inc de
    inc ix
    inc ix
    pop af
    cp 3
    jr nz,.skip
    inc de
.skip:
    dec a
    jr nz,.loop
    ld a,l
    add a,'0'
    ld (de),a
    pop ix
    ld hl,digits
    jp #0cb5
powers: dw 10000,1000,100,10
digits: db "   000",0
readText: db "Reading...",0
units: db "                       files",0
sortText: db "Sorting...",0
slash: db "                    / ",0
phase: db 0
batch: db 0
delay: db 0
last: dw 0
    include "addon243.inc"
    IFDEF withNames
; Read a second tail into physical directory page 1 at boot only.
; The first #3600 bytes of this page have no data until enumeration.
; #3ebb accepts only a complete read. Keep #44, #4a and the stack ABI.
init266:
    ld a,(#4a)
    push af
    ld a,(#2b01)
    rst #20
    ld de,#3ee1
    ld ix,#b600-(dirEnd-#7700+#1351)
    ld hl,dirEnd-#7700+#1351+nameSize
    call #3ebb
    jr nz,.bad
    ld hl,(#b600+nameSize-2)
    ld de,#bf00+buildDir
    or a
    sbc hl,de
    jr nz,.bad
    pop af
    rst #20
    jp initOrig
.bad:
    pop af
    rst #20
    pop hl
    jp initDir.bad
    ENDIF
signature: dw #dc00+buildDir
dirEnd:
    assert $ <= #8000
    savebin "dir243.bin",#7700,$-#7700
