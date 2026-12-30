 DEVICE ZXSPECTRUM128
 ; Slot 13. AY VM page #54 used to be a 256 byte single-instruction
 ; scratch. Direct every RLD / RRD / CPI / CPD / LDI proxy to the same
 ; one byte. Guest pointers have already been saved by the interpreter.
 ORG #5400
two:
 ld de,#54ff
one:
 ld hl,#54ff
 ld (hl),a
 ret
init:
 ld (#53a3),hl
 xor a
 ld (base),a
 dec a
 ld (selected),a
 ld (other),a
 push hl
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
 pop hl
 ld a,(#0ffb)
 cp 2
 ret c
 ld a,h
 or a
 ret nz
 ld a,l
 cp 2
 ret nz
 ld de,(#782b)
 ld a,d
 cp 2
 ret nz
 dec e
 ret nz
 push hl
 ld a,(#4a)
 push af
 ld a,(#7808)
 rst #20
 call match
 pop af
 rst #20
 pop hl
 ret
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
 ld a,2
 ld (#53a4),a
 ret
compare:
 ld a,(de)
 cp (hl)
 ret nz
 inc hl
 inc de
 djnz compare
 ret
sig:
 db #f3,#31,#ff,#01,#fe,#02,#28,#04,#af,#32,#4d,#03
 db #3e,#fe,#3c,#32,#4c,#03,#f6,#fe,#01,#fd,#ff,#ed,#79
index:
 ld a,d
 cp #fe
 jr c,.normal
 ld a,c
 cp #fd
 jr nz,.normal
 ld a,b
 cp #ff
 jr nz,.normal
 ld a,(#0ffb)
 cp 2
 jr c,.normal
 ld a,(#470b)
 or a
 jr nz,.normal
 ld a,(base)
 or a
 jr nz,.known
 ld a,d
 ld (base),a
 jp #4525
.known:
 xor d
 cpl
 ld hl,selected
 cp (hl)
 jp z,#4525
 ld (hl),a
 ld hl,#456e
 inc a
 jr z,.switch
 ld hl,shadow
.switch:
 ld (#450b),hl
 ld (#4553),hl
 ld a,(other)
 ld hl,#456c
 ld d,(hl)
 ld (hl),a
 ld a,d
 ld (other),a
 jp #4525
.normal:
 ld a,d
 ld (#456c),a
 jp #4525
base: db 0
selected: db #ff
other: db #ff
vol: ds 3
end54:
 ASSERT $<=#54ff
 SAVEBIN "ay54.bin",#5400,$-#5400
 ; The previous CB table consists of 4 for register operations,
 ; 8 for BIT (HL) and 11 for all other CB (HL) operations.
 ORG #6100
cb:
 ld a,l
 and 7
 cp 6
 ld a,iyh
 jr z,.mem
 sub 4
 ret
.mem:
 ld a,l
 and #c0
 cp #40
 ld a,iyh
 jr z,.bit
 sub 11
 ret
.bit:
 sub 8
 ret
 ; The card with a shared selector goes through the slot's own
 ; masked output helper. Only valid audio writes enable the dual label.
send:
 ld a,(selected)
 cp #ff
 jr z,selectChip
 ld a,(#456c)
 cp 14
 jr nc,.snd
 ld a,'6'
 ld (channels),a
 ld a,'2'
 ld (count),a
.snd:
 ld a,#fe
selectChip:
 push hl
 ld hl,(#0ffb)
 ld l,a
 ld a,h
 cp 10
 ld a,l
 pop hl
 jp z,#7fd1
 out (c),a
 ret
stop:
 ld bc,#fffd
 ld a,(#0ffb)
 cp 2
 ret c
 ld a,#fe
 call selectChip
 call #4239
 ld b,#ff
 ret
pause:
 call #75a7
 ld a,(channels)
 cp '6'
 ret nz
 ld a,#fe
 call selectChip
 ld hl,vol
 call #75b1
 ld a,#ff
 jp selectChip
 ; Exact four links and INIT bytes. All reads use the original
 ; bounds-checked 32-bit file reader. Never accept arbitrary wrapping.
link:
 ld a,d
 cp #91
 jr nz,.old
 ld a,e
 cp #fe
 jr nz,.old
 ld a,h
 or l
 jr nz,.old
 push de
 push hl
 call validate
 pop hl
 pop de
 jr z,.valid
.old:
 jp #6609
.valid:
 ld de,32
 ld b,h
 ld c,l
 jp #6632
validate:
 ld hl,(#7823)
 ld de,37384
 or a
 sbc hl,de
 ret nz
 ld hl,(#7825)
 ld a,h
 or l
 ret nz
 ld de,16
 call #64ee
 cp 3
 ret nz
 ld bc,sig
 ld de,32
 ld a,12
 call .cmp
 ret nz
 ld bc,tuples
 ld de,#2d1c
 call .six
 ret nz
 ld de,#55fc
 call .six
 ret nz
 ld de,#72f2
 call .six
 ret nz
 ld de,#91fa
.six:
 ld a,6
.cmp:
 push af
 push bc
 ld hl,0
 call #64ee
 pop bc
 ld h,b
 ld l,c
 cp (hl)
 jr nz,.bad
 pop af
 inc de
 inc bc
 dec a
 jr nz,.cmp
 ret
.bad:
 pop hl
 ret
shadow: ds 16
end61:
 ASSERT $<=#6200
 SAVEBIN "ay61.bin",#6100,$-#6100
 ORG #42a1
 db "ZXAYEMUL",0
tuples:
 db 2,1,4,#40,#d3,0
 db 2,1,4,#40,#aa,#20
 db 2,1,4,#40,#8d,#2a
 db 2,1,4,#40,#6e,#22
 ASSERT $<=#42c4
 SAVEBIN "aylabel.bin",#42a1,$-#42a1
 ORG #42ea
 db "Chips: 1 x AY/YM",0
 ASSERT $<=#42fd
 ORG #4308
 db "Song: ---/--- [ ] "
channels: db "3ch/"
count: db "1PSG Tick:50Hz PSG:1.75MHz",0
help: db "[]-Song",0
notify:
 call #413b
 ld a,(count)
 ld hl,#42f1
 cp (hl)
 ret z
 ld (hl),a
redraw:
 jp #0b37
newSong:
 ld a,#15
 call #3555
 jr redraw
 ASSERT $<=#4357
 SAVEBIN "ayinfo.bin",#4308,$-#4308
