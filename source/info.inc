normalInfo:
 call #44f4
 ret nz
 push hl
 ld a,(#466f)
 cp 15
 ld b,15
 jr z,.stock
 ld b,31
.stock:
 ld a,4
 call numbers
 pop hl
 xor a
 ret
numbers:
 add a,'0'
 ld (channels),a
 ld hl,511
 ld ix,#8014
 ld de,30
 ld c,0
 xor a
.scan:
 push de
 ld d,(ix+22)
 ld e,(ix+23)
 add hl,de
 adc a,0
 push af
 ld a,d
 or e
 jr z,.skip
 inc c
.skip:
 pop af
 pop de
 add ix,de
 djnz .scan
 add hl,hl
 rla
 ld l,h
 ld h,a
 srl h
 rr l
 srl h
 rr l
 ld de,sampleNum
 call decimal
 ld a,'K'
 ld (de),a
 inc de
 ld a,'B'
 ld (de),a
 inc de
 xor a
 ld (de),a
 ld h,a
 ld l,c
 ld de,instrumentNum
 call decimal
 xor a
 ld (de),a
 ret
decimal:
 push bc
 ld c,0
 ld b,0
 push de
 ld de,10
.loop:
 or a
 sbc hl,de
 jr c,.done
 inc bc
 jr .loop
.done:
 add hl,de
 pop de
 ld a,l
 push af
 ld a,b
 or c
 jr z,.single
 ld h,b
 ld l,c
 call decimal
.single:
 pop af
 add a,'0'
 ld (de),a
 inc de
 pop bc
 ret
render:
 ld (#5393),hl
 ld hl,#5371
 ld de,window
 ld bc,#2b
 ldir
 ld hl,tail
 ld bc,tailend-tail
 ldir
 ret
window equ modWindow
tail:
 db 1,8,14
 dw kind
 db 1,30,14
 dw instruments
 db 1,50,14
 dw samples
 db 1,38,12
 dw chan
 db 1,44,12
state equ window+#2b+($-tail)
 dw #541e
 incbin "gsfoot.bin"
tailend:
chan: db "Channels: "
channels: db "4",0
baseTail:
 DISP #53ff
kind: db "Tracker: MOD",0
instruments: db "Instruments:"
instrumentNum: ds 3
 ASSERT $<=#541e
 ENT
 SAVEBIN "fields.bin",baseTail,$-baseTail
 ORG baseTail
samples: db "Samples:"
sampleNum: ds 7
