 ; Find reachable patterns only. The sample start and the file length
 ; have been verified at this point. Page zero holds the order list.
prepan:
 ld a,(mode10)
 cp 4
 jp z,.start
 ; Count a pattern once even if it is repeated in many orders.
 ld hl,seenPan
 ld de,seenPan+1
 ld bc,127
 ld (hl),0
 ldir
 ld a,(#c3b6)
 ld b,a
 ld ix,#c3b8
.scan:
 xor a
 call rt_map3
 ld e,(ix+0)
 inc ix
 ld d,0
 ld hl,seenPan
 add hl,de
 bit 0,(hl)
 jr nz,.used
 set 0,(hl)
 push bc
 ld d,0
 ld a,(mode10)
 ld b,a
 ld hl,0
.offset:
 add hl,de
 djnz .offset
 ld a,h
 ld h,l
 ld l,0
 ld de,1086
 add hl,de
 adc a,0
 call seek11
 ld a,(mode10)
 ld c,a
 ld de,4
.page:
 ld b,64
.cell:
 ld a,(hl)
 and 15
 cp 8
 jr z,.yes
 cp 14
 jr nz,.next
 inc hl
 ld a,(hl)
 dec hl
 and #f0
 cp #80
 jr z,.yes
.next:
 add hl,de
 jr nc,.step
 ld a,(cur11)
 inc a
 ld (cur11),a
 push bc
 call rt_map3
 pop bc
 ld hl,#c002
.step:
 djnz .cell
 dec c
 jr nz,.page
 pop bc
.used:
 djnz .scan
 xor a
 jp rt_map3
.yes:
 pop bc
.start:
 ld (pan12e),a
 ld de,filename
 call #0e13
 or a
 jp nz,missing
 ld a,b
 ld (handle),a
 ld hl,#4000
 ld de,0
 ld c,#4a
 call 5
 or a
 jr nz,.close
 ld a,(handle)
 ld b,a
 ld de,#9000
 ld hl,#2000
 ld c,#48
 call 5
.close:
 push af
 push hl
 ld a,(handle)
 ld b,a
 ld c,#45
 call 5
 pop hl
 pop af
 or a
 jp nz,missing
 ld de,#2000
 sbc hl,de
 jp nz,missing
 xor a
 jp rt_map3
