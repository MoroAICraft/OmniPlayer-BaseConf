 ; BaseConf uses the OPL4 overflow bit. 19 * 36 * 4 clocks at
 ; 33.8688 MHz for timer 1, four times that for timer 2.
 ; Keep the original poll, IRQ acknowledge, mask and timer choice.
 ; Update the reload value only when the fractional divider carries.
setBpm:
 ld b,a
 cp 32
 jp c,#4f80
 ld l,a
 ld h,0
 add hl,hl
 ld de,divs-64
 add hl,de
 ld a,(hl)
 ld (fraction+1),a
 inc hl
 ld a,(hl)
 ld (floor+1),a
 ld a,128
 ld (phase+1),a
 ld a,b
 cp 125
 ld a,2
 jr nc,.store
 inc a
.store:
 ld (timer+1),a
 call choose
 jp #4f89
stepBpm:
 call #4fae
 call choose
 ret z
timer:
 ld e,2
 jp #441c
choose:
phase:
 ld a,128
fraction:
 add a,0
 ld (phase+1),a
floor:
 ld a,0
 sbc a,0
 ld d,a
lastCount:
 cp 0
 ret z
 ld (lastCount+1),a
 ret
divs:
 incbin "rates.bin"
