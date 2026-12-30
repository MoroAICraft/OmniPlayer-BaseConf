; BaseConf, MTC TFE only. Both #4000 and #8000 are mapped at the
; two existing ABI entry points below. Decompressor still runs in
; the TFE bank on the caller's low stack while #4000 is switched.
 DEVICE ZXSPECTRUM128
 INCLUDE "abi239.inc"
queue257 equ #6a8d
tail257 equ #6a6f
work257 equ #ad80
time257 equ #affb
 ASSERT work257+210*3<=time257
 ORG #7b58
source257:
 ld a,(m9_tfpage)
 ld (#9e41),a
 ld hl,(m9_tfsize)
 ld (#9da2),hl
 jp #a2e0
write257:
 ld (tf_channel),a
 ld a,l
 ld hl,2
 add hl,sp
 ld e,(hl)
 call m12_collect_fm
 cp #28
 call z,pair257
 cp #27
 jr nz,.end
 ld (bypass257),a
.end:
 pop hl
 inc sp
 jp (hl)
 ; Mirror standalone 7567. Delay only a unique normal OFF,ON pair.
 ; A retrigger or a partial operator mask retains the original order.
pair257:
 push af
 ld a,(tf_channel)
 cp 6
 jr nc,.bad
 ld c,a
 ld b,0
 ld hl,state257
 add hl,bc
 cp 3
 jr c,.low
 sub 3
.low:
 ld d,a
 ld a,(hl)
 or a
 jr nz,.next
 ld a,e
 cp d
 jr nz,.complex
 inc (hl)
 jr .end
.next:
 dec a
 jr nz,.complex
 ld a,d
 or #f0
 cp e
 jr nz,.complex
 inc (hl)
 ld hl,key257p
 add hl,bc
 add hl,bc
 ld de,(tail257)
 dec de
 dec de
 dec de
 ld (hl),e
 inc hl
 ld (hl),d
 jr .end
.complex:
 ld (hl),#ff
 jr .end
.bad:
 ld (bypass257),a
.end:
 pop af
 ret

 ; 8AEB/8B0F and 8B32/8B56 mark the two ranges per channel in the
 ; native 208 core. Keep the existing 210-event collection bound.
mark257:
 cp 24
 jr nc,.unsafe
 ld c,a
 and 3
 ld b,a
 inc a
 cp 2
 jr z,.close
 cp 4
 jr z,.close
 ld hl,(last257)
 ld de,(tail257)
 or a
 sbc hl,de
 jr nz,.unsafe
 jr .save
.close:
 ld de,(tail257)
 ld (last257),de
.save:
 ld a,c
 add a,a
 ld c,a
 ld b,0
 ld hl,marks257
 add hl,bc
 ld (hl),e
 inc hl
 ld (hl),d
 ret
.unsafe:
 ld a,1
 ld (bypass257),a
 ret
order257:
 ld hl,clear257
 ld de,clear257+1
 ld bc,end257-clear257-1
 xor a
 ld (hl),a
 ldir
 ld hl,queue257
 ld (last257),hl
 call #a724
 ld a,(#a09c)
 or a
 ret nz
 ld a,(bypass257)
 or a
 ret nz
 ld hl,(tail257)
 ld de,(last257)
 sbc hl,de
 ret nz
 ld hl,(tail257)
 ld de,queue257
 or a
 sbc hl,de
 ret z
 ret c
 ld (length257),hl
 ld de,631
 sbc hl,de
 ret nc
 push ix
 ld ix,marks257
 xor a
 ld (ch257),a
 ld de,work257
.loop:
 ld a,(ch257)
 ld c,a
 ld b,0
 ld hl,state257
 add hl,bc
 ld a,(hl)
 cp 2
 ld hl,0
 jr nz,.normal
 ld hl,key257p
 add hl,bc
 add hl,bc
 ld a,(hl)
 inc hl
 ld h,(hl)
 ld l,a
.normal:
 ld (on257),hl
 call range257
 jr c,.leave
 call range257
 jr c,.leave
 ld hl,(on257)
 ld a,h
 or l
 jr z,.advance
 call emit257
 jr c,.leave
.advance:
 ld a,(ch257)
 inc a
 ld (ch257),a
 cp 6
 jr nz,.loop
 ; Nothing committed unless every single event fits and the final
 ; byte count matches the original ordered queue.
 ld hl,work257
 ld bc,(length257)
 add hl,bc
 or a
 sbc hl,de
 jr nz,.leave
 ld hl,work257
 ld de,queue257
 ldir
.leave:
 pop ix
 ret
range257:
 ld l,(ix+0)
 ld h,(ix+1)
 ld c,(ix+2)
 ld b,(ix+3)
 push de
 ld de,4
 add ix,de
 pop de
.loop:
 or a
 sbc hl,bc
 add hl,bc
 jr z,.done
 jr nc,.bad
 push bc
 ld bc,(on257)
 or a
 sbc hl,bc
 add hl,bc
 pop bc
 jr z,.skip
 push bc
 call emit257
 pop bc
 ret c
 jr .loop
.skip:
 inc hl
 inc hl
 inc hl
 jr .loop
.done:
 or a
 ret
.bad:
 scf
 ret
emit257:
 ld a,d
 cp high (work257+627)
 jr c,.emit
 jr nz,.bad
 ld a,e
 cp low (work257+628)
 jr nc,.bad
.emit:
 ldi
 ldi
 ldi
 or a
 ret
.bad:
 scf
 ret
length257: dw 0
last257: dw 0
on257: dw 0
ch257: db 0
clear257:
bypass257: db 0
state257: ds 6,0
key257p: ds 12,0
marks257: ds 48,0
end257:
 ASSERT $<=#7da0
 SAVEBIN "fm257.bin",source257,$-source257
