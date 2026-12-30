 DEVICE ZXSPECTRUM128
; gp.plr, e5. Called after the original raw/gzip decoder, never on a failed load.
 ORG #7f31
capture:
 ld (#5115),hl
 call check
 jp result
check:
 ld hl,(#7650)
 ld de,50
 or a
 sbc hl,de
 ret nz
 ld hl,(#7660)
 ld e,#cc
 sbc hl,de
 ret nz
 ld hl,(#7662)
 ld de,(#7652)
 ld a,d
 or e
 or h
 or l
 ret nz
 ld a,(#76a3)
 bit 6,a
 ret z
 ; Keep a 24-bit remaining count, and check the allocated page list
 ; independently. Never read a partial A0 payload past the end.
 ld bc,(#45e7)
 ld a,b
 or a
 ret nz
 ld de,(#45e5)
 ld a,d
 or a
 jr nz,.begin
 dec c
 ret m
.begin:
 dec d
 ld a,(#4a)
 push af
 push ix
 ld ix,#45e8
 ld b,0
 ld hl,#c100
 exx
 ld hl,(#7644)
 ld de,(#7646)
 ld bc,882
 exx
.scan:
 call .read
 cp #a0
 jr z,.write
 cp #62
 jr z,.wait
 cp #66
 jr nz,.done
 ld a,b
 cp 3
 jr nz,.done
 exx
 ld a,h
 or l
 or d
 or e
 exx
 jr nz,.done
 ld hl,882
 ld (#5115),hl
.done:
 pop ix
 pop af
 rst #20
 ret
.read:
 ld a,d
 or e
 jr nz,.avail
 dec c
 jp m,.end
.avail:
 dec de
 bit 6,h
 jr z,.mapped
 inc ix
 ld a,(#44bd)
 add a,#e9
 cp ixl
 jr z,.end
 ld a,(ix)
 push bc
 rst #20
 pop bc
 res 6,h
.mapped:
 ld a,(hl)
 inc hl
 ret
.end:
 pop hl
 jr .done
.write:
 call .read
 rlca
 jr c,.second
 set 0,b
 jr .valid
.second:
 set 1,b
.valid:
 cp 32
 jr nc,.done
 call .read
 jr .scan
.wait:
 exx
 or a
 sbc hl,bc
 jr nc,.ok
 dec de
 bit 7,d
 jr nz,.bad
.ok:
 exx
 jr .scan
.bad:
 exx
 jr .done
endScan:
 ASSERT $<=#8000
 SAVEBIN "scan.bin",capture,$-capture
 ; In 224 the optional length suffix was bypassed by JP #41f4.
 ORG #41d9
aygate:
 dec a
 cp 2
 jp nc,fail
 ld a,(#401f)
 xor 1
 ld (#401f),a
 ld d,a
 ld hl,#7ec6
 ld bc,#fffd
 jp second
fail:
 xor a
 ret
 ASSERT $<=#41f4
 SAVEBIN "gate.bin",#41d9,$-#41d9
 ; Shorten two diagnostics inside their original fixed buffers.
 ORG #4345
 db "VGM chip unavailable!",0
result:
 ; 882 samples, high byte nonzero. Keep the existing 50 Hz NedoOS
 ; callback #5061 and 882-sample step initialized by #40ad. Other
 ; streams retain the original rate and board-specific timer.
 ld hl,(#5115)
 ld a,l
 cp #72
 ret z
 ld hl,(#7650)
 ret
 ASSERT $<=#4366
 SAVEBIN "vresult.bin",#4345,$-#4345
 ORG #4366
reset:
 ld hl,735
 jp capture
 ASSERT $==#436c
 ORG #436c
 db "No NES APU support.",0
chip:
 out (c),a
 ld e,8
.reg:
 out (c),e
 ld a,d
 or a
 ld a,(hl)
 jr z,.write
 in a,(c)
 and #1f
 ld (hl),a
 xor a
.write:
 ld b,#bf
 out (c),a
 ld b,#ff
 inc hl
 inc e
 ld a,e
 cp 11
 jr c,.reg
 ret
 ASSERT $<=#439f
 SAVEBIN "vchip.bin",#4366,$-#4366
 ORG #43b8
 db "Not enough memory.",0
second:
 ld a,#fe
 call chip
 ld a,(#4205)
 rra
 ld a,#ff
 call nc,chip
 ld a,1
 or a
 ret
 ASSERT $<=#43de
 SAVEBIN "vsecond.bin",#43b8,$-#43b8
 ORG #7dd4
 ld hl,(#4205)
 ld a,h
 or a
 jp nz,fail
 ld a,l
 cp 8
 jp nz,aygate
 ASSERT $==#7de2
 SAVEBIN "dispatch.bin",#7dd4,$-#7dd4
