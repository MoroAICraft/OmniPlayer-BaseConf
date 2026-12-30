 DEVICE ZXSPECTRUM128
 INCLUDE "defs249.inc"
 ORG #5408
init:
 ; The VM register file is complete at 40E7. Mute both chips first.
 call #4232
 xor a
 ld (base),a
 dec a
 ld (selected),a
 ld (other),a
 ld hl,#456e
 ld (#450b),hl
 ld (#4553),hl
 xor a
 ld hl,shadow
 ld b,16
.clear:
 ld (hl),a
 inc hl
 djnz .clear
 ld a,'3'
 ld (channels),a
 ld a,'1'
 ld (count),a
 ld (#42f1),a
 ld hl,(#782b)
 dec l
 ret nz
 ld a,h
 cp 2
 ret nz
 ld a,(#7808)
 rst #20
 push ix
 call match
 pop ix
 jp #413b
match:
 ld hl,#8201
 ld de,sig
 ld b,12
 call compare
 ret nz
 ld hl,#834b
 ld b,13
 call compare
 ret nz
 ld a,(#0ffb)
 cp 2
 jr c,load249
 ld hl,(#7827)
 dec l
 dec l
 ld a,l
 or h
 jr nz,load249
 ld a,2
 ld (#53a4),a
load249:
 jp alloc249
 ASSERT $==compare
 SAVEBIN "init249.bin",#5408,$-#5408
 ; The startup-only code moved intact (except for its local CALL) into
 ; the same extension used by the board adapter. No new resident page.
 ; 6200..6230 and 77DD..77FF never overlap playback tables or 7800.
 ORG #6200
alloc249:
 call #6400
 ld a,h
 or a
 ret nz
 ld a,l
 ld (#780e),a
 ld de,file249
 ld c,#43
 call #0e24
 or a
 jp nz,#641f
 ld a,b
 ld (#7810),a
 ld hl,bytes249
 ld (#7819),hl
 call #64a6
 push hl
 call #64d5
 pop hl
 ld bc,bytes249
 or a
 sbc hl,bc
 jp verify249
 ASSERT $<=#6231
 SAVEBIN "alloc249.bin",#6200,$-#6200
 ORG #77dd
verify249:
 jp nz,#641f
 ld hl,#8000
 ld de,-sum249
 jp add249
file249:
 db "/bin/gp/gpay249.bin",0,0
 ASSERT $<=#7800
 SAVEBIN "verify249.bin",#77dd,$-#77dd
 ; Padding behind RET, RET, JP (HL). 425A is *not* resident space:
 ; gperr refreshes its message there before every load.
 ORG #58f6
add249:
 ld a,(hl)
 add a,e
 ld e,a
 jr nc,.skip
 inc d
.skip:
 inc hl
 jp again249
 ASSERT $<=#5900
 SAVEBIN "add249.bin",#58f6,$-#58f6
 ORG #5df6
again249:
 dec bc
 ld a,b
 or c
 jp nz,add249
 jp ready249
 ASSERT $<=#5e00
 SAVEBIN "again249.bin",#5df6,$-#5df6
 ORG #74f7
ready249:
 ld a,d
 or e
 call z,#8000
 jp #641f
 ASSERT $<=#74ff
 SAVEBIN "ready249.bin",#74f7,$-#74f7
