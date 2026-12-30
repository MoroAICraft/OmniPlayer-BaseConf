; ZXAYEMUL. BaseConf 260 retains the 259 paths with private, mutually exclusive bindings.
 ; 263. Scratch B789..B7DB is above the saved loader B000..B666.
 ; All bindings, work areas, selectors and registers here are BaseConf 257.
 ; The bank switch via RST 28h consumes BC. No linear page arithmetic.
test258:
 ld hl,(#782b)
 ld de,#c003
 or a
 sbc hl,de
 jp nz,try258
 call av258
 ld a,(#6800)
 cp #3a
 ret z
try258:
 ld hl,(#f8fe)
 ld de,#200d
 or a
 sbc hl,de
 jr nz,.ch
 ld bc,#f8c5
 ld iy,#3f
 call tag258
 dd #21352136
 jp z,setThan
.ch:
 ld hl,(#f8a9)
 ld de,#28a7
 or a
 sbc hl,de
 jr nz,.arc
 ; Both engines share the instructions. Ignore the sync flag and audio.
 ld bc,#f8a9
 ld iy,#49
 call tag258
 dd #ce0b531a
 jr nz,.arc
 ld bc,#fa3a
 ld iy,#38
 call tag258
 dd #12d138ee
 jp z,setChase
.arc:
 ld hl,(#c90a)
 ld de,#200d
 or a
 sbc hl,de
 jr nz,.tdm
 ld bc,#c890
 ld iy,#ba
 call tag258
 dd #b6fae64d
 jp z,setArc
.tdm:
 ld hl,(#fe47)
 ld de,#083e
 or a
 sbc hl,de
 jr nz,.boost
 ld bc,#fdf2
 ld iy,#20d
 call tag258
 dd #f254cbaf
 jp z,setTdm
.boost:
 ld hl,(#f989)
 ld de,#0826
 or a
 sbc hl,de
 jp nz,tryWait
 ; Fingerprint just the loop. Normalise six step operands and three
 ; sample restart pointers in private scratch, never in the guest.
 ld hl,#f989
 ld de,#b789
 ld bc,#53
 ldir
 xor a
 ld (#b790),a
 ld (#b79a),a
 ld (#b7a6),a
 ld (#b7b0),a
 ld (#b7bb),a
 ld (#b7c5),a
 ld hl,0
 ld (#b7ce),hl
 ld (#b7d3),hl
 ld (#b7d8),hl
 ld bc,#b789
 ld iy,#53
 call tag258
 dd #7ad5be45
 jp z,setBoost
 jp tryWait
tag258:
 ; Compute standard CRC32 over a small, fixed, bounded code range.
 ; Match all four bytes against the identifier after the call.
 push iy
 ld l,#ff
 ld d,l
 ld e,l
 ld ixh,#ff
.loop:
 ld a,(bc)
 xor l
 ld l,a
 ld h,#84
 ld a,e
 xor (hl)
 ex af,af'
 inc h
 ld a,d
 xor (hl)
 ld e,a
 inc h
 ld a,ixh
 xor (hl)
 ld d,a
 inc h
 ld a,(hl)
 ld ixh,a
 ex af,af'
 ld l,a
 inc bc
 dec iy
 ld a,iyl
 or iyh
 jr nz,.loop
 pop iy
 ld c,l
 pop hl
 ld a,(hl)
 xor c
 ld b,a
 inc hl
 ld a,(hl)
 xor e
 and b
 ld b,a
 inc hl
 ld a,(hl)
 xor d
 and b
 ld b,a
 inc hl
 ld a,(hl)
 xor ixh
 and b
 inc hl
 inc a
 jp (hl)
 ; The VM fetches the first instruction, updates R and debits its cost.
 ; All fast paths rejoin 4715 with the exact next PC and a positive
 ; remaining budget. The ordinary interpreter handles the last fragment.
 ; (5D3A-1):IYH holds remaining T-1. Never step over its wrap.
 ; A=opcode and DE points past the opcode on entry. Z means a live VM.
 MACRO live258 addr,fallback
 ld a,d
 cp high addr
 jp nz,fallback
 ld a,e
 cp low addr
 jp nz,fallback
 ld a,(#44b1)
 cp #c0
 jp nz,fallback
 ld a,(#4715)
 cp #fd
 jp nz,fallback
 ENDM
 ; preserve tick residue and add M1 count to low 7 bits as in slot 13
 MACRO debit258 cycles,fetches
 ld a,iyl
 add a,fetches
 ld iyl,a
 ld a,iyh
 sub low (cycles)
 ld iyh,a
 ld a,(#5d3a)
 sbc a,high (cycles)
 ld (#5d3a),a
 ENDM
setThan:
 ld hl,#8880
 ld (#56a4),hl
 ld hl,srcThan
 ld de,#6800
 ld bc,thanLimit-#6800
 ldir
 ld hl,thanGroup263
 ld (#73c6),hl
 ld hl,thanDec
 ld (#720e),hl
 ret
srcThan:
 local258
thanPush:
 live258 #b8cf,#48af
 ld a,(#5d3a)
 cp 5
 jp c,#48af
 ld a,(#476a)
 cp #dd
 jp nz,#48af
 ld a,ixh
 cp #63
 jp nz,#48af
 ld a,ixl
 sub #21
 cp 3
 jp nc,#48af
 ld hl,(#53b7)
 ld a,h
 sub #41
 cp #3f
 jp nc,#48af
 ld a,(#50)
 push af
 ld a,(#7809)
 rst #28
 ld a,ixl
 add a,15
 ld e,a
 ld d,#e3
 ld a,(de)
 and 8
 jr z,.normal
 ld a,e
 add a,48
 ld e,a
 ld a,(de)
 dec a
 jr z,.slow
 ld (de),a
 debit258 30,3
.normal:
 ld hl,(#53b7)
 set 7,h
 exx
 push bc
 exx
 pop bc
 dec hl
 ld (hl),b
 dec hl
 ld (hl),c
 dec hl
 ld (hl),#f8
 dec hl
 ld (hl),#ee
 pop af
 rst #28
 inc ix
 exx
 push bc
 ld c,1
 ex af,af'
 dec c
 ex af,af'
 pop bc
 djnz .again
 exx
 debit258 904,112
 ld de,#b8f3
 jp #4715
.again:
 exx
 debit258 909,112
 ld de,#b8ce
 jp #4715
.slow:
 pop af
 rst #28
 ld de,#b8cf
 jp #48af
thanDec:
 live258 #b8ff,#7b5a
 ld hl,(#b8ff)
 ld bc,#fd20
 or a
 sbc hl,bc
 jp nz,#7b5a
 ; DEC C / JR NZ backwards. Keep the final conditional branch, DJNZ,
 ; guest flags including carry, and the original crossing instruction.
 ld a,(#5d3a)
 cp 2
 jp c,#7b5a
 dec a
 ld h,a
 ld a,iyh
 ld l,a
 exx
 ld a,c
 exx
 dec a
 ld c,a
 ld b,0
 push de
 ex de,hl
 ld l,c
 ld h,b
 add hl,hl
 add hl,hl
 add hl,hl
 add hl,hl
 ex de,hl
 or a
 sbc hl,de
 jr nc,.full
 add hl,de
 ; Budget smaller than the loop. Leave the final JR to the VM.
 ld a,l
 and 15
 ld e,a
 add hl,hl
 add hl,hl
 add hl,hl
 add hl,hl
 ld c,h
 ld l,e
 ld h,0
.full:
 pop de
 ld a,l
 ld iyh,a
 ld a,h
 inc a
 ld (#5d3a),a
 ld a,iyl
 add a,c
 add a,c
 ld iyl,a
 ld a,c
 exx
 neg
 add a,c
 ld c,a
 ex af,af'
 dec c
 ex af,af'
 exx
 jp #4715
 INCLUDE "quiet263.inc"
thanLimit:
 ASSERT $<=guestBit258
 ENT

setChase:
 ld hl,#8880
 ld (#56a4),hl
 ld hl,srcChase
 ld de,#6800
 ld bc,chaseLimit-#6800
 ldir
 ld hl,chaseIdle
 ld (#733f),hl
 ld hl,chaseDrum
 ld (#7107),hl
 ld hl,chaseNoise
 ld (#7122),hl
 ret
srcChase:
 local258
chaseIdle:
 live258 #b8a8,#7f67
 ld hl,(#b8a9)
 ld bc,#28a7
 or a
 sbc hl,bc
 jp nz,#7f67
 ld a,(de)
 or a
 jp nz,#7f67
 ; The guest ISR changes this flag between calls. Skip only whole
 ; groups of 88 or eleven LD A,0 / AND A / JR Z while the flag is zero.
.more:
 ld a,(#5d3a)
 cp 9
 jr c,.fine
 debit258 2024,8
 jr .more
.fine:
 cp 2
 jp c,#7f67
 debit258 253,33
 jr .fine

chaseDrum:
 live258 #b8ce,#57c5
 ld a,(de)
 cp 3
 jr z,.ok
 cp 8
 jp nz,#57c5
.ok:
 ld a,(#5d3a)
 cp 4
 jp c,#57c5
 exx
 call chaseSafe
 jr c,.high
.skip:
 exx
 jp #57c5
.high:
 ; Eight RLC (HL) leave the byte as found. It is in the guest
 ; quadrant already mapped at 8000, not at the host stack address.
 push bc
 res 6,h
 ld c,(hl)
 set 6,h
 ld a,(#b8ce)
 ld b,a
.bit:
 rlc c
 ld a,#10
 jr c,.on
 xor a
 inc iyl
 inc iyl
 push af
 ld a,iyh
 sub 3
 ld iyh,a
 jr nc,.small
 ld a,(#5d3a)
 dec a
 ld (#5d3a),a
.small:
 pop af
 jr .emit
.on:
 push af
 pop af
 push af
 pop af
 push af
 pop af
 nop
 nop
.emit:
 speaker258
 nop
 djnz .bit
 push af
 ld a,(#b8ce)
 cp 3
 jr nz,.eight
 ; The three-bit drum variant stores its rotated byte for later use.
 res 6,h
 ld (hl),c
 set 6,h
 debit258 217,27
 jr .flags
.eight:
 debit258 587,72
.flags:
 pop af
 rrc c
 rlc c
 pop bc
 ld b,0
 inc hl
 dec d
 jr z,.end
 ld a,(#b8a8)
 and a
 ex af,af'
 exx
 debit258 44,6
 ld de,#b8e9
 ld a,(#b8a8)
 or a
 jp nz,#4715
 ld de,#b8cd
 ld a,(#5d3a)
 cp 4
 jp c,#4715
 debit258 7,1
 exx
 call chaseSafe
 jp c,.high
.wrap:
 exx
 inc de
 jp #57c5
.end:
 ex af,af'
 exx
 debit258 22,3
 ld de,#b8eb
 jp #4715

chaseSafe:
 ld a,h
 cp #f9
 jr c,.lo
 scf
 ret z
 cp #fa
 jr nz,.bad
 ld a,l
 cp #3a
 ret
.lo:
 cp #f8
 jr nz,.bad
 ld a,l
 cp #f2
 ccf
 ret
.bad:
 or a
 ret
chaseNoise:
 live258 #ba3e,#4a45
 exx
 ld a,e
 dec a
 cp 23
 jr c,.safe
 exx
 jp #4a45
.safe:
 exx
 ld a,(#5d3a)
 cp 3
 jp c,#4a45
 exx
 ; The two DJNZs in one pulse take a total of 24 iterations.
 ; Record bit 4 locally. Host output policy is unchanged.
 ld hl,#ba72
 inc (hl)
 inc (hl)
 inc (hl)
 ld b,(hl)
 inc hl
 ld a,(hl)
 sub #8d
 ld (hl),a
 add a,b
 inc hl
 rlca
 rrc (hl)
 add a,(hl)
 ld (hl),a
 set 6,h
 and #10
 jr z,.quiet
 ld a,24
 sub e
 ld b,a
.low:
 djnz .low
 ld a,#10
 speaker258
 ld a,e
 ld b,a
.high:
 djnz .high
 xor a
 speaker258
 dec d
 ex af,af'
 exx
 debit258 494,51
 jr .next
.quiet:
 dec d
 ex af,af'
 exx
 debit258 145,19
.next:
 exx
 ld a,d
 exx
 or a
 ld de,#ba3d
 jp nz,#4715
 ; The untaken JR is five ticks shorter.
 ld de,#ba67
 ld a,iyh
 add a,5
 ld iyh,a
 jp nc,#4715
 ld hl,#5d3a
 inc (hl)
 jp #4715
chaseLimit:
 ASSERT $<=guestBit258
 ENT

setArc:
 ld hl,#8880
 ld (#56a4),hl
 ld hl,srcArc
 ld de,#6800
 ld bc,arcLimit-#6800
 ldir
 ld hl,arcBurst
 ld (#73e7),hl
 ld hl,arcDec
 ld (#720e),hl
 ret
srcArc:
 local258
arcBurst:
 ; LD A,R has just executed. Resume the stock VM before a slice edge.
 live258 #88b1,#7fa1
 ld a,(de)
 and #80
 jp nz,#7fa1
 ld a,(#5d3a)
 cp 2
 jp c,#7fa1
 exx
 ex af,af'
 push hl
 ld hl,#88b1
.repeat:
 and (hl)
 push af
 and #10
 speaker258
 pop af
 ex af,af'
 djnz .next
 pop hl
 exx
 debit258 19,2
 ld de,#88b6
 jp #4715
.next:
 debit258 40,5
 cp 2
 jr nc,.more
 ld a,iyh
 cp 40
 jr nc,.more
 ; Leave the last LD A,R and AND to the VM.
 pop hl
 exx
 ld a,iyh
 add a,16
 ld iyh,a
 ld a,iyl
 sub 3
 ld iyl,a
 ld de,#88ae
 jp #4715
.more:
 ld a,iyl
 dec a
 jr .repeat
arcDec:
 live258 #890b,#7b5a
 ld a,(#5d3a)
 cp 2
 jp c,#7b5a
 ; The mix mask, XOR values and counters are live, not constants.
 ld a,(#8919)
 ld (.mix+1),a
 ; DEC C is precharged. Count complete pulses through JR NZ.
 dec iyl
 ld a,iyh
 add a,4
 ld iyh,a
 jr nc,.go
 ld hl,#5d3a
 inc (hl)
.go:
 exx
 ex af,af'
.loop:
 dec c
 jr nz,.d
 ex af,af'
 ld a,(#8910)
 ld c,a
 debit258 9,2
 ld a,(#890e)
 ld e,a
 ex af,af'
 xor e
.d:
 dec d
 jr nz,.bits
 ex af,af'
 ld a,(#8917)
 ld d,a
 debit258 9,2
 ld a,(#8915)
 ld e,a
 ex af,af'
 xor e
.bits:
.mix:
 and 3
 jr z,.send
 cp 3
 ld a,#10
 jr nz,.one
 ld a,#18
 ex af,af'
 debit258 2,1
 ex af,af'
.one:
 ex af,af'
 debit258 21,3
 ex af,af'
.send:
 ld e,a
 and #10
 speaker258
 dec hl
 ld a,h
 or l
 ld a,e
 jr z,.end
 ex af,af'
 debit258 96,13
 cp 2
 jr c,.out
 ex af,af'
 jp .loop
.out:
 exx
 ld de,#890a
 jp #4715
.end:
 ex af,af'
 exx
 debit258 91,13
 ld de,#892d
 jp #4715
arcLimit:
 ASSERT $<=guestBit258
 ENT
 ; On a plain two-AY route B=#FF already. For shared SAA/OPN
 ; selectors keep the masked send and its interrupt protection.
 MACRO plainOut258 addr
 ld (addr),hl
 ld (addr+2),a
 ENDM
setTdm:
 ld hl,#8880
 ld (#56a4),hl
 ld hl,srcTdm
 ld de,#6800
 ld bc,tdmEnd-#6800
 ldir
 ld hl,tdmStart
 ld (#733f),hl
 ld a,(#0ffc)
 cp 10
 ret z
 ld hl,#41ed
 xor a
 plainOut258 tdmMixer8
 plainOut258 tdmMixer9
 plainOut258 tdmMixer10
 ret
srcTdm:
 local258
 ; Three DAC streams. Preserve 8,10,9 order and the three live masks.
 ; Charge a full 303 T plus the page carries and voice endings. Only
 ; the two data windows change, the main stack remains in D0.
tdmStart:
 live258 #be48,#7f67
 ld a,(#5d3a)
 cp 2
 jp c,#7f67
 jr nz,.budget
 ld a,iyh
 cp 164
 jp c,#7f67
.budget:
 exx
 ld a,b
 cp #ff
 jr nz,.skip
 ld a,c
 cp #fd
 jr z,.go
.skip:
 exx
 jp #7f67
.go:
 exx
 ld a,(#54f4)
 cp #ff
 jp nz,#7f67
 ld a,(#50)
 push af
 ld a,(#780a)
 rst #20
 ld a,(#780b)
 rst #28

 ld a,(#fe53)
 ld (tdmStep53+1),a
 ld a,(#fe57)
 ld (tdmStep57+1),a
 ld a,(#fe74)
 ld (tdmStep74+1),a
 ld a,(#fe78)
 ld (tdmStep78+1),a
 ld a,(#fe96)
 ld (tdmStep96+1),a
 ld a,(#fe9a)
 ld (tdmStep9a+1),a
 ; Masks are live, including an immediate self-clear on voice end.
 ld a,(#fe4d)
 and #0f
 ld (tdmMixer8.mask+1),a
 ld a,(#fe90)
 and #0f
 ld (tdmMixer9.mask+1),a
 ld a,(#fe6e)
 and #0f
 ld (tdmMask+1),a
 ld a,1
 ld (#70f6),a
 ld bc,(#53b1)
 ld de,(#53b3)
 ld hl,(#53b5)
 exx
 ld a,9
 ld (#456c),a
 dec iyl
 ld a,iyh
 add a,7
 ld iyh,a
 jr nc,tdmLoop
 ld a,(#5d3a)
 inc a
 ld (#5d3a),a
tdmLoop:
tdmMixer8:
 call #611b
 ld a,8
 out (c),a
 bit 7,h
 jp z,slow263_8
 ld a,(hl)
.mask:
 and 0
.out:
 or #80
 ld (#4576),a
 ld b,#bf
 out (c),a
 ld b,#ff
 ld a,e
tdmStep53:
 add a,0
 ld e,a
 ld a,l
tdmStep57:
 adc a,0
 ld l,a
 jr nc,.done
 inc h
 push af
 call tdmSelectY
 debit258 22,4
 pop af
 dec ixh
 jr nz,.done
 xor a
 ld (#fe4d),a
 ld (tdmMixer8.mask+1),a
 push af
 debit258 17,2
 pop af
.done:
tdmMixer10:
 call #611b
 ld a,10
 out (c),a
 exx
 bit 7,b
 jp z,tdmLow10
 ld a,(bc)
tdmMask:
 and 0
tdmZero10:
 or #80
 ld (#4578),a
 exx
 ld b,#bf
 out (c),a
 ld b,#ff
 exx
 ld a,e
tdmStep74:
 add a,0
 ld e,a
 ld a,c
tdmStep78:
 adc a,0
 ld c,a
 jr nc,.done
 inc b
 push af
 call tdmSelectX
 debit258 22,4
 pop af
 dec ixh
 jr nz,.done
 xor a
 ld (#fe6e),a
 ld (tdmMask+1),a
 push af
 debit258 17,2
 pop af
.done:
 exx
tdmMixer9:
 call #611b
 ld a,9
 out (c),a
 exx
 bit 7,h
 jp z,slow263_9
 ld a,(hl)
.mask:
 and 0
.out:
 or #80
 ld (#4577),a
 exx
 ld b,#bf
 out (c),a
 ld b,#ff
 exx
 ld a,d
tdmStep96:
 add a,0
 ld d,a
 ld a,l
tdmStep9a:
 adc a,0
 ld l,a
 jr nc,.done
 inc h
 push af
 call tdmSelectX
 debit258 22,4
 pop af
 dec ixl
 jr nz,.done
 xor a
 ld (#fe90),a
 ld (tdmMixer9.mask+1),a
 push af
 debit258 17,2
 pop af
.done:
 exx
 dec d
 jr z,.last
 ex af,af'
 debit258 303,48
 cp 3
 jp nc,tdmLoop
 cp 2
 jr c,.exit
 ld a,iyh
 cp 164
 jp nc,tdmLoop
.exit:
 ld a,#47
 jr .leave
.last:
 ex af,af'
 debit258 303,48
 ld a,#af
.leave:
 exx
 ld (#53b1),bc
 ld (#53b3),de
 ld (#53b5),hl
 ld e,a
 ld d,#be
 pop af
 rst #28
 ld a,(#780b)
 rst #20
 jp #4715
tdmSelectY:
 ld a,#fd
 jr tdmSelect
tdmSelectX:
 ld a,#dd
tdmSelect:
 push hl
 ld hl,#53c5
 ld (hl),#7f
 ld hl,#476a
 cp (hl)
 jr z,.same
 ld (hl),a
 ld hl,(#53b9)
 ld (#53b9),ix
 push hl
 pop ix
.same:
 pop hl
 ret
tdmLowBC:
 push hl
 ld h,b
 ld l,c
 jr tdmLow
tdmLowHL:
 push hl
tdmLow:
 push bc
 push af
 bit 6,h
 ld a,(#7808)
 jr z,.page
 ld a,(#7809)
.page:
 rst #28
 set 7,h
 set 6,h
 ld l,(hl)
 ld a,(#780b)
 rst #28
 pop af
 and l
 pop bc
 pop hl
 ret
slow263_8:
 ld a,(tdmMixer8.mask+1)
 or a
 call nz,tdmLowHL
 jp tdmMixer8.out
slow263_9:
 ld a,(tdmMixer9.mask+1)
 or a
 call nz,tdmLowHL
 jp tdmMixer9.out
tdmLow10:
 ld a,(tdmMask+1)
 or a
 call nz,tdmLowBC
 jp tdmZero10
tdmEnd:
 ASSERT $<=guestBit258
 ENT

 ; 259. The three OUT (C),H writes select 8,9,10 on an established
 ; primary PSG. No guest can read the intermediate latch before the
 ; next select. D3 FD uses A as both data and high port byte. Preserve
 ; carry into the phase step. Keep hardware selection on EVERY send.
 MACRO boostVolume259 vol,shadow,point,ordinary,ctrl
 bit 7,a
 jr z,ordinary
 bit 6,a
 jr nz,ctrl
 IF vol != 10
 exx
 ENDIF
 ld (shadow),a
 IF vol == 9
 inc h
 ENDIF
point:
 call boostSelect
 out (c),h
 ld b,#bf
 out (c),a
 ld b,#ff
 IF vol != 10
 exx
 ENDIF
ordinary:
 ; INC A on non-FF affects neither carry nor the upcoming ADC.
 ENDM
 MACRO boostRestart259 vol,ordinary,selector
 inc a
 IF vol == 10
 jr z,.restart
 dec a
 ld h,a
 jr ordinary
 ELSE
 jr nz,ordinary
 ENDIF
.restart:
 dec a
selector:
 ld (#54f3),a
 inc ixh
 inc a
 ENDM
setBoost:
 ld hl,auxBoost263
 ld de,#6609
 ld bc,auxEnd263-#6609
 ldir
 ; Independent signatures for two interrupt-time guest screen loops.
 ; Pointers and data remain live. Unknown routines stay interpreted.
 ld bc,#cbe7
 ld iy,#58
 call tag258
 dd #6cd3ef5f
 jr nz,.plain
 ld bc,#d61c
 ld iy,#2d
 call tag258
 dd #5a03b441
 jr nz,.plain
 ; Narrow the DE line before binding the graphics code. No stale key
 ; survives a batch boundary. Retain the size of the original setup.
 call lineFire265
 ld hl,scatter263
 ld (#733f),hl
 ld hl,row263
 ld (#7107),hl
.plain:
 ld hl,srcBoost
 ld de,#6800
 ld bc,boostEnd-#6800
 ldir
 call prepare265
 ld a,(#0ffb)
 cp 2
 jr nc,.dual
 ; On a single PSG #FF is a latch write, never a chip select.
 ld hl,#456c
 ld (bHiff0+1),hl
 ld (bHiff1+1),hl
 ld (bLowff0+1),hl
 ld (bLowff1+1),hl
 ; Single PSG, FF in voice C. On both paths replace 32 F3 54
 ; with 67 00 00 (LD H,A / NOP / NOP). H is the pending latch.
 ld hl,#0067
 ld (bHiff2),hl
 ld (bLowff2),hl
 xor a
 ld (bHiff2+2),a
 ld (bLowff2+2),a
.dual:
 ld hl,#8880
 ld (#56a4),hl
 ld a,(#0ffc)
 cp 10
 ret z
 ld hl,#41ed
 xor a
 plainOut258 boost_f990_send
 plainOut258 boost_f9a6_send
 plainOut258 boost_f9bb_send
 plainOut258 boost_f990Low_send
 plainOut258 boost_f9a6Low_send
 plainOut258 boost_f9bbLow_send
 ret
srcBoost:
 local258
 ; Two inner loops share the same arithmetic and writes to AY 1.
 ; If the extra pointers both start in 4000..7FFF, expose the whole
 ; quadrant read-only through C000. Reload values are then local.
 ; Otherwise take the fully mapped route for this slice.
boostStart:
 live258 #b98a,#7f51
 ld a,(#5d3a)
 cp 2
 jp c,#7f51
 jr nz,.budget
 ld a,iyh
 cp 36
 jp c,#7f51
.budget:
 exx
 ld a,c
 cp #fd
 jp nz,boostSkip
 ld a,b
 cp #ff
 jp nz,boostSkip
 exx
 ld a,(#54f4)
 cp #ff
 jp nz,#7f51
 ld a,(#4521)
 cp #c3
 jp nz,#7f51
 ; A first FE selector would invert the meaning of FF. Preserve
 ; normal handling for this and for the non-Spectrum mapping.
 ld a,(#54f3)
 cp #fe
 jp z,#7f51
 ld a,(#0ffb)
 or a
 jp z,#7f51
 ld a,(#470b)
 or a
 jp nz,#7f51

 ld a,(#50)
 push af
 ld a,(#780a)
 rst #20
 ld a,(#780b)
 rst #28
 ld a,(#f990)
 ld (boost_f990+1),a
 ld (boost_f990Low+1),a
 ld a,(#f99a)
 ld (boost_f99a+1),a
 ld (boost_f99aLow+1),a
 ld a,(#f9a6)
 ld (boost_f9a6+1),a
 ld (boost_f9a6Low+1),a
 ld a,(#f9b0)
 ld (boost_f9b0+1),a
 ld (boost_f9b0Low+1),a
 ld a,(#f9bb)
 ld (boost_f9bb+1),a
 ld (boost_f9bbLow+1),a
 ld a,(#f9c5)
 ld (boost_f9c5+1),a
 ld (boost_f9c5Low+1),a
 ld hl,(#f9ce)
 set 7,h
 ld (boost_f9ceLow+1),hl
 ld hl,(#f9d3)
 set 7,h
 ld (boost_f9d3Low+1),hl
 ld hl,(#f9d8)
 ld (boost_f9d8Low+1),hl

 ; 259. A complete iteration costs 290 guest T, even on a restart.
 ; Pre-charge the same bounded run as 258. No guest code outside
 ; the loop, guest IN, interrupt or change of step until the deadline.
 ; IXL is a private loop counter. Guest IX is saved on the host stack.
 push ix
 ld a,(#5d3a)
 ld h,a
 ld a,iyh
 ld l,a
 ld bc,7
 add hl,bc
 ; 5D3A stores the biased high byte. The fetch guard proves
 ; at least 512 guest T remain here, so one whole iteration fits.
 dec h
.batch:
 xor a
 ld bc,-2320
.oct:
 add hl,bc
 jr nc,.small
 add a,8
 jr .oct
.small:
 ld bc,2320
 add hl,bc
 ld bc,-290
.tail:
 add hl,bc
 jr nc,.finish
 inc a
 jr .tail
.finish:
 ld bc,290
 add hl,bc
.account:
 inc h
 ld ixl,a
 ld ixh,0
 ld a,l
 ld iyh,a
 ld a,ixl
 ld b,a
 add a,a
 add a,b
 add a,a
 add a,a
 add a,b
 add a,a
 add a,a
 add a,b
 dec a
 add a,iyl
 ld iyl,a
 ld a,h
 ld (#5d3a),a
 ld a,1
 ld (#70f6),a
 ; For a split window, prove both current AND restart pointers remain
 ; in range for the whole run. Even with carry <=3 bytes/iteration,
 ; 128*3 < 512. Other ranges retain the per-read bank decoder.
 ld a,ixl
 cp 129
 jr nc,.standard
 ld a,(#f99a)
 ld b,a
 ld a,(#f9b0)
 or b
 ld b,a
 ld a,(#f9c5)
 or b
 cp 3
 jr nc,.standard
 ld hl,(#53b3)
 ld a,h
.test265:
 call .low
 jr nc,.standard
 ld a,(#53b2)
 call .low
 jr nc,.standard
 ld a,(#f9cf)
 call .low
 jr nc,.standard
 ld a,(#f9d4)
 call .low
 jr nc,.standard
 ld a,(#f9d9)
 call .mid
 jr nc,.standard
 exx
 ld a,d
 exx
 call .mid
 jr nc,.standard
 ld a,(#7809)
 rst #28
.direct265:
 ld bc,(#53b1)
 ld de,(#53b3)
 ld hl,(#53b5)
 set 7,b
 set 7,d
 exx
 jp boostLowLoop
.low:
 sub #40
 cp #3e
 ret
.mid:
 sub #80
 cp #3e
 ret
.standard:
 ld hl,lineKey263+2
 set 7,(hl)
 ld bc,(#53b1)
 ld de,(#53b3)
 ld hl,(#53b5)
 exx
 jp boostLoop
boostSkip:
 exx
 jp #7f51
boostLoop:
 ld h,8
 exx
 ld a,h
boost_f990:
 add a,0
 ld h,a
 bit 7,d
 jr z,boostSlow0
 ld a,(de)
boostRead0:
 boostVolume259 8,#4576,boost_f990_send,bHiadv0,bHireload0
 ld a,e
boost_f99a:
 adc a,0
 ld e,a
 jr nc,bHinext0
 inc d
 jr bHinext0
boostSlow0:
 call readDE263
 jr boostRead0
bHireload0:
 boostRestart259 8,bHiadv0,bHiff0
 ld de,(#f9ce)
bHinext0:
 ld a,l
boost_f9a6:
 add a,0
 ld l,a
 bit 7,b
 jr z,boostSlow1
 ld a,(bc)
boostRead1:
 boostVolume259 9,#4577,boost_f9a6_send,bHiadv1,bHireload1
 ld a,c
boost_f9b0:
 adc a,0
 ld c,a
 jr nc,bHinext1
 inc b
 jr bHinext1
boostSlow1:
 call boostLowBC
 jr boostRead1
bHireload1:
 boostRestart259 9,bHiadv1,bHiff1
 ld bc,(#f9d3)
bHinext1:
 exx
 ld h,10
 ld a,l
boost_f9bb:
 add a,0
 ld l,a
 bit 7,d
 jr z,boostSlow2
 ld a,(de)
boostRead2:
 boostVolume259 10,#4578,boost_f9bb_send,bHiadv2,bHireload2
 ld a,e
boost_f9c5:
 adc a,0
 ld e,a
 adc a,d
 sub e
 ld d,a
bHinext2:
 ex af,af'
 dec ixl
 jp nz,boostLoop
 jp boostDone
boostSlow2:
 call boostLowDE
 jr boostRead2
bHireload2:
 boostRestart259 10,bHiadv2,bHiff2
 ld de,(#f9d8)
 jr bHinext2
boostLowLoop:
 ld h,8
 exx
 ld a,h
boost_f990Low:
 add a,0
 ld h,a
 ld a,(de)
 boostVolume259 8,#4576,boost_f990Low_send,bLowadv0,bLowreload0
 ld a,e
boost_f99aLow:
 adc a,0
 ld e,a
 jr nc,bLownext0
 inc d
 jr bLownext0
bLowreload0:
 boostRestart259 8,bLowadv0,bLowff0
boost_f9ceLow:
 ld de,0
bLownext0:
 ld a,l
boost_f9a6Low:
 add a,0
 ld l,a
 ld a,(bc)
 boostVolume259 9,#4577,boost_f9a6Low_send,bLowadv1,bLowreload1
 ld a,c
boost_f9b0Low:
 adc a,0
 ld c,a
 jr nc,bLownext1
 inc b
 jr bLownext1
bLowreload1:
 boostRestart259 9,bLowadv1,bLowff1
boost_f9d3Low:
 ld bc,0
bLownext1:
 exx
 ld h,10
 ld a,l
boost_f9bbLow:
 add a,0
 ld l,a
 ld a,(de)
 boostVolume259 10,#4578,boost_f9bbLow_send,bLowadv2,bLowreload2
 ld a,e
boost_f9c5Low:
 adc a,0
 ld e,a
 adc a,d
 sub e
 ld d,a
bLownext2:
 ex af,af'
 dec ixl
 jp nz,boostLowLoop
 ld a,(#50)
restore265:
 cp #ff
 jr z,boostDone
 exx
 res 7,b
 res 7,d
 exx
boostDone:
 ; H holds the register selected by the final voice C command.
 ; The selection is 10 unless that voice explicitly changes it.
 ; No guest instruction outside the batch or IN runs until #4715.
 ; Always restore H=10 and commit the pending latch before returning.
 ld a,h
 ld (#456c),a
 ld h,10
 ; Each restart executes four fewer M1 fetches. Only low bits
 ; matter, including when the count has crossed 255.
 ld a,ixh
 add a,a
 add a,a
 neg
 add a,iyl
 ld iyl,a
 pop ix
 exx
 ld (#53b1),bc
 ld (#53b3),de
 ld (#53b5),hl
 pop af
 rst #28
 ld a,(#780b)
 rst #20
 ld de,#b989
 jp #4715
bLowreload2:
 boostRestart259 10,bLowadv2,bLowff2
boost_f9d8Low:
 ld de,0
 jr bLownext2
boostLowDE:
 push hl
 ld h,d
 ld l,e
 jr boostMap
boostLowBC:
 push hl
 ld h,b
 ld l,c
boostMap:
 ; Quadrants 0,1 are data only. Restore window 3 before returning,
 ; RST 28h uses the real high-window handle and clobbers BC.
 push bc
 ex af,af'
 bit 6,h
 ld a,(#7808)
 jr z,.page
 ld a,(#7809)
.page:
 rst #28
 set 7,h
 set 6,h
 ld l,(hl)
 ld a,(#780b)
 rst #28
 ex af,af'
 ld a,l
 pop bc
 pop hl
 ret
 ds 1,0
boostSelect:
 push af
 ld a,#ff
 call #7fd1
 pop af
 ret
; Only LD B,n at the two verified addresses in guest Q3.
screen259:
 call fireContext263
 jp nz,#57c5
 ld a,(#5d3a)
 cp 10
 jp c,#57c5
 ld hl,#8be8
 or a
 sbc hl,de
 jp nz,sprite259
 ld hl,(#53b7)
 ld bc,#cfa9
 or a
 sbc hl,bc
 jp nz,#57c5
 ld hl,(#8be8)
 ld bc,#e105
 or a
 sbc hl,bc
 jp nz,#57c5
 ld hl,#8fa9
 ld bc,#0508
.check:
 ld a,(hl)
 cp c
 jp nz,#57c5
 inc hl
 ld a,(hl)
 cp #5a
 jp nz,#57c5
 inc hl
 ld a,c
 add a,32
 ld c,a
 djnz .check
 ld hl,#5a08
 call #44c0
 ld d,5
.row:
 ld b,14
.col:
 ld a,(hl)
 inc a
 and 7
 ld (hl),a
 inc l
 djnz .col
 dec d
 jr z,.end
 ld a,l
 add a,18
 ld l,a
 jr .row
.end:
 and 7
 ex af,af'
 exx
 ld b,0
 ld hl,#5a95
 exx
 ld hl,#cfb3
 ld (#53b7),hl
 debit258 2120,355-256
 ld de,#8c3f
 jp #4715
sprite259:
 ld hl,#961d
 or a
 sbc hl,de
 jp nz,#57c5
 ld hl,(#961d)
 ld bc,#2108
 or a
 sbc hl,bc
 jp nz,#57c5
 ld hl,(#961f)
 ld bc,#50ac
 or a
 sbc hl,bc
 jp nz,#57c5
 ; Guest POP DE reads six bytes per row. Require the complete
 ; source to be in the already mapped Q3. The destination is Q1.
 ld hl,(#53b7)
 ld a,h
 sub #c0
 cp #3f
 jp nc,#57c5
 res 6,h
 push hl
 ld hl,#50ac
 call #44c0
 pop de
 ex de,hl
 ld b,8
.row:
 push bc
 ld bc,6
 ldir
 pop bc
 ld e,#ac
 inc d
 djnz .row
 set 6,h
 ld (#53b7),hl
 res 6,h
 dec hl
 ld d,(hl)
 dec hl
 ld e,(hl)
 push de
 exx
 pop de
 ld bc,#00ac
 ld hl,#50cc
 exx
 ld a,#58
 sub 8
 ex af,af'
 debit258 1349,224
 ld de,#9649
 jp #4715
boostEnd:
 ASSERT $<=guestBit258
 ENT
 INCLUDE "digitalAux265.inc"

 ; Common instruction-only waits. Verify both the loaded code and the
 ; live instructions before collapsing any loop without guest I/O.
tryWait:
 ld bc,#fc80
 ld iy,#14
 call tag258
 dd #d9c5b024
 jp z,setBox
 ld bc,#c254
 ld iy,7
 call tag258
 dd #701794db
 ld de,#8255
 ld a,#c0
 jp z,setShort6
 ld bc,#c259
 ld iy,7
 call tag258
 dd #3ddf35d0
 ld de,#825a
 ld a,#c0
 jp z,setShort4
 ld bc,#de30
 ld iy,5
 call tag258
 dd #6f109c51
 jp z,setFlag
 ld a,(#780a)
 rst #28
 ld bc,#ee4f
 ld iy,7
 call tag258
 dd #701794db
 ld de,#ae50
 ld a,#80
 jp z,setShort6
 ld bc,#c943
 ld iy,6
 call tag258
 dd #173c825c
 jp z,setWide
 ld a,(#7809)
 rst #28
 ld bc,#cfd8
 ld iy,5
 call tag258
 dd #77489d6e
 jp z,setDjnz
 ret
setShort6:
 call copyWait
 ld a,d
 cp #ae
 call z,checkAce260
 ld hl,wait6
 jr bindShort
setShort4:
 call copyWait
 call checkKen260
 ld hl,waitK
bindShort:
 ld (#730f),hl
 ret
setWide:
 ld de,#8944
 ld a,#80
 call copyWait
 ld hl,waitWide
 ld (#722c),hl
 ret
setDjnz:
 ld de,#8fd9
 ld a,#40
 call copyWait
 ld hl,wait256
 ld (#7211),hl
 ret
setBox:
 ld de,#bc88
 ld a,#c0
 call copyWait
 ld hl,boxSrc259
 ld de,boxLoop259
 ld bc,boxEnd259-boxLoop259
 ldir
 ld hl,boxTail263
 ld (#7211),hl
 ld hl,boxLoop259
 ld (#7122),hl
 ld hl,waitBox
 ld (#7107),hl
 ret
setFlag:
 ld de,#9e31
 ld a,#c0
 call copyWait
 ld hl,waitFlag
 ld (#733f),hl
 ld hl,waitBc
 ld (#730c),hl
 ret
copyWait:
 push af
 push de
 ld hl,srcWait
 ld de,#6800
 ld bc,waitEnd-#6800
 ldir
 pop de
 ld (waitAddr+1),de
 pop af
 ld (waitTag+1),a
 ret
srcWait:
 local258
checkWait:
 ld a,(#4715)
 cp #fd
 ret nz
 ld a,(#44b1)
waitTag:
 cp 0
 ret nz
waitAddr:
 ld hl,0
 or a
 sbc hl,de
 ret nz
 ld hl,#8880
 ld (#56a4),hl
 ret
waitBox:
 call checkWait
 jp nz,#57c5
 ld hl,(#bc88)
 ld bc,#0032
 or a
 sbc hl,bc
 jp nz,#57c5
 ld hl,(#bc8a)
 ld bc,#fd10
 or a
 sbc hl,bc
 jp nz,#57c5
 ld hl,(#bc8c)
 ld bc,#203c
 or a
 sbc hl,bc
 jp nz,#57c5
 ld a,(#bc8e)
 cp #f8
 jp nz,#57c5
 ld a,(#5d3a)
 cp 5
 jp c,#57c5
.loop:
 exx
 ld b,0
 ex af,af'
 inc a
 jr z,.last
 ex af,af'
 exx
 ; 50 x NOP / DJNZ, INC A / JR NZ, next LD B,50.
 debit258 868,103
 cp 5
 jp nc,.loop
 jp #57c5
.last:
 ex af,af'
 exx
 debit258 856,102
 ld de,#bc8f
 jp #4715
waitFlag:
 call checkWait
 jp nz,#7f67
 ld hl,(#9e31)
 ld bc,#b700
 or a
 sbc hl,bc
 jp nz,#7f67
 ld hl,(#9e33)
 ld bc,#fb28
 or a
 sbc hl,bc
 jp nz,#7f67
.loop:
 ld a,(#5d3a)
 cp 2
 jp c,#7f67
 debit258 253,33
 jp .loop
waitBc:
 live258 #9e44,#7b4a
 ld hl,(#9e44)
 ld bc,#b178
 or a
 sbc hl,bc
 jp nz,#7b4a
 ld hl,(#9e46)
 ld bc,#fb20
 or a
 sbc hl,bc
 jp nz,#7b4a
.loop:
 ld a,(#5d3a)
 cp 3
 jp c,#7b4a
 exx
 ld a,b
 or a
 jr nz,.sub
 ld a,c
 cp 17
 jr c,.out
.sub:
 ld a,c
 sub 16
 ld c,a
 jr nc,.high
 dec b
.high:
 ex af,af'
 ld a,b
 or c
 ex af,af'
 exx
 debit258 416,64
 jr .loop
.out:
 exx
 jp #7b4a
waitWide:
 call checkWait
 jp nz,#7bda
 ld hl,(#8944)
 ld bc,#b57c
 or a
 sbc hl,bc
 jp nz,#7bda
 ld hl,(#8946)
 ld bc,#43c2
 or a
 sbc hl,bc
 jp nz,#7bda
 ld a,(#8948)
 cp #89
 jp nz,#7bda
.loop:
 ld a,(#5d3a)
 cp 3
 jp c,#7bda
 exx
 ld a,h
 or a
 jr nz,.sub
 ld a,l
 cp 17
 jr c,.out
.sub:
 ld a,l
 sub 16
 ld l,a
 jr nc,.high
 dec h
.high:
 ex af,af'
 ld a,h
 or l
 ex af,af'
 exx
 debit258 384,64
 jr .loop
.out:
 exx
 jp #7bda
wait256:
 call checkWait
 jp nz,#49a5
 ld a,(de)
 cp #fe
 jp nz,#49a5
 ld a,(#5d3a)
 cp 14
 jr c,.loop
 exx
 ld a,b
 exx
 or a
 jr nz,.loop
 debit258 3315,255
 inc de
 jp #4715
.loop:
 ld a,(#5d3a)
 cp 2
 jp c,#49a5
 exx
 ld a,b
 dec a
 cp 16
 jr c,.few
 sub 15
 ld b,a
 exx
 debit258 208,16
 jr .loop
.few:
 ; A = B-1. Retire the last 1..16 DJNZ including the short last one.
 ld b,0
 exx
 ld c,a
 ld b,0
 ld a,iyl
 add a,c
 ld iyl,a
 ld l,c
 ld h,b
 add hl,hl
 add hl,bc
 add hl,hl
 add hl,hl
 add hl,bc
 ld a,iyh
 sub l
 ld iyh,a
 jr nc,.done
 ld hl,#5d3a
 dec (hl)
.done:
 inc de
 jp #4715
 ; LD C,n / DEC C / JR NZ / DJNZ. Leave the last pass and its
 ; untaken branch to the VM. Carry survives LD and all decrements.
 MACRO waitShort num,clocks,fetches
 call checkWait
 jp nz,#7f2d
 ld h,d
 ld l,e
 ld a,(hl)
 cp num
 jp nz,#7f2d
 inc hl
 ld a,(hl)
 cp #0d
 jp nz,#7f2d
 inc hl
 ld a,(hl)
 cp #20
 jp nz,#7f2d
 inc hl
 ld a,(hl)
 cp #fd
 jp nz,#7f2d
 inc hl
 ld a,(hl)
 cp #10
 jp nz,#7f2d
 inc hl
 ld a,(hl)
 cp #f9
 jp nz,#7f2d
.loop:
 ld a,(#5d3a)
 cp 8
 jr c,.few
 exx
 ld a,b
 dec a
 cp 16
 jr c,.small
 sub 15
 ld b,a
 ld c,1
 ex af,af'
 dec c
 ex af,af'
 exx
 debit258 clocks*16,fetches*16
 jr .loop
.small:
 exx
.few:
 ld a,(#5d3a)
 cp 2
 jp c,#7f2d
 exx
 ld a,b
 dec a
 jr z,.out
 ld b,a
 ld c,1
 ex af,af'
 dec c
 ex af,af'
 exx
 debit258 clocks,fetches
 jr .loop
.out:
 exx
 jp #7f2d
 ENDM
wait6:
 waitShort 6,111,14
waitK:
 ld a,(de)
 cp 5
 jp z,wait5
 cp 6
 jp z,wait6
wait4:
 waitShort 4,79,10
wait5:
 waitShort 5,95,12
waitEnd:
 ASSERT $<=guestBit258
 ENT
 ASSERT $<=#af89

av258:
 ld hl,(#782d)
 ld de,#c000
 or a
 sbc hl,de
 ret nz
 ld hl,(#7829)
 ld de,#7fff
 or a
 sbc hl,de
 ret nz
 ld hl,(#7827)
 ld a,h
 or l
 ret nz
 ld a,(#470b)
 or a
 ret nz
 ld l,#ff
 ld d,l
 ld e,l
 ld ixh,#ff
 ld bc,#c000
.crc:
 ld a,(bc)
 xor l
 ld l,a
 ld h,#84
 ld a,e
 xor (hl)
 ex af,af'
 inc h
 ld a,d
 xor (hl)
 ld e,a
 inc h
 ld a,ixh
 xor (hl)
 ld d,a
 inc h
 ld a,(hl)
 ld ixh,a
 ex af,af'
 ld l,a
 inc bc
 ld a,b
 cp #cb
 jr nz,.crc
 ld a,c
 cp #70
 jr nz,.crc
 ; complement of CD18E688 over C000..CB6F
 ld a,ixh
 cp #32
 ret nz
 ld a,d
 cp #e7
 ret nz
 ld a,e
 cp #19
 ret nz
 ld a,l
 cp #77
 ret nz
 ld hl,av_code258
 ld de,#6800
 ld bc,av_limit258-#6800
 ldir
 ld hl,av_call258
 ld (#72ce),hl
 ld hl,av_dd258
 ld (#73de),hl
 ret
av_code258:
 local258
 ; In this player IX is not a marker for a CPC output loop. Retain the
 ; index register, opcode cost and DD/FD exchange in the ordinary VM.
av_dd258:
 ld a,(#476a)
 cp #dd
 jp nz,#47c3
 ld a,#7f
 ld (#53c5),a
 inc iyl
 jp idx260
 ; CALL C019 wraps a single indexed write (A=index, C=data).
 ; Route through the VM output gate and preserve both guest register sets.
av_call258:
 ld a,(de)
 cp #19
 jp nz,mix260
 ld a,d
 cp #bf
 jr nz,.addr
 ld a,e
 cp #fe
 jp nc,#4938
.addr:
 inc de
 ld a,(de)
 dec de
 cp #c0
 jp nz,#4938
 ld a,(#44b1)
 cp #c0
 jp nz,#4938
 call sameOut260
 jp nz,#4938
 ld a,(#4715)
 cp #fd
 jp nz,#4938
 ld a,(#5d3a)
 cp 2
 jr nc,.stack
 ld a,iyh
 cp 182
 jp c,#4938
.stack:
 ld hl,(#53b7)
 ld a,h
 sub #41
 cp #3f
 jp nc,#4938
avOut260:
 inc de
 inc de
 push de
 ; Store the same transient stack words as CALL, PUSH BC/AF, CALL
 ; and PUSH BC/DE. Even dead guest stack space remains observable.
 ld a,(#50)
 push af
 ld a,(#7809)
 rst #28
 ld hl,(#53b7)
 set 7,h
 set 6,d
 dec hl
 ld (hl),d
 dec hl
 ld (hl),e
 exx
 push bc
 exx
 pop bc
 dec hl
 ld (hl),b
 dec hl
 ld (hl),c
 ex af,af'
 push af
 ex af,af'
 pop bc
 dec hl
 ld (hl),b
 dec hl
 ld (hl),c
 dec hl
 ld (hl),#c0
 dec hl
 ld (hl),#21
 dec hl
 ld (hl),b
 dec hl
 ld (hl),b
 exx
 push de
 exx
 pop bc
 dec hl
 ld (hl),b
 dec hl
 ld (hl),c
 pop af
 rst #28
 exx
 ld a,c
 exx
 ld d,a
 ex af,af'
 ld (#456c),a
 ex af,af'
 ld a,d
 ld bc,#bffd
 call #44de
 pop de
 ld a,iyl
 add a,22                ; 20 following instructions, two ED prefixes
 ld iyl,a
 ld a,iyh
 sub 182                 ; both returns, two OUTs, inner call and saves
 ld iyh,a
 call c,#5d00
 jp #4715

 ; 260. Avenger. NedoOS fetches code in 8000..BFFF and maps
 ; another quadrant for CALL. Never execute the guest bytes.
 ; C019+C009 are shared, so check both live before any coalesced OUT.
sameOut260:
 ld hl,(#8009)
 ld bc,#d5c5
 or a
 sbc hl,bc
 ret nz
 ld hl,(#800b)
 ld bc,#5759
 or a
 sbc hl,bc
 ret nz
 ld hl,(#800d)
 ld bc,#fd01
 or a
 sbc hl,bc
 ret nz
 ld hl,(#800f)
 ld bc,#edff
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8011)
 ld bc,#0659
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8013)
 ld bc,#edbf
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8015)
 ld bc,#d151
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8017)
 ld bc,#c9c1
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8019)
 ld bc,#f5c5
 or a
 sbc hl,bc
 ret nz
 ld hl,(#801b)
 ld bc,#7947
 or a
 sbc hl,bc
 ret nz
 ld hl,(#801d)
 ld bc,#cd48
 or a
 sbc hl,bc
 ret nz
 ld hl,(#801f)
 ld bc,#c009
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8021)
 ld bc,#c1f1
 or a
 sbc hl,bc
 ret nz
 ld a,(#8023)
 cp #c9
 ret
sameLine260:
 ld hl,(#817d)
 ld bc,#287e
 or a
 sbc hl,bc
 ret nz
 ld hl,(#817f)
 ld bc,#7fcb
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8181)
 ld bc,#000e
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8183)
 ld bc,#0228
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8185)
 ld bc,#ff0e
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8187)
 ld bc,#6f85
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8189)
 ld bc,#897c
 or a
 sbc hl,bc
 ret nz
 ld hl,(#818b)
 ld bc,#3a67
 or a
 sbc hl,bc
 ret nz
 ld hl,(#818d)
 ld bc,#c63b
 or a
 sbc hl,bc
 ret nz
 ld hl,(#818f)
 ld bc,#5f87
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8191)
 ld bc,#cd4d
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8193)
 ld bc,#c019
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8195)
 ld bc,#3c7b
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8197)
 ld bc,#cd4c
 or a
 sbc hl,bc
 ret nz
 ld hl,(#8199)
 ld bc,#c019
 or a
 sbc hl,bc
 ret nz
 ld hl,(#819b)
 ld bc,#7edd
 or a
 sbc hl,bc
 ret nz
 ld hl,(#819d)
 ld bc,#4f06
 or a
 sbc hl,bc
 ret nz
 ld hl,(#819f)
 ld bc,#3b3a
 or a
 sbc hl,bc
 ret nz
 ld hl,(#81a1)
 ld bc,#c6c6
 or a
 sbc hl,bc
 ret nz
 ld hl,(#81a3)
 ld bc,#cd08
 or a
 sbc hl,bc
 ret nz
 ld hl,(#81a5)
 ld bc,#c019
 or a
 sbc hl,bc
 ret nz
 ret
idx260:
 ld a,d
 cp #81
 jp nz,#477a
 ld a,e
 cp #7d
 jr z,.common
 cp #a8
 jp nz,#477a
.common:
 ld a,(#44b1)
 cp #c0
 jp nz,#477a
 ld a,(#4715)
 cp #fd
 jp nz,#477a
 ld a,(#470b)
 or a
 jp nz,#477a
 ld a,ixh
 sub #c6
 cp 2
 jp nc,#477a
 ld hl,(#53b7)
 ld a,h
 cp #7f
 jp nz,#477a
 ld a,l
 cp 12
 jp c,#477a
 ld a,e
 cp #a8
 jp z,bits260
 ld a,(#5d3a)
 cp 4
 jp c,#477a
 ld a,(#863b)
 cp 3
 jp nc,#477a
 call sameLine260
 jp nz,#477a
 call sameOut260
 jp nz,#477a
 ; Signed displacement onto the guest HL. Never modify real IX.
 ld a,ixl
 ld l,a
 ld a,ixh
 sub #40
 ld h,a
 ld bc,6
 add hl,bc
 ld c,(hl)
 ld a,l
 add a,34
 ld l,a
 jr nc,.high
 inc h
.high:
 ld a,(hl)
 ld b,45
 exx
 ld c,0
 bit 7,a
 jr z,.with
 dec c
 inc iyl
 exx
 ld b,47
 exx
.with:
 add a,l
 ld l,a
 ld a,h
 adc a,c
 ld h,a
 ld a,1
 ld (#70f6),a
 ld a,(#863b)
 add a,a
 ld e,a
 ld (#456c),a
 ld a,l
 call #569b
 ld a,e
 inc a
 ld (#456c),a
 ld a,h
 call #569b
 exx
 ld a,c
 exx
 ld c,a
 ld a,(#863b)
 add a,8
 ex af,af'
 exx
 ; The DD path has already charged 4T / two M1. Last C019
 ; handled by the original 259 six-word stack and I/O path.
 ld a,iyl
 add a,68
 ld iyl,a
 ld a,iyh
 sub b
 ld iyh,a
 ld a,(#5d3a)
 sbc a,2
 ld (#5d3a),a
 ld hl,(#53b7)
 ld de,#81a5
 jp avOut260
bits260:
 ; The branches producing noise or envelope writes stay interpreted.
 ld a,(#5d3a)
 cp 3
 jp c,#477a
 ld a,ixl
 ld l,a
 ld a,ixh
 sub #40
 ld h,a
 inc hl
 inc hl
 ld a,(hl)
 and #44
 jp nz,#477a
 call sameOut260
 jp nz,#477a
 push de
 ld hl,.ops
 ld b,5
 call equal260
 jr nz,.skip
 ld de,#81b5
 ld b,6
 call equal260
 jr nz,.skip
 ld de,#81e1
 ld b,11
 call equal260
.skip:
 pop de
 jp nz,#477a
 ld a,#7e
 ld (#53c5),a
 ld a,(#863a)
 or #80
 exx
 ld c,a
 exx
 ld a,7
 ex af,af'
 debit258 108,9
 ld hl,(#53b7)
 ld de,#81ea
 jp avOut260
.ops:
 db #cb,2,#56,#28,8
 db #dd,#cb,2,#76,#28,#26
 db #3a,#3a,#c6,#f6,#80,#4f,#3e,7,#cd,#19,#c0
equal260:
 ld a,(de)
 cp (hl)
 ret nz
 inc de
 inc hl
 djnz equal260
 ret
mix260:
 ; Only the C1ED caller of C226. Pure guest RAM update at C63A.
 cp #26
 jp nz,#4938
 ld a,d
 cp #81
 jp nz,#4938
 ld a,e
 cp #ee
 jp nz,#4938
 ld a,(#81ef)
 cp #c2
 jp nz,#4938
 ld a,(#44b1)
 cp #c0
 jp nz,#4938
 ld a,(#4715)
 cp #fd
 jp nz,#4938
 ld a,(#863b)
 cp 3
 jp nc,#4938
 ld hl,(#53b7)
 ld a,h
 cp #7f
 jp nz,#4938
 ld a,l
 cp 2
 jp c,#4938
 ld a,(#5d3a)
 cp 2
 jp c,#4938
 push de
 ld hl,.ops
 ld de,#8226
 ld b,30
 call equal260
 pop de
 jp nz,#4938
 ld hl,(#53b7)
 call #44c0
 dec hl
 ld (hl),#c1
 dec hl
 ld (hl),#f0
 ld a,(#863b)
 add a,a
 add a,a
 ld c,a
 ld b,0
 ld hl,.mask
 add hl,bc
 ld a,(hl)
 inc hl
 exx
 ld d,a
 exx
 ld a,(hl)
 inc hl
 exx
 ld e,a
 ld a,(#863a)
 and e
 or d
 ld (#863a),a
 ex af,af'
 exx
 ld a,iyl
 add a,(hl)
 ld iyl,a
 inc hl
 ld a,iyh
 sub (hl)
 ld iyh,a
 call c,#5d00
 ld de,#81f0
 jp #4715
.mask:
 db 8,#fe,13,102
 db 16,#fd,21,145
 db 32,#fb,29,188
.ops:
 db #3a,#3b,#c6,#16,8,#1e,1,#b7,#28,7,#3d,#cb,2,#cb,3
 db #18,#f6,#7b,#ee,#ff,#5f,#3a,#3a,#c6,#a3,#b2,#32,#3a,#c6,#c9
av_limit258:
 ASSERT $<=guestBit258
 ENT

 ; 259. Optional full 14-register send, only for the already checked
 ; waitBox family. Revalidate the caller AND subroutine in live RAM.
 ; All are in the same VM quadrant as the PC. No 2nd copy/remapping.
boxSrc259:
 DISP waitFlag
boxLoop259:
 live258 #bdc7,#4a45
 ld a,(#5d3a)
 cp 8
 jp c,#4a45
 ld hl,(#53b7)
 ld a,h
 cp #ff
 jp nz,#4a45
 ld a,l
 cp 4
 jp c,#4a45
 ld hl,#bdb8
 ld bc,#568a
 call .cmp14
 jp nz,#4a45
 ld bc,.caller
 call .cmp14
 jp nz,#4a45
 ; PUSHed return address and final BC stay in guest RAM. FFxx
 ; is disjoint from the routine, table, and caller, also when SP=FF04.
 ld hl,(#53b7)
 res 6,h
 dec hl
 ld (hl),#fd
 dec hl
 ld (hl),#d2
 dec hl
 ld (hl),1
 dec hl
 exx
 ld a,c
 exx
 ld (hl),a
 ld a,1
 ld (#70f6),a
 exx
 ld hl,#ba12
 ld d,0
 ld b,14
.loop:
 ld e,(hl)
 inc hl
 ld a,d
 ld (#456c),a
 ld a,e
 exx
 ld bc,#bffd
 call #44de
 exx
 ex af,af'
 inc d
 ex af,af'
 djnz .loop
 set 6,h
 exx
 debit258 1717,198
 ld de,#bdd4
 jp #4715
.cmp14:
 push de
 ld d,14
.byte:
 ld a,(bc)
 cp (hl)
 jr nz,.ret
 inc bc
 inc hl
 dec d
 jr nz,.byte
 cp a
.ret:
 pop de
 ret
.caller:
 db #21,#12,#fa,#16,#00,#06,#0e,#5e,#23,#cd,#b8,#fd,#10,#f9
 ; Residual NOP/DJNZ after a VM boundary. Fuse only taken iterations.
 ; The final DJNZ and its five fewer clocks belong to the normal decoder.
boxTail263:
 live258 #bc8b,#49a5
 ld hl,(#bc89)
 ld bc,#1000
 or a
 sbc hl,bc
 jp nz,#49a5
 ld a,(de)
 cp #fd
 jp nz,#49a5
.loop:
 ld a,(#5d3a)
 cp 2
 jp c,#49a5
 exx
 ld a,b
 cp 13
 jr c,.out
 sub 12
 ld b,a
 exx
 debit258 204,24
 jr .loop
.out:
 exx
 jp #49a5
boxEnd259:
 ASSERT boxEnd259<=guestBit258
 ENT

 ; Only the Short6 (AE) or Short4 family. Replace dormant waitFlag,
 ; never checkWait, wait6, waitK, their bounds or the restore code.
 ; Unlike the live fetch window, the detection window is C000..FFFF.
 ; Matching a shared delay loop alone must not change LD E,(HL).
checkAce260:
 ld bc,#ee46
 ld iy,7
 call tag258
 dd #795c0ecf
 ret nz
 ld bc,#ee32
 ld iy,13
 call tag258
 dd #a08725b2
 ret nz
 ld hl,aceCode260
 jr bindSend260
checkKen260:
 ld bc,#c250
 ld iy,7
 call tag258
 dd #8992e835
 ret nz
 ld bc,#c011
 ld iy,13
 call tag258
 dd #d78ae333
 ret nz
 ld hl,kenCode260
bindSend260:
 ld de,waitFlag
 ld bc,sendEnd260-waitFlag
 ldir
 ld hl,waitFlag
 ld (#725f),hl
 ret
 MACRO send11_260 src,pc0,writer,tab,stack,rev
src:
 DISP waitFlag
 ; LD E,(HL) has paid 7T, R+1. DE points to the NEXT opcode.
 ld a,d
 cp high ((pc0 & #3fff)+#8000)
 jp nz,.vm
 ld a,e
 cp low (pc0+1)
 jp nz,.vm
 ld a,(#44b1)
 cp high (pc0 & #c000)
 jp nz,.vm
 ld a,(#4715)
 cp #fd
 jp nz,.vm
 ld a,(#470b)
 or a
 jp nz,.vm
 ld a,(#5d3a)
 cp 2
 jp c,.vm
 ld hl,(#53b7)
 ld a,h
 cp stack
 jp nz,.vm
 ld a,l
 cp 4
 jp c,.vm
 exx
 ; A split group may re-enter only with coherent live B,D,HL.
 ld a,d
 cp 11
 jp nc,.bad
 add a,b
 cp 11
 jp nz,.bad
 ld a,h
 cp high tab
 jp nz,.bad
 ld a,l
 sub d
 cp low tab
 jp nz,.bad
 exx
 ld hl,0+(pc0 & #3fff)+#8000
 ld bc,.caller
 call .verify
 jp nz,.vm
 ld hl,0+(writer & #3fff)+#8000
 call .verify
 jp nz,.vm
 ; Count whole CALLs before emitting anything. A positive biased
 ; high byte >=2 guarantees at least one full pass. Charge only
 ; the work done, re-enter at the next LD E,(HL) when out of room.
 exx
 ld a,b
 exx
 ld b,a
 ld c,0
 ld a,(#5d3a)
 dec a
 ld h,a
 ld a,iyh
 ld l,a
 ld de,7
 add hl,de
 ld de,119
 ld a,iyl
 dec a
.pay:
 or a
 sbc hl,de
 jr c,.cut
 add a,14
 inc c
 djnz .pay
 ld de,5
.cut:
 add hl,de
 ld iyl,a
 ld a,l
 ld iyh,a
 inc h
 ld a,h
 ld (#5d3a),a
 ld a,c
 ld (.count+1),a
 ld a,b
 ld (.left+1),a
 inc a
 ld (.pushed+1),a
 ; Map the stack by the NedoOS ledger, exactly as the regular CALL.
 ; Original caller, target and live table do not overlap this range.
 ld hl,(#53b7)
 call #44c0
 dec hl
 ld (hl),high (pc0+5)
 dec hl
 ld (hl),low (pc0+5)
 dec hl
.pushed:
 ld (hl),1
 dec hl
 exx
 ld a,c
 exx
 ld (hl),a
 ld a,1
 ld (#70f6),a
 exx
.count:
 ld b,0
 IF rev==2
 res 6,h
 ENDIF
.loop:
 ld e,(hl)
 inc hl
 ld a,d
 ld (#456c),a
 ld a,e
 call #569b
 ex af,af'
 inc d
 ex af,af'
 djnz .loop
 IF rev==2
 set 6,h
 ENDIF
.left:
 ld b,0
 ld a,b
 exx
 or a
 ld de,0+(pc0 & #3fff)+#8007
 jp z,#4715
 ld de,0+(pc0 & #3fff)+#8000
 jp #4715
.bad:
 exx
.vm:
 ld a,#5e
 jp #4c59
.verify:
 ld a,(bc)
 inc bc
 push de
 ld d,a
.v:
 ld a,(bc)
 cp (hl)
 jr nz,.ret
 inc hl
 inc bc
 dec d
 jr nz,.v
.ret:
 pop de
 ret
.caller:
 db 7,#5e,#23,#cd
 dw writer
 db #10,#f9
 db 13,#c5,#01,#fd,#ff,#ed,#51,#06,#bf,#ed,#59
 IF rev==1
 db #14,#c1,#c9
 ELSE
 db #c1,#14,#c9
 ENDIF
 ds waitFlag+304-$,0
 IF rev==1
sendEnd260:
 ELSE
 ASSERT $==sendEnd260
 ENDIF
 ASSERT $<=wait6
 ENT
 ENDM
 send11_260 aceCode260,#ae46,#ae32,#aea3,#ab,1
 send11_260 kenCode260,#c250,#c011,#c390,#bf,2
