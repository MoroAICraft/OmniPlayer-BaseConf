; BaseConf AY 257
 DEVICE ZXSPECTRUM128
 ; Only the AY slot issues command 33h. Never dispatch into this
 ; private branch of the menu on a bit pattern in another music file.
 ORG #6872
entry257:
 ld l,1
 ld a,#33
 call #3555
 ld a,l
 or a
 jp nz,#6d6b
 ld de,18
 jr #6887
next257table:
 ; The bracket routine returns zero to the normal GP dispatch loop.
 ; This private, single-entry table passes that event to the native
 ; end-of-load handler after all bank and stack restoration.
 db 1,0
 dw #0869
 ASSERT $==#6887
 SAVEBIN "entry257.bin",entry257,$-entry257

 ; Gperr has its own NedoOS page. No remap of the 4000 slot or
 ; allocation. The rendering stack grows down from FF00.
 ORG #ecfe
dispatch257:
 cp #33
 jr z,select257
 cp #61
 ret nz
 jp #cd52

 ; The normal error path after loading still runs cleanup. Consume
 ; the one already shown window once (including timeout vs cancel).
prepare257:
 ld a,(pending257)
 or a
 jp z,#c013
 ret
report257:
 ld a,(pending257)
 or a
 jp z,#c127
 push af
 xor a
 ld (pending257),a
 ld (#01f3),a
 ld hl,#0262
 ld (#0206),hl
 pop af
 dec a
 ret z
 ld a,1
 ld (#0853),a
 ld a,(#708c)
 or a
 ret z
 ld hl,next257table
 ld (#0206),hl
 ret

select257:
 push ix
 push iy
 ld a,(#7831)
 ld hl,#7832
 cp (hl)
 jr c,fail257
.again:
 ld a,#ff
 ld (#7813),a
 call scan257
 push af
 ld a,(#358e)
 rst #20
 ld a,#ff
 ld (#7813),a
 pop af
 jr nc,ok257
 ld a,(abort257)
 or a
 jr nz,.cancel
 call modal257
 ld a,(retry257)
 or a
 jr nz,.again
 ld a,(#0853)
 jr .quit
.cancel:
 xor a
 ld (#0855),a
 ld (#0856),a
 ld (#0857),a
 ld (#afbb),a
.quit:
 inc a
 ld (pending257),a
fail257:
 ld de,1
 ld h,d
 ld l,e
 jr leave257
ok257:
 ld hl,0
leave257:
 pop iy
 pop ix
 ret

 ; Use the theme, timer, error policy and repeat guard of the host.
modal257:
 ld hl,(#0206)
 push hl
 ld a,(#01f3)
 push af
 ld hl,(#0856)
 push hl
 ld a,(#0855)
 push af
 xor a
 ld (retry257),a
 ld (#c2d5),a
 ld (#c2d6),a
 ld (#c2d7),a
 ld a,(#1341)
 ld (#c2d8),a
 ld hl,text257
 ld de,#c2de
 ld bc,endtext257-text257
 ldir
 ld a,(#7831)
 or a
 jr z,.show
 ld hl,keys257
 ld de,#c2de+endtext257-text257-1
 ld bc,endkeys257-keys257
 ldir
.show:
 call #c0bb
 ld a,1
 ld (inside257),a
 call #c127
 xor a
 ld (inside257),a
 ld a,(retry257)
 or a
 jr z,.done
 pop af
 ld (#0855),a
 pop hl
 ld (#0856),hl
 jr .restore
.done:
 pop af
 pop hl
.restore:
 pop af
 ld (#01f3),a
 pop hl
 ld (#0206),hl
 ret
key257:
 rst #08
 push af
 ld a,(inside257)
 or a
 jr nz,.ours
 pop af
.norm:
 cp #1b
 jp #c1c7
.ours:
 pop af
 cp '['
 jr z,.prev
 cp ']'
 jr nz,.norm
 ld a,(#7832)
 ld hl,#7831
 cp (hl)
 jr nc,.ignore
 inc a
 jr .change
.prev:
 ld a,(#7832)
 or a
 jr z,.ignore
 dec a
.change:
 ld (#7832),a
 ld a,1
 ld (retry257),a
 ret
.ignore:
 xor a
 jr .norm
pending257: db 0
inside257: db 0
retry257: db 0
text257: db "Beeper music is not supported.",0
endtext257:
keys257: db 10,"[ ] - Song",0
endkeys257:

 ; Selected ZXAYEMUL subsong only. Fall through to the stock VM
 ; on uncertainty, including any offset requiring >16 bits.
scan257:
 xor a
 ld (abort257),a
 ld hl,(#7825)
 ld a,h
 or l
 ret nz
 ld hl,18
 call rel257
 ret nc
 ex de,hl
 ld a,(#7832)
 ld l,a
 ld h,0
 add hl,hl
 add hl,hl
 add hl,de
 jp c,unclear257
 ld de,2
 call field257
 ret nc
 ld de,12
 call field257
 ret nc
 ld de,2
 ld (effect257),de
 ld de,#8000
 ld (budget257),de
 ld a,32
 ld (left257),a
.block:
 ld de,6
 call valid257
 ret nc
 call word257
 ld a,b
 or c
 jr nz,.more
 ld hl,(effect257)
 dec h
 ld a,h
 or l
 ret nz
 scf
 ret
.more:
 push bc
 call word257
 pop de
 ld a,b
 or c
 ret z
 ex de,hl
 add hl,bc
 jr nc,.fits
 ld a,h
 or l
 ret nz
.fits:
 ld hl,(budget257)
 or a
 sbc hl,bc
 jr c,unclear257
 ld (budget257),hl
 ex de,hl
 push bc
 push hl
 inc hl
 inc hl
 ld (next257),hl
 pop hl
 call rel257
 pop de
 ret nc
 call valid257
 ret nc
 call bytes257
 ret nc
 ld a,(abort257)
 or a
 scf
 ret nz
 ld hl,left257
 dec (hl)
 jr z,unclear257
 ld hl,(next257)
 jr .block

 ; On success CY set. Relative fields are signed, big endian.
field257:
 add hl,de
 jr c,unclear257
rel257:
 ld de,2
 call valid257
 ret nc
 push hl
 call word257
 pop hl
 ld a,b
 or c
 ret z
 add hl,bc
 bit 7,b
 ret nz
 ccf
 ret
word257:
 push hl
 ex de,hl
 ld hl,0
 call #65eb
 pop hl
 ld b,d
 ld c,e
 inc hl
 inc hl
 ret
valid257:
 push hl
 push de
 add hl,de
 jr c,.bad
 ex de,hl
 ld hl,(#7823)
 or a
 sbc hl,de
 pop de
 pop hl
 ccf
 ret
.bad:
 pop de
 pop hl
unclear257:
 or a
 ret

 ; Scan adjacent bytes only inside each validated block. The reader
 ; remaps logical #8000 by the actual AY raw-page ledger. C000 stays
 ; resident. Keep the previous byte even across a 16K page break.
bytes257:
 ld (pos257),hl
 ld b,d
 ld c,e
 ld de,(effect257)
 push bc
 push de
 ex de,hl
 ld hl,0
 call #64ee
 pop de
 pop bc
.loop:
 dec bc
 ld a,b
 or c
 jp z,.end
 ld a,(hl)
 inc hl
 bit 6,h
 jr nz,.page
 inc l
 dec l
 jr nz,.pair
 push af
 push bc
 push de
 push hl
 rst #08
 pop hl
 pop de
 pop bc
 cp #1b
 jr z,.esc
 pop af
.pair:
 cp #d3
 jr z,.direct
 cp #ed
 jr z,.port
 cp #3e
 jr z,.bit4
 cp #e6
 jr z,.bit4
 cp #ee
 jr z,.bit4
 cp #f6
 jr nz,.loop
.bit4:
 ld a,(hl)
 and #f0
 cp #10
 jr nz,.loop
 ld d,1
 jr .loop
.port:
 ld a,(hl)
 and #c7
 cp #41
 jr z,unclear257
 ld a,(hl)
 and #e7
 cp #a3
 jr z,unclear257
 jr .loop
.direct:
 ld a,(hl)
 cp #fd
 jr z,unclear257
 cp #fe
 jr nz,.loop
 ld a,e
 or a
 jr z,.loop
 ; One physical instruction referenced twice is not two sites.
 push hl
 ld a,h
 and #3f
 ld h,a
 ld a,(pos257+1)
 and #c0
 or h
 ld h,a
 dec e
 jr nz,.first
 push de
 ld de,(site257)
 or a
 sbc hl,de
 pop de
 jr nz,.got
 inc e
 jr .got
.first:
 ld (site257),hl
.got:
 pop hl
 jr .loop
.esc:
 pop af
 ld a,1
 ld (abort257),a
 scf
 ret
.page:
 push af
 push bc
 push de
 ld hl,(pos257)
 ld a,h
 and #c0
 add a,#40
 ld d,a
 ld e,0
 ld (pos257),de
 ld hl,0
 call #64ee
 pop de
 pop bc
 pop af
 jp .pair
.end:
 ld (effect257),de
 scf
 ret
abort257: db 0
effect257: dw 0
budget257: dw 0
next257: dw 0
left257: db 0
pos257: dw 0
site257: dw 0
limit257:
 ASSERT $<#f000
 SAVEBIN "beep257.bin",dispatch257,$-dispatch257
