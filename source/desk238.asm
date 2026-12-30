 DEVICE ZXSPECTRUM128
 include "abi238.inc"
 ORG #2c48
ui238:
 call install237
 ld hl,root238
 ld (#1060),hl
 ld hl,dispatch238
 ld (#0209),hl
 ld a,#cd
 ld (#0b28),a
 ld hl,legend238
 ld (#0b29),hl
 ld hl,0
 ld (#0b2b),hl
 ret
; Only intercept the idle browser. In particular P/A/C and the
; dialogs during playback keep their original dispatch table.
dispatch238:
 push af
 ld a,(#01f3)
 or a
 jr nz,.old
 ld a,h
 cp 2
 jr nz,.old
 ld a,l
 cp #62
 jr nz,.old
 pop af
 cp 'f'
 jp z,find238
 cp 'h'
 jr z,help238
 cp 8
 jr z,confirm238
 jr .normal
.old:
 pop af
.normal:
 jp #04a4
wait238:
 ld c,#f2
 call 5
 call #0fb4
 or a
 jr z,wait238
 ret
legend238:
 push ix
 ld ix,legendText
 call #0b45
 pop ix
 ret
confirm238:
 ld a,(#35ce)
 or a
 ret z
 ld ix,confirmText
 call #0b45
.ask:
 call wait238
 cp 'y'
 jr z,.clear
 cp 'n'
 jp z,#0b1f
 cp 27
 jr nz,.ask
 jp #0b1f
.clear:
 call #0303
 jp #0b1f
help238:
 ld ix,helpText
 call #0b45
 call wait238
 jp #0b1f
; UI state is confined to the former resident reference array.
find238:
 ld ix,(#0ab8)
 ld a,(ix)
 or a
 ret z
 ld l,(ix+1)
 ld h,(ix+2)
 ld (savedView),hl
 ld h,0
 call #251f
 ld a,0
 jr z,.panel
 inc a
.panel:
 ld (right),a
 ld a,0
 ld (language),a
 ld (qsize),a
 ld a,(ix)
 ld e,a
 ld d,0
 jr nz,.list
 ld de,(#2972)
 ld (savedBase),de
 add hl,de
 ld de,(#2970)
.list:
 ld (count),de
 ld (startPos),hl
 ld (pos),hl
 xor a
 ld (query),a
 ld (nohit),a
 call prompt
key238:
 call wait238
handle:
 cp 27
 jp z,cancel238
 cp 13
 jr nz,.more
 ld a,(nohit)
 or a
 jr nz,key238
 jp legend238
.more:
 cp 9
 jr nz,.edit
 ld a,(language)
 xor 1
 ld (language),a
 call prompt
 jr key238
.edit:
 cp #fa
 jp z,up238
 cp #f9
 jp z,down238
 cp 8
 jr nz,.type
 ld a,(qsize)
 or a
 jr z,key238
 dec a
 jr .set
.type:
 cp 32
 jr c,key238
 cp 127
 jr nc,key238
 ld b,a
 ld a,(language)
 or a
 jr z,.ascii
 ld a,b
 sub 'a'
 cp 26
 jr nc,.ascii
 ld hl,ruKeys
 ld e,a
 ld d,0
 add hl,de
 ld b,(hl)
.ascii:
 ld a,(qsize)
 cp 23
 jr nc,key238
 ld hl,query
 ld e,a
 ld d,0
 add hl,de
 ld (hl),b
 inc a
.set:
 ld (qsize),a
 ld hl,query
 ld e,a
 ld d,0
 add hl,de
 ld (hl),0
 xor a
 ld (direction),a
 ld hl,(startPos)
 jr seek238
up238:
 ld a,1
 jr direction238
down238:
 xor a
direction238:
 ld (direction),a
 ld hl,(pos)
 call next238
seek238:
 ld (pos),hl
 ld hl,(count)
 ld (remain),hl
.loop:
 ld hl,(pos)
 ld a,(right)
 or a
 jr nz,.playlist
 add hl,hl
 ld (#2980),hl
 call ref237
 call #237e
 ld b,26
 call contains238
 push af
 call #2377
 pop af
 jr z,.found
 jr .step
.playlist:
 ld a,l
 call #0a12
 ld de,#35d2
 add hl,de
 ld b,51
 call contains238
 jr z,.found
.step:
 ld hl,(remain)
 dec hl
 ld (remain),hl
 ld a,h
 or l
 jr z,.none
 ; The previous page is restored before the OS can see a keystroke.
 ; Keep a non-Esc key in the browser's own one-byte input buffer.
 ld a,l
 and 31
 jr nz,.advance
 call #0fb4
 cp 27
 jp z,cancel238
 ld (#0fb5),a
.advance:
 ld hl,(pos)
 call next238
 ld (pos),hl
 jr .loop
.none:
 ld a,1
 ld (nohit),a
 call prompt
 jp key238
.found:
 xor a
 ld (nohit),a
 ld ix,(#0ab8)
 ld a,(right)
 or a
 ld hl,(pos)
 jr nz,.show
 ; Keep a full window even near EOF. The browser only draws valid
 ; rows. A short last window would leave rows from the previous view.
 ld de,9
 sbc hl,de
 jr c,.zero
 ex de,hl
 ld hl,(count)
 ld bc,64
 sbc hl,bc
 jr c,.zero
 sbc hl,de
 add hl,de
 jr c,.window
 ex de,hl
 jr .window
.zero:
 ld hl,0
.window:
 ld (#2972),hl
 call #24c2
 ld hl,(pos)
 ld de,(#2972)
 or a
 sbc hl,de
.show:
 ld (ix+1),l
 ld a,l
 sub 19
 jr nc,.valid
 xor a
.valid:
 ld (ix+2),a
 call #0ab6
 call prompt
 jp key238
cancel238:
 ld a,(right)
 or a
 jr nz,.restore
 ld hl,(savedBase)
 ld (#2972),hl
 call #24c2
.restore:
 ld ix,(#0ab8)
 ld hl,(savedView)
 ld (ix+1),l
 ld (ix+2),h
 call #0ab6
 jp legend238
next238:
 ld a,(direction)
 or a
 jr nz,.dec
 inc hl
 ld de,(count)
 or a
 sbc hl,de
 ret z
 add hl,de
 ret
.dec:
 ld a,h
 or l
 jr nz,.ok
 ld hl,(count)
.ok:
 dec hl
 ret
; Length-bound fields. Never search the adjacent size or next record.
contains238:
 ld a,(qsize)
 or a
 ret z
 ld c,a
 ld a,b
 sub c
 jr c,.miss
 inc a
 ld b,a
.try:
 push bc
 push hl
 ld de,query
.more:
 ld a,(hl)
 or a
 jr z,.end
 cp #80
 jr c,.latin
 cp #a0
 jr nc,.test
 cp #90
 jr c,.upper
 add a,#30
.upper:
 add a,#20
 jr .test
.latin:
 call #0cd2
.test:
 ld c,a
 ld a,(de)
 cp c
 jr nz,.next
 inc hl
 inc de
 ld a,(de)
 or a
 jr nz,.more
 pop hl
 pop bc
 ret
.next:
 pop hl
 pop bc
 inc hl
 djnz .try
.miss:
 or 1
 ret
.end:
 pop hl
 pop bc
 jr .miss
prompt:
 ld hl,english
 ld a,(language)
 or a
 jr z,.set
 ld hl,russian
.set:
 ld (langPtr),hl
 ld hl,empty
 ld a,(nohit)
 or a
 jr z,.normal
 ld hl,miss
.normal:
 ld (msgPtr),hl
 ld a,(qsize)
 ld e,a
 ld d,0
 ld hl,query
 add hl,de
 push hl
 ld (hl),95
 ld a,24
 sub e
 ld b,a
.fill:
 inc hl
 ld (hl),32
 djnz .fill
 ld ix,findText
 call #0b45
 pop hl
 ld (hl),0
 ret
startPos: dw 0
pos: dw 0
savedBase: dw 0
savedView: dw 0
remain: dw 0
count: dw 0
direction: db 0
nohit: db 0
right: db 0
language: db 0
qsize: db 0
query: ds 25
 db 0
ruKeys: db 228,168,225,162,227,160,175,224,232,174,171,164,236,226,233,167,169,170,235,165,163,172,230,231,173,239
legendText:
 db 2,#07,1,0,24
 dw gap
 db 2,#28,1,255,255
 dw kO
 db 2,#4f,1,255,255
 dw tO
 db 2,#28,1,255,255
 dw kPlay
 db 2,#4f,1,255,255
 dw tPlay
 db 2,#28,1,255,255
 dw kAdd
 db 2,#4f,1,255,255
 dw tAdd
 db 2,#28,1,255,255
 dw kSave
 db 2,#4f,1,255,255
 dw tSave
 db 2,#28,1,255,255
 dw kCD
 db 2,#4f,1,255,255
 dw tCD
 db 2,#28,1,255,255
 dw kFind
 db 2,#4f,1,255,255
 dw tFind
 db 2,#28,1,255,255
 dw kHelp
 db 2,#4f,1,255,255
 dw tHelp
 db 10
gap: db "   ",0
kO: db "O",0
tO: db "-Options  ",0
kPlay: db "Enter",0
tPlay: db "-Play  ",0
kAdd: db "Space",0
tAdd: db "-Add/Remove  ",0
kSave: db "S",0
tSave: db "-Save  ",0
kCD: db "C",0
tCD: db "-CD Play  ",0
kFind: db "F",0
tFind: db "-Find  ",0
kHelp: db "H",0
tHelp: db "-Help  ",0
confirmText:
 db 2,#4f,0,17,8,44,5,2,#28,1,20,8
 dw playlist
 db 2,#4f,1,30,10
 dw askText
 db 2,#28,1,26,12
 dw answerText
 db 10
playlist: db " Playlist ",0
askText: db "Clear this playlist?",0
answerText: db " Y-Clear      N / Esc-Cancel ",0
helpText:
 db 2,#4f,0,15,4,48,13,2,#28,1,18,4
 dw title
 db 2,#4f
 db 1,20,6
 dw h1
 db 1,20,7
 dw h2
 db 1,20,8
 dw h3
 db 1,20,9
 dw h4
 db 1,20,10
 dw h5
 db 1,20,11
 dw h6
 db 1,20,12
 dw h7
 db 1,20,13
 dw h8
 db 1,20,14
 dw h9
 db 2,#28,1,32,16
 dw hClose
 db 10
title: db " OmniPlayer / Keys ",0
h1: db "Enter     Open / play",0
h2: db "Tab       Panels",0
h3: db "Space     Add / remove",0
h4: db "S         Save playlist",0
h5: db "Backspace Clear playlist",0
h6: db "F         Find (Tab EN/RU)",0
h7: db "O / C     Options / CD Play",0
h8: db "P         Pause / resume",0
h9: db "Esc       Cancel, stop or exit",0
hClose: db " Press any key ",0
findText:
 db 2,#28,1,0,24
langPtr: dw english
 db 2,#4f,1,9,24
 dw query
 db 1,34,24
msgPtr: dw empty
 db 2,#28,1,44,24
 dw findHint
 db 10
english: db "Find EN  ",0
russian: db "Find RU  ",0
empty: db "          ",0
miss: db "No match  ",0
findHint: db "Up/Dn  Tab-Lang  Enter-OK  Esc-Back",0
; Only the first block in a drive root needs the ten device records.
; Use the 16-bit row total. A count of 256 chunks wraps to zero.
; As in #105D, a continuation begins with HL=#8000 and A=0.
root238:
 ld de,(#2970)
 ld a,d
 or e
 jp z,#0d9d
 xor a
 ret
end238:
 ASSERT $<=#325e
 SAVEBIN "ui238.bin",ui238,$-ui238