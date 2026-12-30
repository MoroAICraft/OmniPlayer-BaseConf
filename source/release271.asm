; BaseConf GP slot 7, stop only. The load, timer and pause paths retain
; the stock #6B94 handler and byte-identical instruction timing.
 DEVICE ZXSPECTRUM128
 ORG #7c9e
fmState271:
 ld a,(#401f)  ; #65ec restores this byte to the original operand
 or a
 jp nz,#6b94
 ld a,(#01f3)
 dec a
 jp nz,#6b94
 ; Reproduce #67f4 -> #65e6 -> #5ecd up to (but not including) the
 ; final register scrub. No new or prolonged DI and no new system timer.
 call #6143
 call #65ec
 ld a,(#3efa)
 ld hl,#4575
 ld c,#d5
 ex af,af'
 call #0005
 call fmStop271
 call #5ed9
 jp #6b97
fmStateEnd271:
 ASSERT $<=#7cc8
 SAVEBIN "fmState271.bin",fmState271,$-fmState271
 ORG #61ab
fmStop271:
 ld de,#ffbf
 ld c,#fd
 call #4d09
 call .chip
 call #4d0f
 call .chip
 ld hl,2900
.hold:
 dec hl
 ld a,h
 or l
 jr nz,.hold
 ret
.chip:
 ld a,#0f
 ex af,af'
 ld a,#80
.put:
 call #4ce6
 inc a
 ld l,a
 and 3
 cp 3
 ld a,l
 jr nz,.put
 inc a
 bit 4,a
 jr z,.put
 xor a
 ex af,af'
 ld a,#28
.key:
 call #4ce6
 ex af,af'
 inc a
 cp 3
 jr z,.last
 ex af,af'
 jr .key
.last:
 ex af,af'
 ret
fmEnd271:
 ASSERT $<=#6200
 SAVEBIN "fmStop271.bin",fmStop271,$-fmStop271
