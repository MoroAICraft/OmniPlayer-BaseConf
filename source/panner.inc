selectpanner: ret
; A = MOD's 4-bit stereo position from T0 for either 8xx or E8x.
; Store it independently of the instrument, 9xx and note restart.
setPan12e:
    ld l,(iy)
    set 3,l
    ld h,high modFx
    ld (hl),a
    ret
; Same 40-byte payload as before. Each nibble chooses one of 16
; levels for that side. The GS panner mixes four voices per stereo pair.
gainPan12e:
    push hl
    ld e,a
    ld d,0
    ld hl,mslevel12a
    add hl,de
    ld e,(hl)
    ld l,(iy)
    set 3,l
    ld h,high modFx
    ld a,(hl)
    rlca
    rlca
    rlca
    rlca
    or e
    ld e,a
    ld hl,panLaw12e
    add hl,de
    ld a,(hl)
    pop hl
    jp gain11.save
setupPan12e:
    ld a,(pan12e)
    or a
    ret z
    ld hl,default12e
    ld de,modFx+8
    ld bc,8
    ldir
    ld a,#c3
    ld (#b962),a
    ld hl,setPan12e
    ld (#b963),hl
    ld a,(mode10)
    cp 4
    jr nz,.wide
    ld a,(route12)
    cp #91
    jr z,.fast
    cp #92
    jr z,.fourms
    ld de,96854-65536
    jr .slow
.fourms:
    ld de,72867-65536
    jr .slow
.fast:
    ld de,48427
    jr .install
.wide:
    ld a,(route12)
    cp #91
    jr z,.neo
    cp #92
    jr z,.multi
    ld de,169494-131072   ; 37500 / 7 Hz
    ld a,2
    jr .carry
.multi:
    ld de,121445-65536     ; use the board's 5:1 divider
.slow:
    ld a,1
.carry:
    ld (startdiv12c+1),a
    jr .install
.neo:
    ld de,72640-65536      ; 12500 Hz
    jr .slow
.install:
    ld (rate12+1),de
    ld a,96
    ld (limit12+1),a
    ld (floor12+1),a
    ret
default12e: db 0,15,15,0,0,15,15,0
panLaw12e: incbin "panlaw.bin"

; Leave the card rendering when all voice parameters are identical.
; A note always retriggers, even with the same instrument and pitch.
changed12e:
    ld a,(fresh12e)
    or a
    jr nz,.change
    ld hl,frame11
    ld de,old12e
    ld b,8
.next:
    ld a,(hl)
    or a
    jr nz,.change
    inc hl
    inc de
    dup 4
    ld a,(de)
    cp (hl)
    jr nz,.change
    inc hl
    inc de
    edup
    djnz .next
    ret
.change:
    xor a
    ld (fresh12e),a
    ld hl,frame11
    ld de,old12e
    ld bc,40
    ldir
    inc a
    ret
fresh12e: db 1
old12e: ds 40
