 DEVICE ZXSPECTRUM128
 ; Only the caller at #6984. IX still points at the parser's frame.
 ; Verified little-endian clock remains at (SP), as passed to #764A.
 ORG #6984
initPeriod:
 ld de,#f000
 ld hl,#1ab3
 call divPeriod
 jr callSet
plainPeriod:
 ld bc,#5d4a
 ld a,#2a
 jp patchPeriod
callSet:
 call setPeriod
 ASSERT $<=#699a
 ds #699a-$,0
 SAVEBIN "init266.bin",initPeriod,$-initPeriod
 ORG #682a
divPeriod:
 ; Original #764a frame layout. 16 additional zero bits after the
 ; 32-bit numerator yield Q24 in HL:DE. No quotient bit reaches bit 31
 ; while shifting: clock >= 500000 gives a Q8 integer <= 896.
 push ix
 ld ix,0
 add ix,sp
 push hl
 push de
 xor a
 ld l,a
 ld h,a
 ld d,a
 ld e,a
 ld c,48
 jp #7664
setPeriod:
 ; Keep the original calls for exact Q8 clocks (including the hardware
 ; 1 MHz switch) and for higher-rate sources. Reading bytes from the
 ; ordinary player slot never requires paging or a timer change.
 ld a,d
 or e
 jr z,.plain
 ld a,(#7517)
 or a
 jr nz,.plain
 ld a,(#7516)
 cp 51
 jr nc,.plain
 ; Round the 16-bit residual upward, retaining exact half ties. If the
 ; low word overflows, the coefficient fits the normal path again.
 inc de
 ld a,d
 or e
 jp nz,extended
 inc hl
.plain:
 jp plainPeriod
divEnd:
 ASSERT $<=#685a
 SAVEBIN "div266.bin",divPeriod,$-divPeriod
 ORG #6ce5
extended:
 ld (extra+1),de
 ld bc,mulPeriod
 ld a,#21
patchPeriod:
 ; Called only during load, before D5 and with the old song disabled.
 ; Bind all three CALL operands (tone/noise/envelope), including on
 ; reload. Force the original unity test false only for Q24: LD HL,nn
 ; instead of LD HL,(nn). HL is replaced immediately on the scale path.
 ld (#6c6d),bc
 ld (#6c83),bc
 ld (#6c95),bc
 ; Either compare actual Q8 or force scaling for non-integral Q8.
 ld (#6c51),a
 ex de,hl
 jp #4a41
mulPeriod:
 ; HL=P. Preserve the existing #5d63 stack layout (limit, then period).
 ; For the fractional tail r, return floor(P*r / 65536) via 16
 ; right-shift additions. RR H takes a possible seventeenth bit.
 push de
 push hl
 ex de,hl
extra:
 ld hl,0
 ld c,l
 ld a,h
 ld hl,0
 ld b,16
.sub:
 srl a
 rr c
 jr nc,.skip
 add hl,de
.skip:
 rr h
 rr l
 djnz .sub
 ; B=C=0 after 16 iterations. Form P * (Q8 & 255) in A:HL,
 ; then add the tail before the existing half-up rounding and clamp.
 push hl
 ld h,b
 ld l,c
 ld a,(#7522)
 ld c,a
 ld b,8
 xor a
.next:
 add hl,hl
 rla
 sla c
 jr nc,.plain
 add hl,de
 adc a,0
.plain:
 djnz .next
 pop de
 add hl,de
 adc a,0
 jp #5d63
mulEnd:
 ASSERT $<=#6d37
 SAVEBIN "mul266.bin",extended,$-extended
