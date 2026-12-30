 DEVICE ZXSPECTRUM128
; Banked BaseConf gpui, entered by the metadata scanner. No driver pages.
 ORG #9a7c
skipUnused:
 jr #9a97
reset:
 ld (#a4d1),a
 ld (fine+1),a
 ld a,(#9e25)
 rrca
 rrca
 rrca
 ld (#9a11),a
 xor a
 ret
fields: db 0,2,1,3,2,4,3,5
 ASSERT $<=#9a97
 SAVEBIN "init.bin",skipUnused,$-skipUnused
 ORG #9898
 call reset
 SAVEBIN "call.bin",#9898,3

 ORG #9d25
divide:
 ; 2.5 seconds * 2^24 divided by BPM. Quotient in HL:E.
 ld a,(#9e32)
 ld c,a
 ld b,24
 ld hl,#8000
 ld e,0
 ld a,2
.bit:
 sla e
 adc hl,hl
 rla
 jr c,.yes
 cp c
 jr c,.no
.yes:
 sub c
 inc e
.no:
 djnz .bit
 ld (#9e40),hl
 ld a,(#9e25)
 cp 2
 ld a,0
 jr nz,.put
 ld a,e
.put:
 ld (lsb+1),a
 ret
 ASSERT $<=#9d52
 SAVEBIN "div.bin",divide,$-divide

 ORG #9cb3
clock:
 ld hl,(#9e42)
 ld de,(#9e40)
.repeat:
 ld a,(#9e31)
 ld b,a
fine:
 ld a,0
lsb:
 add a,0
 adc hl,de
 call c,second
 djnz lsb
 ld (fine+1),a
 dec c
 jr nz,clock.repeat
 ld (#9e42),hl
 ASSERT $<=#9cd2
 ds #9cd2-$,0
 SAVEBIN "clock.bin",clock,$-clock

 ORG #9b67
cell:
 ld a,ixh
 cp #ff
 jp z,#9dd0
 push ix
 pop hl
 ld de,(#9e2a)
 or a
 sbc hl,de
 jp nc,#9dd0
 ld a,(ix+0)
 inc ix
 or a
 jr nz,payload
 ASSERT $<=#9b84
 ds #9b84-$,0
 SAVEBIN "cell.bin",cell,$-cell
 ORG #9b90
payload:
 ld c,a
 rlca
 rlca
 rlca
 and 7
 add a,low fields
 ld l,a
 ld h,high fields
 ld e,(hl)
 ld d,0
 add ix,de
 ld hl,(#9e2a)
 ld a,l
 sub ixl
 ld a,h
 sbc a,ixh
 jp c,#9d73
 bit 7,c
 jr z,cell
 ld a,(#9e3f)
 or a
 jr nz,cell
 ld a,c
 and 31
 ld (#9e3e),a
 ld b,(ix-2)
 ld l,a
 ASSERT $<=#9bc1
 ds #9bc1-$,0
 SAVEBIN "pay.bin",payload,$-payload
 ORG #a2a6
round:
 ld a,(#9e25)
 cp 2
 jr nz,.out
 ld de,(#9e42)
 ld hl,32768
 ld b,50
 xor a
.sum:
 add hl,de
 adc a,0
 djnz .sum
 cp 50
 jr c,.save
 call second
 xor a
.save:
 ld (#9e42),a
.out:
 ld hl,(#9e44)
 ret
second:
 push hl
 ld hl,(#9e44)
 inc hl
 ld (#9e44),hl
 pop hl
 ret
 ASSERT $<=#a2d7
 SAVEBIN "round.bin",round,$-round
 ORG #9d7a
 call round
 SAVEBIN "tail.bin",#9d7a,3
 ORG #a314
progress:
 ld de,0
 ld (#ba8a),de
 ld a,(#9e42)
 ld e,a
 ld b,50
.loop:
 add hl,de
 jr nc,.ok
 ld a,(#ba8a)
 inc a
 ld (#ba8a),a
.ok:
 ex de,hl
 ld hl,(#9e44)
 djnz .loop
 ld (#ba88),de
 jr #a339
 ASSERT $<=#a339
 SAVEBIN "progress.bin",progress,$-progress
