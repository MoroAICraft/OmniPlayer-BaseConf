; BaseConf: two different layouts supplied by the existing build.
; Only duration validation. The 232 integrator still consumes every event.
    device zxspectrum128
    include "layout255.inc"
total255 equ state+79
entries255 equ total255+1
end255 equ entries255+86*5
cursor255 equ state+4
tempo255 equ state+8
zero255 equ state+73
bad255 equ writer+42
    assert end255<=state+517
; The 517-byte reset initializes total255. Use the retired md_write
; pointer as a cursor, never the counts or progress of the MIDI engine.
    org guard
match255:
    ld a,(state+1)
    or a
    jp z,writer+6
    ld hl,(now+2)
    ld a,h
    or l
    jp nz,bad255
    ld de,(now)
    ld a,d
    or e
    jr nz,.lookup
    ; No conductor tempo yet -> use the 232 default of 500000.
    ; Otherwise +73 retains the LAST effective tick-zero tempo.
    call initial
    ld hl,zero255
    jp cmp255
.lookup:
    ld a,(total255)
    dec a
    cp 86
    jp nc,bad255
    inc a
    ld b,a
    ld hl,(cursor255)
.scan:
    ; Start at the latest event. A conflict at an equal timestamp
    ; is final: an earlier tempo at the same tick is not effective.
    dec hl
    dec hl
    dec hl
    dec hl
    dec hl
    ld a,(hl)
    cp e
    jr nz,.next
    inc hl
    ld a,(hl)
    dec hl
    cp d
    jr nz,.next
    inc hl
    inc hl
    jp cmp255
.next:
    djnz .scan
    jp bad255

    savebin "match255.bin",match255,$-match255
    if now==#5791
    ; Keep the live 54BB -> 49A7..49BF MoonSound size check intact.
    assert $<=#49a7
    org #5931              ; after 232 span, before divide
    endif
cmp255:
    ld de,tempo255
    ld b,3
.byte:
    ld a,(de)
    cp (hl)
    jp nz,bad255
    inc hl
    inc de
    djnz .byte
    ret
    savebin "cmp255.bin",cmp255,$-cmp255
    if now==#5791
    assert $<=#5944
    org #49c1
    endif
; Tail-call after storing the primary tempo. Only ticks in 0..65535
; can be compared, with the upper word checked on BOTH sides.
index255:
    ld hl,(now+2)
    ld a,h
    or l
    ret nz
    ld hl,total255
    ld a,(hl)
    cp 86
    jr nc,.full
    inc (hl)
    jp append255
.full:
    ld (hl),#ff
    ret
guardEnd255:
    assert $<=readVar
    savebin "index255.bin",index255,$-index255
    org finish+#48
append255:
    ld de,(cursor255)
    ld hl,now
    ld bc,2
    ldir
    ld hl,tempo255
    ld c,3
    ldir
    ld (cursor255),de
    ret
    assert $==finish+#60
    savebin "append255.bin",append255,$-append255
