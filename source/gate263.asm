; NedoOS #6887 enters with HL:DE=18. Keep the 32-bit loader and all
 ; 3 range checks. #6609 resolves a signed offset, #7812 is sticky.
 DEVICE ZXSPECTRUM128
 ORG #6808
head263:
 ld hl,(#7825)
 ld a,h
 or l
 jr nz,.ok
 ld hl,(#7823)
 ld a,h
 or a
 jr nz,.ok
 ld a,l
 cp 20
 jp c,bad263
.ok:
 ld de,0
.loop:
 push de
 ld hl,0
 call #64ee
 pop de
 ld hl,#6d70
 add hl,de
 cp (hl)
 jp nz,bad263
 inc e
 bit 3,e
 jr z,.loop
 ld e,9
 ld hl,0
 call #64ee
 cp 4
 jp nc,bad263
 jr #685a
add263:
 ex de,hl
 add hl,bc
 ex de,hl
 ret nc
 inc hl
 ret
descA263:
 db 0,0,#a2,#ce,0,#1b,#a2,#ce,#01,#b8
 dw #3d5d,#7a06
headend263:
 ASSERT $<=#685a
 ds #685a-$,0
 SAVEBIN "head263.bin",head263,$-head263
 ORG #6887
directory263:
 call #6609
 ld a,(#7832)
 ld c,a
 ld b,0
 sla c
 rl b
 sla c
 rl b
 call add263
 push hl
 push de
 ld bc,4
 call room263
 jp c,bad263
 call #6609
 ld (ix-22),e
 ld (ix-21),d
 ld (ix-20),l
 ld (ix-19),h
 pop de
 pop hl
 ld bc,2
 call field263
 ld (ix-16),e
 ld (ix-15),d
 ld (ix-14),l
 ld (ix-13),h
 ld bc,14
 call room263
 jp c,bad263
 push hl
 push de
 ld bc,10
 call field263
 ld (ix-12),e
 ld (ix-11),d
 ld (ix-10),l
 ld (ix-9),h
 ld bc,6
 call room263
 jp c,bad263
 pop de
 pop hl
 ld bc,12
 call field263
 ld (ix-8),e
 ld (ix-7),d
 ld (ix-6),l
 ld (ix-5),h
 ld a,(#7812)
 or a
 jr z,title263
bad263:
 ld de,1
 jp #6d6b
title263:
 ld e,(ix-22)
 ld d,(ix-21)
 ld l,(ix-20)
 ld h,(ix-19)
 ld bc,#7841
.letter:
 push bc
 push hl
 push de
 call #64ee
 pop de
 pop hl
 pop bc
 or a
 jr z,.end
 ld (bc),a
 ld a,(#7812)
 or a
 jr nz,.end
 inc de
 ld a,d
 or e
 jr nz,.same
 inc hl
.same:
 inc c
 ld a,c
 cp #71
 jr c,.letter
.end:
 xor a
 ld (bc),a
 ld e,(ix-16)
 ld d,(ix-15)
 ld l,(ix-14)
 ld h,(ix-13)
 ld bc,4
 call add263
 push hl
 push de
 ld bc,4
 call add263
 call #65eb
 ld (#7827),de
 pop de
 pop hl
 call #65eb
 jp #6a53
room263:
 push hl
 push de
 call add263
 or a
 ld b,h
 ld c,l
 ld hl,(#7823)
 sbc hl,de
 ld hl,(#7825)
 sbc hl,bc
 pop de
 pop hl
 ret
 ; Called by command 33h only, in the unbound loader. Original
 ; scan257 continues unchanged on unknown input. Z=1 exits scan,
 ; CY=1 for a positive recognition, CY=0 for invalid block pointer.
selected263:
 push hl
 ld de,12
 call #eef3
 pop de
 jr c,.table
 xor a
 ret
.table:
 push hl
 ex de,hl
 call prove263
 pop hl
 ret
prove263:
 ; Only one source page, and one complete code block. Points and block
 ; table use the same validated raw offsets as the rest of the scanner.
 ld a,(#7824)
 cp #40
 jp nc,.no
 push de
 ld de,10
 call #eef3
 pop de
 jp nc,.no
 push de
 ld de,6
 call #ef19
 pop de
 jp nc,.no
 push de
 set 7,h
 inc hl
 inc hl
 ld a,(hl)
 dec hl
 dec hl
 ld de,descA263
 cp #a2
 jr z,.points
 ld de,descR263
.points:
 ld b,6
 call .equals
 pop hl
 ret nz
 push de
 ld de,8
 call #ef19
 pop de
 jr nc,.no
 set 7,h
 ld b,4
 call .equals
 ret nz
 dec hl
 ld c,(hl)
 dec hl
 ld b,(hl)
 inc hl
 inc hl
 push de
 push bc
 res 7,h
 push hl
 inc hl
 inc hl
 call #ef0b
 pop hl
 ld a,b
 or c
 jr nz,.fail
 call #eef6
 pop de
 jr nc,.pop
 call #ef19
 jr nc,.pop
 ld b,d
 ld c,e
 set 7,h
 ld de,0
 ld iy,0
.loop:
 ; Order-sensitive pair of 16-bit accumulators over the whole block.
 ; The high feedback bit perturbs the running value before the sum.
 ex de,hl
 add hl,hl
 jr nc,.nextbyte
 ld a,l
 xor #2d
 ld l,a
.nextbyte:
 ex de,hl
 ld a,(hl)
 inc hl
 xor e
 ld e,a
 add iy,de
 dec bc
 ld a,b
 or c
 jr nz,.loop
 pop hl
 ld a,(hl)
 xor e
 ret nz
 inc hl
 ld a,(hl)
 xor d
 ret nz
 inc hl
 ld a,(hl)
 xor iyl
 ret nz
 inc hl
 ld a,(hl)
 xor iyh
 ret nz
 scf
 ret
.fail:
 pop hl
.pop:
 pop hl
.no:
 or 1
 ret
.equals:
 ld a,(de)
 cp (hl)
 ret nz
 inc hl
 inc de
 djnz .equals
 ret
descR263:
 db 0,0,#9e,#90,0,#1b,#9d,#75,#11,#7b
 dw #b6ae,#6631
field263:
 call add263
 jp #6609
end263:
 ASSERT $<=#6a53
 ds #6a53-$,0
 SAVEBIN "directory263.bin",directory263,$-directory263
