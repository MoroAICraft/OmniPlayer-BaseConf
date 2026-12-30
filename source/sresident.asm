 DEVICE ZXSPECTRUM128
 ORG #b287
image:
 DISP #7927
; Select by file page number, never by arithmetic on a physical bank.
; Bank zero holds the modified S3M header. Read it afresh if needed.
beginLoad:
 xor a
 ld (direct),a
 ; Restore the same 128 descriptors as a cold driver between tracks.
 ; #4159 owns the unmodified copy of #6f6d made by #4073.
 ld a,(#4159)
 rst #20
 ld hl,#808e
 ld de,#6ffb
 ld bc,#600
 ldir
 ld a,(#6faf)
 ret
point12d:
 ld a,d
 or a
 jr nz,.file
 ld a,e
 cp 5
 jr nc,.file
 add a,a
 add a,a
 ld b,a
 ld a,h
 rlca
 rlca
 and 3
 add a,b
 jr z,.file
 ld b,a
 ld a,(#42e1)
 cp b
 jr z,.file
 jr c,.file
 res 6,h
 set 7,h
 ld a,b
 jr own
.file:
 ld a,(direct)
 or a
 jr nz,seek
 ld a,(#546f)
 bit 6,a
 jr nz,seek
 call #53c3
 ld hl,(#546e)
 ret
seek:
 push hl
 push de
 ld a,(#6faf)
 rst #20
 xor a
 ld (direct),a
 pop de
 pop hl
 call #540a
 ld hl,#ffff
 ret
own:
 ld (direct),a
 add a,6
 push hl
 ld l,a
 ld h,#44
 ld a,(hl)
 rst #20
 pop hl
 ret
direct: db 0
refill12d:
 ld a,(direct)
 or a
 jp z,#5422
 inc a
 push bc
 push de
 ld b,a
 ld a,(#42e1)
 cp b
 jr z,.outside
 jp c,#6d20
 ld hl,#8000
 ld a,b
 call own
 jr .ret
.outside:
 ld h,b
 ld l,0
 ld de,0
 srl h
 rr l
 srl h
 rr l
 ld e,h
 ld h,l
 ld l,0
 call seek
 call #5422
.ret:
 pop de
 pop bc
 ret
tune12d:
 ld a,h
 or l
 jp z,#6d20
 jp #5d18
wrap:
 ld a,#ff
 ld (#6fae),a
 xor a
 ld hl,#c060
 jp #5b7e
 include "sram.inc"
 include "stimer.inc"
 include "modstage.inc"
residentEnd:
 ASSERT $ < #8000
 ENT
 SAVEBIN "resident.bin",image,$-image
 include "supload.inc"
 SAVEBIN "upload.bin",#5569,#5696-#5569
