    DEVICE ZXSPECTRUM128
    include "abi241.inc"
; During a merge the existing 256-node tree uses #2a00. Only immutable
; help STRINGS live there between merges. Park these above the index
; on the first *owned* catalog page, never park code, path or stack.
    org #2471
merge241:
    ld a,(#2b00)
    or a
    jp z,#23a6
    rst #28
    ld hl,#2a00
    ld de,#f600
    ld bc,helpBytes
    ldir
    call #23a6
    ld a,(#2b00)
    rst #28
    ld hl,#f600
    ld de,#2a00
    ld bc,helpBytes
    ldir
    jp #2377
empty241: db "Empty",0
    ASSERT $<=#24a1
    savebin "merge241.bin",merge241,$-merge241
    org #294a
dialog241:
    db 2,#4f,0,17,8,44,5,2,#28,1,20,8
    dw #0d10
    db 2,#4f,1,34,10
say241: dw 0
    db 2,#28,1,27,12
hint241: dw 0
    db 10
back241: db " Esc ",0
    ASSERT $<=#296e
    savebin "dialog241.bin",dialog241,$-dialog241
    org #29e0
choice241: db " Y-Yes      N / Esc-Cancel ",0
    ASSERT $<=#2a00
    savebin "choice241.bin",choice241,$-choice241
    org #2af2
saveTitle:
part241: db "Partial list",0
    ASSERT $<=#2b00
    savebin "title241.bin",saveTitle,$-saveTitle
    org #30df
save241:
    ld a,1
    call check241
    jp c,deny241
    ld (prior241+1),a
    ld hl,new241
    or a
    jr z,.ask
    ld hl,replace241
.ask:
    ld de,choice241
    call dialogShow
.wait:
    call key241
    cp 'y'
    jr z,.yes
    cp 27
    jr z,.no
    cp 'n'
    jr nz,.wait
.no:
    jp #0b1f
.yes:
    xor a
    call check241
    jr c,deny241
prior241:
    cp 0
    jr z,.ok
    or a
    call nz,#118a
    jr failure241
.ok:
    or a
    jr nz,.write
    ld de,#0d10
.create:
    ld c,#44
    call 5
    or a
    jr nz,failure241
    ld a,b
    ld (#1183),a
.write:
    ld a,#ff
    ld (#35d1),a
    ld a,(#1183)
    ld b,a
    call #05ad
    push af,hl
    call #118a
    pop de,bc
    or b
    jr nz,failure241
    ld hl,#0826
    sbc hl,de
    jr nz,failure241
    ld de,#0d10
    call #06ae
    ; A controller may acknowledge writes even when nothing appears.
    ; Re-open the target after a fresh directory read and close it.
    ld a,1
    call check241
    jr c,failure241
    dec a
    jr nz,failure241
    jp #0b1f
failure241:
    ld hl,failed241
deny241:
    ld de,back241
    call dialogShow
    call key241
    jp #0b1f
dialogShow:
    ld (say241),hl
    ld (hint241),de
    ld ix,dialog241
    jp #0b45
; NedoOS open, A=0 (update), never truncate on an open failure.
; File not found (04) is the ONLY reason to try CREATE.
check241:
    ld (.close+1),a
    ld hl,empty241
    ld a,(#35ce)
    or a
    scf
    ret z
    ld hl,part241
    ld a,(partial)
    or a
    scf
    ret nz
    ld de,#0d10
    call #1176
    cp 4
    jr z,.new
    or a
    jr nz,.err
.close:
    ld a,0
    or a
    call nz,#118a
    or a
    jr nz,.err
    inc a
    ret
.err:
    ld hl,failed241
    scf
    ret
.new:
    xor a
    ret
new241: db "Save list?",0
replace241: db "Overwrite?",0
failed241: db "Save failed",0
end241:
    ASSERT $<=#31d1
    savebin "save241.bin",save241,$-save241
