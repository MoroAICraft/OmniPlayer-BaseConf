 DEVICE ZXSPECTRUM128
; Slot 5. The size of each 16 KiB mapping, number of allocated pages
; and remaining samples are independent limits, including split writes.
; B bits 0/1 AY address observed, 2 frame wait, 3 explicit wait,
; 4 short sample delay, 6 dual AY declared.
 ORG #7f31
capture236:
 ld (#5115),hl
 call check236
 jp #435b
check236:
 ld hl,(#7650)
 ld de,50
 or a
 sbc hl,de
 ret nz
 ld hl,(#7660)
 ld e,#cc
 sbc hl,de
 ret nz
 ld hl,(#7662)
 ld de,(#7652)
 ld a,d
 or e
 or h
 or l
 ret nz
 ld bc,(#45e7)
 ld a,b
 or a
 ret nz
 ld de,(#45e5)
 ld a,d
 or a
 jr nz,.begin
 dec c
 ret m
.begin:
 dec d
 ld a,(#4a)
 push af
 push ix
 ld ix,#45e8
 ld a,(#76a3)
 and #40
 ld b,a
 ld hl,#c100
 exx
 ld hl,(#7644)
 ld de,(#7646)
 exx
scan236:
 call read236
 cp #a0
 jp z,write236
 cp #62
 jr z,fixed236
 cp #61
 jp z,long236
 cp #66
 jp nz,short236
 ld a,b
 cp #47
 jr z,valid236
 cp #19
 jr z,valid236
 cp #5b
 jr nz,done236
valid236:
 exx
 ld a,h
 or l
 or d
 or e
 exx
 jr nz,done236
 ld hl,882
 ld (#5115),hl
done236:
 pop ix
 pop af
 rst #20
 ret
read236:
 ld a,d
 or e
 jr nz,.avail
 dec c
 jp m,.end
.avail:
 dec de
 bit 6,h
 jr z,.mapped
 inc ix
 ld a,(#44bd)
 add a,#e9
 cp ixl
 jr z,.end
 ld a,(ix)
 push bc
 rst #20
 pop bc
 res 6,h
.mapped:
 ld a,(hl)
 inc hl
 ret
.end:
 pop hl
 jr done236
fixed236:
 set 2,b
 exx
 ld bc,882
sub236:
 or a
 sbc hl,bc
 jr nc,.ok
 dec de
 bit 7,d
 jr nz,.bad
.ok:
 exx
 jr scan236
.bad:
 exx
 jr done236
limit236:
 ASSERT $<=#8000
 SAVEBIN "main236.bin",capture236,$-capture236
 ORG #75d6
 db "Bad VGM!",0
write236:
 call read236
 rlca
 cp 32
 jp nc,done236
 and 1
 inc a
 or b
 ld b,a
 call read236
 jp scan236
 ASSERT $<=#75f7
 SAVEBIN "write236.bin",#75d6,$-#75d6
 ORG #43de
 db "Unpack failed.",0
long236:
 set 3,b
 call read236
 exx
 ld c,a
 exx
 call read236
 exx
 ld b,a
 jp sub236
 ASSERT $<=#43fd
 SAVEBIN "long236.bin",#43de,$-#43de
 ORG #7394
 db "Loading...",0
short236:
 sub #70
 cp 16
 jp nc,done236
 set 4,b
 inc a
 exx
 ld c,a
 ld b,0
 jp sub236
 ASSERT $<=#73b0
 SAVEBIN "short236.bin",#7394,$-#7394
