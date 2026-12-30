 ; One directory snapshot for M: (SD ZC). 246: adjacent only. 247: see cache247.inc.
 ; #7600..#76ff on page 3: active path and five NedoOS headers.
 ; The init fragment at #7700..#7770 is dead after installation.
path246 equ #7600
mark246 equ path246+128
park246 equ #7700
summary246 equ park246+64
length246 equ summary246+8
cursor246 equ length246+4
time246 equ cursor246+2
    assert time246+2 <= enterDir
    assert mark246+110 < #7700
key246:
    push hl
    ld hl,9
    add hl,sp
    ld a,(hl)
    push de
    push ix
    push iy
    call .action
    pop iy
    pop ix
    pop de
    pop hl
    ret
.action:
    cp 'r'
    jr z,.reload
    or a
    ret z
    IF buildDir >= 247
    ; The idle F/H dialogs and a change of focus use resident state.
    cp 'f'
    ret z
    cp 'h'
    ret z
    cp 9
    ret z
    ENDIF
    ; Cursor navigation cannot allocate sound pages. Any other command,
    ; including changing settings, saving, CD and exiting, drops the copy.
    cp #f6
    ret nc
    cp #1c
    jr c,.low
    cp #20
    ret c
.low:
    cp 13
    jp nz,drop246
    ld hl,(#0ab8)
    ld de,#1548
    or a
    sbc hl,de
    jp nz,drop246
    ld a,(#1549)
    call #0a12
    ld de,#154c+51
    add hl,de
    ld a,(hl)
    or a
    ret z
    cp 2
    ret z
    jp drop246
.reload:
    call drop246
    ld a,(#154b)
    or a
    ret nz
    call #0799
    ret nz
    call enterDir
    jp #0ac5
drop246:
    ld a,(held)
    or a
    ret z
    xor a
    ld (held),a
    ld ix,park246
    ld b,64
    jp #2625
checkBlock:
    IF buildDir >= 247
    call page247
    ELSE
    ; The active directory always takes precedence over the parked one.
    ld a,(#2971)
    cp 4
    call nc,drop246
    call #2b50
    ENDIF
    ; A rejected block has already passed through row244. Its totals
    ; must not describe files unavailable in a partial directory.
    push af
    ld hl,totals
    ld de,committed246
    jr nc,.copy
    ex de,hl
.copy:
    ld bc,8
    ldir
    pop af
    ret
committed246: defs 8
stampEntry:
    inc a
    ld (nmark),a
    ld hl,#345e
    ld de,(mptr)
    ld bc,22
    ldir
    ld (mptr),de
    ret
nmark: db 0
mptr: dw 0
begin246:
    ; Only a successful chdir through up/down can use/produce a cache.
    ld a,0
    ld (hit246),a
    ld a,(moveKind)
    ld b,a
    ld a,0
    ld (moveKind),a
    jr nz,.none
    ld a,b
    or a
    jr z,.none
    ld a,(#1348)
    cp 'M'
    jr nz,.none
    IF buildDir >= 247
    ld a,(held)
    or a
    jr z,.maybe
    call validate246
    jr c,.miss              ; another folder, leave the previous list in RAM
    jr nz,.none             ; same name but obsolete or unreadable
    call restore246
    scf
    ret
.none:
    call drop246
    jr .miss
.maybe:
    push bc
    call eligible247
    pop bc
    jr c,.miss
    ELSE
    ld a,(#2bfd)
    or a
    jr nz,.none
    ld a,(held)
    or a
    jr z,.maybe
    cp b
    jr z,.none
    call validate246
    jr nz,.none
    call restore246
    scf
    ret
.none:
    call drop246
    jr .miss
.maybe:
    ld a,(#2971)
    cp 2
    jr c,.miss
    ENDIF
    ld a,(path246)
    cp 'M'
    jr nz,.miss
    ld a,(path246+2)
    cp '/'
    jr nz,.miss
    IF buildDir < 247
    ld a,(nmark)
    cp 5
    jr nz,.miss
    ENDIF
    ld a,b
    call parkDir
.miss:
    xor a
    ld (nmark),a
    ld hl,mark246
    ld (mptr),hl
    ld hl,#1348
    ld de,path246
    ld b,128
.copy:
    ld a,(hl)
    ld (de),a
    or a
    ret z
    inc hl
    inc de
    djnz .copy
    xor a
    ld (path246),a
    ret
parkDir:
    ld (held),a
    xor a
    ld hl,park246
    ld (hl),a
    ld de,park246+1
    ld bc,63
    ldir
    ld ix,park246
    ld b,4
.alloc:
    push bc
    push ix
    ld c,#fc
    call 5
    pop ix
    pop bc
    or a
    jp nz,drop246
    ld (ix),e
    inc ix
    djnz .alloc
    IF buildDir < 247
    call clock
    ld (time246),hl
    ENDIF
    ld hl,totals
    ld de,summary246
    ld bc,8
    ldir
    ld hl,#2970
    ld bc,4
    ldir
    ld hl,(#1549)
    ld (cursor246),hl
    ld hl,#2b04
    ld de,park246+4
    ld bc,60
    ldir
    xor a
    ld hl,#2b04
    ld (hl),a
    ld de,#2b05
    ld bc,59
    ldir
    call transfer246
    ld a,(park246)
    rst #28
    ld hl,path246
    ld de,#f600
    ld bc,256
    ldir
    IF buildDir >= 247
    call storeTitle247
    ENDIF
    jp #103b
transfer246:
    ; Copy only rows and index (never #7600..#7fff of page 3).
    ld ix,#2b00
    ld iy,park246
    ld b,4
.loop:
    push bc
    ld a,(ix)
    rst #20
    ld a,(iy)
    rst #28
    ld hl,#8000
    ld de,#c000
    ld a,(hit246)
    or a
    jr z,.save
    ex de,hl
.save:
    ld bc,#3600
    ldir
    IFDEF withNames
    ; Only the first and third pages have continuation bytes here.
    ; Never transfer the program, the descriptors or Help.
    ld a,ixl
    and 1
    jr nz,.skipNames
    inc h
    inc h
    inc d
    inc d
    ld bc,#800
    ldir
.skipNames:
    ENDIF
    inc ix
    inc iy
    pop bc
    djnz .loop
    jp #103b
validate246:
    IF buildDir >= 247
    ; NC/Z: hit. NC/NZ: invalid. C: different path on the same drive.
    ; The five headers are a fast check. R forces a fresh read.
    ELSE
    ; Check lifetime, full path and five freshly read directory headers.
    ; This prefix does not validate unrelated changes deeper in the list.
    call clock
    ld de,(time246)
    or a
    sbc hl,de
    ld de,1500
    or a
    sbc hl,de
    jr nc,.bad
    ENDIF
    ld a,(park246)
    rst #28
    ld hl,#1348
    ld de,#f600
.path:
    ld a,(de)
    cp (hl)
    IF buildDir >= 247
    jr nz,.other
    ELSE
    jr nz,.bad
    ENDIF
    inc hl
    inc de
    or a
    jr nz,.path
    ld de,#0d8b
    ld c,#cf
    call 5
    or a
    jr nz,.bad
    ld hl,#f680
    ld b,5
.row:
    push hl
    push bc
    ld de,#345e
    ld c,#d0
    call 5
    pop bc
    pop hl
    or a
    jr nz,.bad
    push bc
    push hl
    ld de,#345e
    ld b,9
.fixed:
    ld a,(de)
    cp (hl)
    jr nz,.fail
    inc de
    inc hl
    djnz .fixed
    ld b,13
.name:
    ld a,(de)
    cp (hl)
    jr nz,.fail
    inc de
    inc hl
    or a
    jr z,.next
    djnz .name
.next:
    pop hl
    pop bc
    ld de,22
    add hl,de
    djnz .row
    xor a
    jp #2377
.fail:
    pop hl
    pop bc
.bad:
    ld a,1
    or a
    jp #2377
    IF buildDir >= 247
.other:
    scf
    jp #2377
    ENDIF
restore246:
    IF buildDir >= 247
    ; The outgoing list may own more than four pages. Release its tail
    ; before installing the parked page map. Never release the four fixed
    ; pages, one of which is executing this routine.
    xor a
    ld (#2bfd),a
    ld ix,#2b04
    ld b,60
    call #2625
    ENDIF
    ld a,1
    ld (hit246),a
    ld a,(park246)
    rst #28
    ld hl,#f600
    ld de,path246
    ld bc,256
    ldir
    IF buildDir >= 247
    call loadTitle247
    ENDIF
    call transfer246
    ld hl,park246+4
    ld de,#2b04
    ld bc,60
    ldir
    ld hl,summary246
    ld de,totals
    ld bc,8
    ldir
    ld de,#2970
    ld bc,4
    ldir
    xor a
    ld (held),a
    ld ix,park246
    ld b,4
    call #2625
    call #3529
    call #2bfe
    ld hl,(cursor246)
    ld (#1549),hl
    ld a,5
    ld (nmark),a
    ret
