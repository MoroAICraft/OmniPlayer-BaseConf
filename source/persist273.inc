; Page 1 of the four permanent directory pages. This tail never owns
; index entries, Help, name continuations or cache data. Entry is via
; #10EA, which saves the mapping at #50. No page allocations or IRQ code.
; The gateway restores AF: return status in H (0 = success).
persist273:
    cp 7
    jr z,.write
    cp 8
    jr nz,.options
    ld a,(#2bfd)          ; keep save241 guards across a directory refresh
    or a
    jr nz,.result
    ld a,(#35ce)
    or a
    jr nz,.check
    inc a
    jr .result
.check:
    ld de,#0d10           ; manual playlist.gpl after the directory refresh
    call compare273
    jr .result
.write:
    call write273         ; handle opened by save241, already confirmed
    jr .result
.options:
    ld a,(#35ce)
    or a
    jp z,empty273
    ld a,#ff              ; canonical saved flag, as in #0581
    ld (#35d1),a
    ld c,#ea              ; same NedoOS application directory as #12A9
    call 5
    ld de,#0d0d           ; gp/playlist.gpl, independent of manual S
    call compare273
    jr z,.saved           ; unchanged list on a read-only card is safe
.store:
    ld de,#0d0d
    xor a
    call #1176
    or a
    jr z,.update
    cp 4                  ; only a missing file permits CREATE
    jr nz,.failed
    ld de,#0d0d
    ld c,#44
    call 5
    or a
    jr nz,.failed
    ld a,b
    ld (#1183),a
.update:
    call write273
    jr nz,.failed
    ld de,#0d0d
    call compare273
    jr nz,.failed
.saved:
    xor a
    ld (#0577),a          ; #12BF must not write again after page release
    jr .result
.failed:
    call #0799            ; original drive and directory before redraw
    ld a,#ff
    ld (#0577),a
    or a
.result:
    ld h,0
    ret z
    inc h
    ret
write273:
    ld a,#ff
    ld (#35d1),a
    ld a,(#1183)
    ld b,a
    call #05ad
    push af,hl
    call #118a
    pop de,bc
    or b
    ret nz
    ld hl,#0826
    sbc hl,de
    ret

; The GPL image is exactly the #0826 bytes consumed by #0763.
; Compare all bytes including names and inactive slots, not just the count.
compare273:
    ld a,1
    call #1176
    or a
    ret nz
    ld hl,#35cc
    ld b,4
.loop:
    push bc
    ld bc,512
    call read273
    pop bc
    jr nz,.close
    djnz .loop
    ld bc,#26
    call read273
.close:
    push af
    call #118a
    pop bc
    or b
    ret
read273:
    push hl,bc
    ld h,b
    ld l,c
    ld de,buffer273
    call #1182
    pop bc
    or a
    jr nz,.bad
    sbc hl,bc
    jr nz,.bad
    pop hl
    ld de,buffer273
.next:
    ld a,(de)
    cp (hl)
    jr nz,.diff
    inc de
    inc hl
    dec bc
    ld a,b
    or c
    jr nz,.next
    ret
.bad:
    pop hl
.diff:
    ld a,1
    or a
    ret
; An initially empty list must not lock Options on a read-only card.
; A cleared list must not silently resurrect persisted entries on reload.
; The normal loader accepts version #0001, with count in byte two.
empty273:
    ld c,#ea
    call 5
    ld de,#0d0d
    ld a,1
    call #1176
    or a
    jr z,.header
    cp 4
    jp z,persist273.result  ; no previous file, use original empty path
    jp persist273.failed
.header:
    ld de,buffer273
    ld hl,3
    call #1182
    push af,hl
    call #118a
    pop hl,bc
    or b
    jp nz,persist273.failed
    ld de,3
    sbc hl,de
    jp nz,persist273.failed
    ld hl,(buffer273)
    dec hl
    ld a,h
    or l
    jp nz,persist273.failed
    ld a,(buffer273+2)
    or a
    jp z,persist273.saved    ; already empty, no need to write
    jp persist273.store      ; replace earlier contents, verify as usual
buffer273 equ #fd00
end273:
    assert $+2 <= buffer273
    assert buffer273+512 <= #ff00
