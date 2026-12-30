 DEVICE ZXSPECTRUM128
 ; Optional AY preparation overlay. 8000..BFFF belongs to this call only.
 ; The input is the first 16 KiB of the AY VM, read at C000. Never call
 ; guest code on the host. Both decodes must succeed before the first
 ; guest write. The ordinary emulator owns INIT and playback otherwise.
 MACRO bit249
 add a,a
 call z,refill249
 ENDM
 MACRO bits249 count
 DUP count
 bit249
 rl c
 EDUP
 ENDM
 ORG #8000
prepare249:
 ld (restore249+1),sp
 ld a,(#7808)
 rst #28
 ld hl,(#c000)
 ld de,#cdf3
 or a
 sbc hl,de
 ret nz
 ld hl,(#c002)
 ld de,#0201
 or a
 sbc hl,de
 ret nz
 ld hl,(#782d)
 ld a,h
 or l
 ret nz
 ld hl,(#7829)
 inc hl
 ld a,h
 or l
 ret nz
 ; fingerprint of all 1088 bytes of INIT, IRQ and packed replay code.
 ; CRC-32 (IEEE) over 0201..0640, in addition to the slot's prefix.
 ; Four byte planes in the scratch output area (only needed once).
 ld l,#ff
 ld d,l
 ld e,l
 ld ixh,#ff
 ld bc,#c201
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
 cp #c6
 jr nz,.crc
 ld a,c
 cp #41
 jr nz,.crc
 ld a,ixh
 cp #f6
 ret nz
 ld a,d
 cp #d0
 ret nz
 ld a,e
 cp #f2
 ret nz
 ld a,l
 cp #c1
 ret nz
 ; Measure packed payload, including two length bytes and depth.
 ld hl,(#c86d)
 ld de,4
 or a
 sbc hl,de
 ret c
 ld de,#c86f+4
 add hl,de
 ret c
 dec hl
 ld a,(hl)
 cp 9
 ret nz
 dec hl
 ld d,(hl)
 dec hl
 ld e,(hl)
 dec hl
 ld (stream249+1),hl
 ld a,d
 or e
 ret z
 ; Only smaller packed inputs. Neither length nor a copy can wrap.
 push hl
 ld hl,(#c86d)
 or a
 sbc hl,de
 pop hl
 ret nc
 ld (length249+2),de
 ld hl,#086f+40
 add hl,de
 ret c
 ld bc,#4001
 sbc hl,bc
 ret nc
 ; Decode backwards. Each output interval is private and disjoint.
 ld hl,#c63d
 ld bc,#c36e
 ld de,code249
 ld ix,#4ff
 call decode249
stream249:
 ld hl,0
 ld bc,#c86f
 ld de,music249
length249:
 ld ix,0
 call decode249
 ; The guest's final LDIR shifts the unpacked stream down by two.
 ld hl,code249
 ld de,#c36e
 ld bc,#4ff
 ldir
 ld bc,(length249+2)
 ldir
 dec hl
 dec hl
 ldi
 ldi
 ; Resume at the original 0227 prior to IM2, the sound routines
 ; and the first HALT. Same VM stack/selector as DI / LD SP / CP 2.
 ld a,(#53a4)
 cp 2
 jr z,.stereo
 xor a
 ld (#c34d),a
.stereo:
 ld hl,#01ff
 ld (#53b7),hl
 ld hl,#0227
 ld (#53ab),hl
 ret
restore249:
 ld sp,0
 ret

 ; HL addresses the last input byte, BC the first. DE = output
 ; base, IX = decoded count. No input or output pointer wraps.
decode249:
 ld (limit249+1),bc
 push bc
 add ix,de
 ld (ceiling249+1),ix
 push hl
 exx
 pop hl
 pop de
 exx
 ld a,#80
 ld (floor249+1),de
 ld (done249+1),de
 dec ix
 push ix
 pop de
next249:
 bit249
 jr c,sequence249
 ; One byte always fits here. A completed block never re-enters.
 ld l,1
 jr literals249
sequence249:
 bit249
 jr c,two249
 bit249
 jr c,four249
 bit249
 jp nc,long249
 ld c,0
 bits249 4
 ld hl,8
 ld b,0
 add hl,bc
 inc c
 bit 4,c
 jp z,match249
 ld c,0
 bits249 5
 ld hl,14
 add hl,bc
literal249:
 call room249
literals249:
.loop:
 call byte249
 ex de,hl
 ld (hl),c
 ex de,hl
 dec de
 dec l
 jr nz,.loop
 jp done249
two249:
 ld c,1
 bits249 1
 jr short249
four249:
 ld c,1
 bits249 2
short249:
 ld l,c
 ld h,0
 jr match249
long249:
 ld hl,23
.more:
 call byte249
 ld b,0
 add hl,bc
 jp c,restore249
 inc c
 jr z,.more
match249:
 call room249
 push hl
 bit249
 jr c,far249
 bit249
 jr nc,medium249
 ld c,0
 bits249 5
 ld hl,1
 jr offset249
medium249:
 ld hl,33
 jr nine249
far249:
 ld hl,545
nine249:
 bit249
 jr nc,.low
 inc h
.low:
 call byte249
offset249:
 ld b,0
 add hl,bc
 add hl,de
 jp c,restore249
ceiling249:
 ld bc,0
 or a
 sbc hl,bc
 jp nc,restore249
 add hl,bc
 pop bc
 lddr
done249:
 ld hl,0
 or a
 sbc hl,de
 jp c,next249
 jp z,next249
 ; Exactly one byte below the low bound. Byte-aligned streams can have one pad byte.
 exx
 inc hl
limit249:
 ld bc,0
 or a
 sbc hl,bc
 ld a,h
 or a
 jp nz,restore249
 ld a,l
 cp 2
 exx
 jp nc,restore249
 ret
room249:
 push de
 push hl
 ex de,hl
 or a
 sbc hl,de
 jp c,restore249
 inc hl
floor249:
 ld bc,0
 or a
 sbc hl,bc
 jp c,restore249
 pop hl
 pop de
 ret
byte249:
 bits249 8
 ret
refill249:
 exx
 ; Starting at or above the floor, we must visit (floor - 1)
 ; before any lower address. Both packed ranges start inside C000.
 ld a,h
 cp d
 jr nz,.read
 ld a,l
 cp e
 jp c,restore249
.read:
 ld a,(hl)
 dec hl
 scf
 rla
 exx
 ret
end249:
 ASSERT $<=#8380
code249 EQU #8380
music249 EQU code249+#4ff
 ASSERT music249+#4000-#086f-40<=#c000
 ORG #8400
 INCBIN "crc249.dat"
 ASSERT $=#8800
 SAVEBIN "gpay249.bin",#8000,$-#8000
