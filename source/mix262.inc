; 262. Timed guest micro-loops.
 DISP #6800
 ld a,(#7800)
 rst #20
 jp @return262
 ; Each invocation must still be a plain DEC C in the same live
 ; mapping. Match the body again after every interpreted excursion.
 IF !second262
 MACRO gate262 addr,pattern
 ld a,d
 cp high (addr)
 jp nz,#7b5a
 ld a,e
 cp low (addr+1)
 jp nz,#7b5a
 ld a,(#44b1)
 cp #80
 jp nz,#7b5a
 ld a,(#470b)
 or a
 jp nz,#7b5a
 ld a,(#4715)
 cp #fd
 jp nz,#7b5a
 ld a,(#5d3a)
 cp 2
 jp c,#7b5a
 push de
 ld hl,addr
 ld de,pattern
 call match262
 ENDM
 ENDIF
 IF !second262
gateA262:
 gate262 #8740,maskA262
 pop de
 jp nz,#7b5a
 call start262
 jr loopA262
 ELSE
gateR262:
 gate262 #a5a3,maskR262
 jr nz,.bad
 ld hl,#a62f
 ld de,tailR262
 call match262
.bad:
 pop de
 jp nz,#7b5a
 call start262
 jp loopR262
 ENDIF
match262:
 ld a,(de)
 inc de
 or a
 ret z
 ld b,a
.next:
 ld a,(de)
 cp (hl)
 ret nz
 inc hl
 inc de
 djnz .next
 inc hl
 jr match262
start262:
 ; Undo the dispatcher's first debit. HL = guest T remaining minus 1.
 ld a,(#5d3a)
 dec a
 ld h,a
 ld a,iyh
 ld l,a
 ld bc,4
 add hl,bc
 dec iyl
 ret
 ; The host AF/BC/DE/HL are scratch, the guest lives in the other set.
 ; All complete paths leave the budget positive or exactly zero. The
 ; final partial iteration, RET, CALL and uncommon drum paths stay native
 ; to the BaseConf interpreter. No writes to the host speaker.
 IF !second262
 MACRO next262 cost,m1,pc,again
 ex af,af'
 exx
 ld bc,cost
 or a
 sbc hl,bc
 ld a,iyl
 add a,m1
 ld iyl,a
 ld a,h
 or a
 jp nz,again
 ld de,pc
 jp finish262
 ENDM
 ENDIF
 IF !second262
 MACRO part262 pc,cost,m1
 ld de,pc
 ld bc,cost
 ld a,m1
 jp partial262
 ENDM
 ENDIF
 IF !second262
loopA262:
 call pairs262
 dec c
 jp z,ac262
adown262:
 dec d
 jp z,ad262
aeown262:
 dec e
 jp z,ae262
ahown262:
 dec h
 jp z,ah262
alown262:
 dec l
 jr z,.drum
 nop
 nop
 djnz .repeat
 ex af,af'
 exx
 part262 #8753,71,13
.drum:
 ex af,af'
 exx
 part262 #874d,48,9
.repeat:
 next262 76,13,#8740,loopA262
 ELSE
loopR262:
 call pairs262
 dec c
 jp z,rc262
rdown262:
 dec d
 jp z,rd262
reown262:
 dec e
 jp z,re262
rhown262:
 dec h
 jp z,rh262
rlown262:
 ld a,b
 and 1
 jr z,.even
 djnz .repeat
 ex af,af'
 exx
 part262 #a60f,85,12
.repeat:
 next262 90,12,#a5a3,loopR262
.even:
 dec l
 jr z,.drum
 ld a,(#a630)
 dec a
 ld (#a630),a
 jr z,.count
 djnz .taken  ; B even implies nonzero after decrement, flags unchanged
.taken:
 next262 138,18,#a5a3,loopR262
.drum:
 ex af,af'
 exx
 part262 #a611,81,12
.count:
 ex af,af'
 exx
 part262 #a638,125,17
 ENDIF
 ; Leave precisely at the conditional after DEC if the full pulse does
 ; not fit. On success each DJNZ cost is still debited by the caller.
 IF !second262
 MACRO pulse262 reg,period,level,xval,yval,price,savepc,basec,baser,cont
 ex af,af'
 exx
 ld a,(level)
 cp #40
 jr nc,.cold
 ld a,(xval)
 ld b,a
 ld a,(yval)
 ld de,price
 call pay262
 jr nc,.ok
.cold:
 part262 savepc,basec,baser
.ok:
 ld a,(level)
 ld (#6c6f),a
 xor a
 ld (#6c6f),a
 ld a,(period)
 exx
 ld reg,a
 ex af,af'
 xor a
 inc a
 dec a
 jp cont
 ENDM
 ENDIF
 IF !second262
ac262:
 pulse262 c,#879d,#879f,#87a3,#87ac,69,#8741,4,1,adown262
ad262:
 pulse262 d,#8785,#8787,#878b,#8794,69,#8744,15,3,aeown262
ae262:
 pulse262 e,#876d,#876f,#8773,#877c,69,#8747,26,5,ahown262
ah262:
 pulse262 h,#8755,#8757,#875b,#8764,69,#874a,37,7,alown262
 ELSE
rc262:
 pulse262 c,#a5ac,#a5a8,#a5ae,#a5b7,54,#a5a4,4,1,rdown262
rd262:
 pulse262 d,#a5c5,#a5c1,#a5c7,#a5d0,54,#a5bd,18,3,reown262
re262:
 pulse262 e,#a5de,#a5da,#a5e0,#a5e9,54,#a5d6,32,5,rhown262
rh262:
 pulse262 h,#a5f7,#a5f3,#a5f9,#a602,54,#a5ef,46,7,rlown262
 ENDIF
pay262:
 ; Guest delay 14*(X+Y). 0 represents 256, not an empty loop.
 ; Decline large or split pairs. 138 T covers the longest base path.
 or a
 jr z,.no
 ld c,a
 ld a,b
 or a
 jr z,.no
 add a,c
 ret c
 push hl
 ld l,a
 ld h,0
 add hl,hl
 ld c,l
 ld b,h
 add hl,hl
 add hl,hl
 add hl,hl
 or a
 sbc hl,bc
 add hl,de
 ld a,e
 ld de,138
 add hl,de
 pop de
 ex de,hl
 or a
 sbc hl,de
 jr c,.low
 ld de,138
 add hl,de
 cp 69
 ld a,c
 jr nz,.raw
 inc a
.raw:
 add a,7
 add a,iyl
 ld iyl,a
 or a
 ret
.low:
 add hl,de
.no:
 scf
 ret
partial262:
 add a,iyl
 ld iyl,a
 or a
 sbc hl,bc
finish262:
 ld a,h
 inc a
 ld (#5d3a),a
 ld a,l
 ld iyh,a
 jp #4715
; Advance quiet pairs, leaving the iteration of the very first edge
 ; to the scalar implementation. Only a fixed interval without I/O,
 ; guest branch exits, or expiry is eligible. Pair costs 152/228 < 256.
pairs262:
 ld a,h
 cp 5
 jp c,.scalar
 dec a
 ld iyh,a
 exx
 ld a,b
 cp c
 jr c,$+3
 ld a,c
 cp d
 jr c,$+3
 ld a,d
 cp e
 jr c,$+3
 ld a,e
 cp h
 jr c,$+3
 ld a,h
 IF !second262
 cp l
 jr c,$+3
 ld a,l
 ENDIF
 cp 7
 jr c,.one
 dec a
 srl a
 cp iyh
 jr c,$+4
 ld a,iyh
 ld iyh,a
 IF second262
 cp l
 jr nc,.one
 ld a,(#a630)
 cp iyh
 jr c,.one
 jr z,.one
 sub iyh
 ld (#a630),a
 ld a,l
 sub iyh
 ld l,a
 ENDIF
 ld a,iyh
 add a,a
 ld iyh,a
 ld a,b
 sub iyh
 ld b,a
 ld a,c
 sub iyh
 ld c,a
 ld a,d
 sub iyh
 ld d,a
 ld a,e
 sub iyh
 ld e,a
 ld a,h
 sub iyh
 ld h,a
 IF second262
 ; Final odd B computes A=1 with AND flags. Final even B takes
 ; DEC (A630); the preceding AND always clears carry.
 ld a,b
 and 1
 jr nz,.even
 ld a,1
 and a
 jr .set
.even:
 ld a,(#a630)
 inc a
 dec a
.set:
 ; Common EX below installs the reconstructed guest AF.
 ELSE
 ld a,l
 sub iyh
 inc a
 ld l,a
 ex af,af'
 dec l
 ENDIF
 ex af,af'
 exx
 ; IYH = 2*n. Pay 26 or 30 M1 fetches and 152 or 228 T per pair.
 push hl
 ld a,iyh
 ld c,a
 ld b,0
 ld l,c
 ld h,b
 add hl,hl
 add hl,hl
 IF second262
 ; HL = 8n -> 16n -> 14n -> 28n. 228n = 256n - 28n.
 add hl,hl
 or a
 sbc hl,bc
 add hl,hl
 ld a,l
 add a,c
 ld d,c
 srl d
 ld e,0
 ex de,hl
 or a
 sbc hl,de
 ELSE
 ; HL = 8n -> 10n -> 20n -> 40n -> 38n -> 152n.
 add hl,bc
 add hl,hl
 add hl,hl
 or a
 sbc hl,bc
 ld a,l
 sub c
 sub c
 sub c
 sub c
 sub c
 sub c
 add hl,hl
 add hl,hl
 ENDIF
 add a,iyl
 ld iyl,a
 pop de
 ex de,hl
 or a
 sbc hl,de
.scalar:
 exx
.one:
 ex af,af'
 ret
; Additional wait instructions. Enter only on the already selected guest
 ; page, with the entire instruction and successor in the same window.
check262:
 ld a,(#470b)
 or a
 ret nz
 ld a,(#4715)
 cp #fd
 ret nz
 ld a,(#44b1)
 cp #80
 ret nz
 ld a,d
 sub #80
 cp #40
 jr nc,.bad
 or e
 jr z,.bad
 ld a,d
 cp #bf
 jr nz,.ok
 ld a,e
 cp #fa
 jr nc,.bad
.ok:
 ld a,(#5d3a)
 cp 2
 jr c,.bad
 ld h,d
 ld l,e
 xor a
 ret
.bad:
 ld a,1
 or a
 ret
target262:
 inc hl
 ld c,(hl)
 inc hl
 ld b,(hl)
 dec de
 ld a,e
 xor c
 jr nz,.no
 ld a,d
 xor b
.no:
 inc de
 ret
room262:
 ld b,a
 ld a,(#5d3a)
 dec a
 ld h,a
 ld a,iyh
 ld l,a
 ld c,b
 ld b,0
 add hl,bc
 dec iyl
 ret
bc262:
 call check262
 jp nz,#7b4a
 ld a,(hl)
 cp #78
 jp nz,#7b4a
 inc hl
 ld a,(hl)
 cp #b1
 jp nz,#7b4a
 inc hl
 ld a,(hl)
 cp #c2
 jp nz,#7b4a
 call target262
 jp nz,#7b4a
 ld a,6
 call room262
 dec de
 ld bc,-24
 ld a,iyl
.loop:
 add hl,bc
 jr nc,.short
 add a,4
 ex af,af'
 exx
 dec bc
 ld a,b
 or c
 exx
 jr z,.done
 ex af,af'
 jr .loop
.done:
 ex af,af'
 ld bc,6
 ex de,hl
 add hl,bc
 ex de,hl
 jr put262
.short:
 or a
 sbc hl,bc
 jr put262
a262:
 call check262
 jp nz,#7c0a
 ld a,(hl)
 cp #c2
 jp nz,#7c0a
 call target262
 jp nz,#7c0a
 ld a,4
 call room262
 dec de
 ld bc,-14
 ld a,iyl
.loop:
 add hl,bc
 jr nc,.short
 add a,2
 ex af,af'
 dec a
 jr z,.done
 ex af,af'
 jr .loop
.done:
 ex af,af'
 inc de
 inc de
 inc de
 inc de
 jr put262
.short:
 or a
 sbc hl,bc
 jr put262
b262:
 call check262
 jp nz,#49a5
 ld a,(hl)
 cp #fe
 jp nz,#49a5
 ld a,8
 call room262
 dec de
 ld bc,-13
 ld a,iyl
.loop:
 add hl,bc
 jr nc,.short
 inc a
 exx
 djnz .more
 exx
 inc de
 inc de
 ld bc,5
 add hl,bc
 jr put262
.more:
 exx
 jr .loop
.short:
 or a
 sbc hl,bc
put262:
 ld iyl,a
 jp finish262
 INCLUDE "signatures262.inc"
localEnd262:
 ASSERT $<=#6c6f
 ENT
