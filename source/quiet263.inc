; A non-firing timer pass is a counted delay, not a sound event.
 ; A firing voice must execute the original CALL including register reads.
thanGroup263:
 ld a,e
 cp #c8
 jp nz,thanPush
 live258 #b8c8,#48af
 ld a,(#476a)
 cp #dd
 jp nz,#48af
 ld a,(#5d3a)
 cp 18
 jp c,#48af
 ld a,(#53b8)
 cp #5f
 jp nz,#48af
 push de
 ld hl,.program
 ld b,.end-.program
.verify:
 ld a,(de)
 cp (hl)
 jr nz,.mismatch
 inc de
 inc hl
 djnz .verify
 pop de
 ld a,(#50)
 push af
 ld a,(#7809)
 rst #28
.next:
 ld hl,#e330
 ld de,#e360
 ld b,3
.test:
 bit 3,(hl)
 jr z,.ok
 ld a,(de)
 dec a
 jp z,.trigger
.ok:
 inc hl
 inc de
 djnz .test
 ; 3 short calls and one longer call, plus the conditional DEC path.
 ld bc,4123
 ld d,253
 ld hl,#e360
 ld a,(#e330)
 call .part
 inc hl
 ld a,(#e331)
 call .part
 inc hl
 ld a,(#e332)
 call .part
 ld a,d
 add a,iyl
 ld iyl,a
 ; Preserve the three nested return words and the outer BC.
 ld hl,(#53b7)
 set 7,h
 exx
 push bc
 ld c,1
 ex af,af'
 dec c
 ex af,af'
 pop bc
 push bc
 exx
 pop de
 dec hl
 ld (hl),d
 dec hl
 ld (hl),e
 dec hl
 ld (hl),#f8
 dec hl
 ld (hl),#f9
 dec hl
 ld (hl),#f8
 dec hl
 ld (hl),#ee
 ld ix,#6324
 exx
 djnz .again
 exx
 dec bc
 dec bc
 dec bc
 dec bc
 dec bc
 call .pay
 ld de,#b8fc
 jr .done
.mismatch:
 pop de
 jp #48af
.again:
 exx
 call .pay
 cp 18
 ld de,#b8c7
 jr c,.done
 debit258 11,1
 jp .next
.done:
 pop af
 rst #28
 jp #4715
.pay:
 ld a,iyh
 sub c
 ld iyh,a
 ld a,(#5d3a)
 sbc a,b
 ld (#5d3a),a
 ret
.part:
 and 8
 ret z
 dec (hl)
 ld a,c
 add a,30
 ld c,a
 inc d
 inc d
 inc d
 ret nc
 inc b
 ret
.trigger:
 pop af
 rst #28
 ld de,#b8c8
 jp #48af
.program:
 db #dd,#21,#21,#63,6,3,#c5,#dd,#cb,15,#5e,#28,#13,#dd,#35,#3f,#20,14
 db #dd,#7e,#42,#dd,#77,#3f,#dd,#7e,#33,#cd,#ac,#f7,#18,6
 db 1,50,0,#cd,#fd,#f8,#c1,#dd,#23,#10,#db,1,80,0,#cd,#fd,#f8
 db #c1,#10,#cb,#c9,4,#0d,#20,#fd,#10,#fb,#c9
.end:
