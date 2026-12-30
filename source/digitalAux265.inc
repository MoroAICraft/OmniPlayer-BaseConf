; Private transient overlay in the AY loader. This is copied only after
 ; all four windows exist. The original slot is restored before reload.
auxBoost263:
 DISP #6609
 ; Low DE in any voice can use a read-only 64-byte line. The key is
 ; invalidated on every entry to a batch, before any sample is read.
 ; No guest writes inside the batch. Reloads and crossings miss safely.
readDE263:
 push hl
 ex af,af'
lineKey263:
 ld hl,#ffff
 ld a,h
 cp d
 jr nz,.miss
 ld a,l
 xor e
.mask:
 and #c0
 jr z,.ready
.miss:
 ld a,ixl
 cp 8
 jr c,.direct
 ld (lineKey263+1),de
 push bc
 push de
 bit 6,d
 ld a,(#7808)
 jr z,.map
 ld a,(#7809)
.map:
 rst #28
 ld a,d
 or #c0
 ld h,a
 ld a,e
.align:
 and #c0
 ld l,a
.target:
 ld de,#67c0
.length:
 ld bc,64
 ldir
 ld a,(#780b)
 rst #28
 pop de
 pop bc
.ready:
 ld h,#67
 ld a,e
.index:
 or #c0
 ld l,a
 ex af,af'
 ld a,(hl)
 pop hl
 ret
.direct:
 ex af,af'
 pop hl
 jp boostLowDE

 ; 19 character output. Validate the entire instruction sequence
 ; (except the moving text pointer). Never merge a sentinel or wrap.
row263:
 ld hl,#8e22
 or a
 sbc hl,de
 jp nz,screen259
 call fireContext263
 jp nz,#57c5
 ld a,(#5d3a)
 cp 37
 jp c,#57c5
 ld hl,(#53b7)
 ld a,h
 cp #ff
 jp nz,#57c5
 ld a,l
 cp 2
 jp c,#57c5
 ld a,(#8e26)
 sub #d6
 cp 7
 jp nc,#57c5
 push de
 ld hl,.pattern
 ld b,3
 call equal263
 jr nz,.slow
 inc de
 inc de
 ld b,.end-.rest
 call equal263
 jr nz,.slow
 ld hl,(#8e25)
 res 6,h
 ld b,19
.verify:
 inc hl
 ld a,(hl)
 cp #ff
 jr z,.slow
 djnz .verify
 push hl
 ld hl,#610c
 call #44c0
 ld de,#9100
 ld hl,(#8e25)
 res 6,h
 ld b,19
.loop:
 inc hl
 push bc
 push hl
 ld l,(hl)
 ld h,0
 add hl,hl
 add hl,hl
 add hl,hl
 ld bc,#e10c
 add hl,bc
 ld bc,8
 ldir
 pop hl
 pop bc
 djnz .loop
 pop hl
 set 6,h
 ld (#8e25),hl
 ld hl,#d198
 ld (#8e3b),hl
 ld hl,(#53b7)
 res 6,h
 dec hl
 ld (hl),1
 dec hl
 exx
 ld a,c
 ld hl,#d198
 ld de,8
 ld b,0
 exx
 ld (hl),a
 xor a
 add a,a
 ex af,af'
 pop de
 debit258 8982,2
 ld de,#8e51
 jp #4715
.slow:
 pop de
 jp #57c5
.pattern:
 db #13,#c5,#21
.rest:
 db #23,#22,#25,#ce,#7e,#fe,#ff,#28,#28,#6f,#26,0,#29,#29,#29,#11,#0c,#61
 db #19,#11,0,#d1,#3e,8,#ed,#a0,#3d,#20,#fb,#2a,#3b,#ce,#11,8,0,#19
 db #22,#3b,#ce,#c1,#10,#d2
.end:
fireContext263:
 ld a,(#44b1)
 cp #c0
 ret nz
 ld a,(#4715)
 cp #fd
 ret nz
 ld a,(#470b)
 or a
 ret
equal263:
 ld a,(de)
 cp (hl)
 ret nz
 inc hl
 inc de
 djnz equal263
 ret

 ; 152 POP DE / LDI. Use the mapped guest stack as a table. Prove
 ; that all destinations lie in Q1 before writing a single byte.
scatter263:
 call fireContext263
 jp nz,#7f67
 ld hl,#8da4
 sbc hl,de
 jp nz,#7f67
 ld a,(#5d3a)
 cp 25
 jp c,#7f67
 ld hl,(#53b7)
 ld bc,#ce61
 or a
 sbc hl,bc
 jp nz,#7f67
 exx
 ld a,h
 xor #d1
 or l
 exx
 jp nz,#7f67
 push de
 ld hl,.ops
 ld b,8
 call equal263
 pop de
 jp nz,#7f67
 ld hl,#8e62
 ld b,152
.check:
 ld a,(hl)
 and #c0
 cp #40
 jp nz,#7f67
 inc hl
 inc hl
 djnz .check
 ld hl,#4000
 call #44c0
 ld hl,#8e61
 ld bc,#9100
.copy:
 ld e,(hl)
 inc hl
 ld d,(hl)
 inc hl
 set 7,d
 ld a,(bc)
 ld (de),a
 inc c
 ld a,c
 cp 152
 jr nz,.copy
 res 7,d
 inc de
 push de
 ld hl,#cf91
 ld (#53b7),hl
 exx
 pop de
 ld hl,#d198
 ld a,c
 sub 152
 ld c,a
 jr nc,.flags
 dec b
.flags:
 exx
 ex af,af'
 ld a,1
 dec a
 ex af,af'
 debit258 6080,248
 ld de,#8dac
 jp #4715
.ops:
 db #98,#d1,#ed,#a0,#3d,#c2,#a5,#cd
auxEnd263:
 ASSERT $<=#6800 && row263<=#67c0
 ENT
