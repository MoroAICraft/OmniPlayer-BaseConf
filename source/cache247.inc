 ; One reusable directory on the same SD. The active list is already the
 ; only copy when it qualifies. Parking it happens on the next navigation.
 ; Don't count directories, device entries or the parent row.
eligible247:
    ld a,(nmark)
    cp 5
    jr nz,.skip
    ld a,(#2bfd)
    or a
    jr nz,.skip
    ld hl,(files244)
    ld de,2049
    or a
    sbc hl,de
    ret
.skip:
    scf
    ret
complete247:
    ld a,(held)
    or a
    ret z
    call eligible247
    ret c
    jp drop246

 ; page237 returns carry and sets Partial on allocation failure and at
 ; 16384 entries. Only the former permits reclaiming RAM and one retry.
page247:
    call #2b50
    ret nc
    ld a,(held)
    or a
    jr z,.reject
    ld a,(#2971)
    cp 64
    jr nc,.reject
    call drop246
    xor a
    ld (#2bfd),a
    jp #2b50
.reject:
    scf
    ret
; Only park lists from a successful open and normal end of enumeration.
; #22ee is reached once per cold scan. A validation read does not use it.
open247:
    call 5
    ld (openResult247),a
    ret
openResult247: db 0
endCode247:
    ; The SD implementation on the NedoOS stand reports #04 at EOF.
    ; Unknown end codes disable parking without changing the normal list.
    cp 4
    jr nz,.skip
    ld a,(openResult247)
    or a
    jp z,#110f
.skip:
    xor a
    ld (nmark),a
    jp #110f

; #27e5 keeps the last short path (#325e) and its display text (#335e).
; A name containing '~' otherwise causes a second walk from the SD root.
; Page zero of the backup is private until transfer246 releases it.
; #f600..#f6ff holds the path and headers; #f700..#f7ff is free.
storeTitle247:
    xor a
    ld (#f700),a
    ld hl,path246
    ld de,#325e
    ld b,a
.same:
    ld a,(de)
    cp (hl)
    ret nz
    cp '~'
    jr nz,.keep
    inc b
.keep:
    inc hl
    inc de
    or a
    jr nz,.same
    ld a,b
    or a
    ret z
    ld hl,#335e
    ld de,#f700
    ld bc,256
    ldir
    ret
loadTitle247:
    ; Called only for a validated hit. Ignore missing or unterminated titles.
    ld a,(#f700)
    cp 'M'
    ret nz
    ld hl,#f700
    ld bc,256
    xor a
    cpir
    ret nz
    ld hl,#f700
    ld de,#335e
    call .string
    ld hl,path246
    ld de,#325e
.string:
    ld a,(hl)
    ldi
    or a
    jr nz,.string
    ret
