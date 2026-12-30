 DEVICE ZXSPECTRUM128
 ; Only the VGM leg enters this code. DE was the actual name at #40e6.
 ; Keep the original open error, disk cleanup and RAW/VGZ continuations.
 ORG #40eb
enter253:
 call #4400
 or a
 jr nz,.open
 call probe253
 jr z,#411f
 call #4c58
 call #4032
 ld hl,(#4014)
 ld a,l
 or h
 ret nz
 ld a,(#46e4)
 cp 2
 ret nz
 ld hl,#43b8
 ld (#4014),hl
 or 1
 ret
.open:
 call #7622
 jp #4032
 ASSERT $<=#4119
 ds #4119-$,0
 SAVEBIN "enter253.bin",enter253,$-enter253

 ORG #4421
raw253:
 call rewind253
 or a
 jp nz,bad253
 call #55fb
 jr #442e
 nop
 ASSERT $==#442e
 SAVEBIN "raw253.bin",raw253,$-raw253

 ; Factor the identical NedoOS handle operations. The native inflater
 ; reads ISIZE from the end of the same handle, then seeks to zero.
 ORG #5612
vgz253:
 call #4400
 or a
 ret nz
opened253:
 ld c,#da
 call file253
 call guard253
 or a
 sbc hl,bc
 jr nc,.ok
 dec de
.ok:
 ld c,#4a
 call file253
 ld de,#45e5
 ld hl,4
 call #440c
 call rewind253
 ld hl,(#45e5)
 ld a,(#45e7)
 call #5605
 jr #5652
rewind253:
 ld hl,0
 ld d,h
 ld e,l
 ld c,#4a
file253:
 ld a,(#440d)
 ld b,a
 jp 5
 ASSERT $<=#5652
 ds #5652-$,0
 SAVEBIN "seek253.bin",vgz253,$-vgz253

 ; #742A now references the actual control hint in mapped gpui.
 ; The previous duplicate literal and size guard provide 78 bytes.
 ; #45E5 is the existing 4-byte ISIZE/raw length field before allocation.
 ORG #7ee3
probe253:
 ld de,#45e5
 ld hl,4
 call #440c
 or a
 jr nz,bad253
 ld a,l
 cp 4
 jr nz,bad253
 ld hl,(#45e5)
 ld de,#8b1f
 sbc hl,de
 jp nz,raw253
 ld hl,(#45e7)
 ld a,h
 and #e0
 jr nz,bad253
 ld a,l
 cp 8
 jr nz,bad253
 ld a,#11
 call #3555
 jp opened253
guard253:
 ld a,d
 or e
 jr nz,.ok
 ld bc,18
 sbc hl,bc
 add hl,bc
 jr nc,.ok
 pop hl
bad253:
 call #4417
 ld hl,#43de
 ld (#4014),hl
 or 1
 ret
guard253.ok:
 ld bc,4
 ret
 ASSERT $<=#7f31
 ds #7f31-$,0
 SAVEBIN "probe253.bin",probe253,$-probe253
 
 ; gperr is mapped alongside gpui and e5. The old inline clear/draw
 ; loop is identical to #D248. Use the actual loading mode, which gpui
 ; initializes per open and the compressed VGM route sets via service 11.
 ORG #d29a
display253:
 ld a,(#b610)
 or a
 ld a,'M'
 jr z,.write
 ld a,'Z'
.write:
 ld (#d53f),a
 ld hl,#d535
 call #d248
 ld de,#0b1c
 call #83f7
 call tick253
 ASSERT $<=#d2b7
 ds #d2b7-$,0
 SAVEBIN "display253.bin",display253,$-display253

 ; Both unconditional JPs to the bounded timer waits stay untouched.
 ; Their unreachable tails are used only during the VGM format pass.
 ; The NedoOS frame callback is 50 Hz. With the hardware timer, the
 ; accepted request is already rendered at #7301. Record remains separate.
 ORG #4cf5
tick253:
 ld a,(#5068)
 cp #61
 ld hl,#dcb4
 jp z,#d238
 jr device253
 ASSERT $<=#4d05
 ds #4d05-$,0
 SAVEBIN "tick253.bin",tick253,$-tick253
 ORG #4d08
device253:
 ld hl,#d3fe
 call #d238
 ld hl,#7301
 jp #d238
 ASSERT $<=#4d18
 ds #4d18-$,0
 SAVEBIN "device253.bin",device253,$-device253

 ; #577A is the player poll, patched by the GP host to #01AC.
 ; NZ there means Esc only. The normal cleanup returns GP's cancel
 ; sentinel (word 1), which #C039/#C134 handle without auto-skip.
 ; An error at #758D or in the inflater does not run this branch.
 ORG #4f3a
poll253:
 call #577a
 ret z
 ld hl,1
 ld (#4014),hl
 ret
 ASSERT $<=#4f46
 ds #4f46-$,0
 SAVEBIN "poll253.bin",poll253,$-poll253
