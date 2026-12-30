 ; #71b9..#7446 are cleared by the original MOD initialiser.
 ; Keep the 31 wave headers and per-lane state after that array.
orig12a equ #7447
mem9 equ #75bc
temp12a equ #75d4
quiet12a equ #7447
prepareWaves:
 xor a
 ld (dupOK),a
 ld (total+2),a
 ld bc,1023
 ld (total),bc
 ld a,(#7835)
 or a
 jp nz,#43c2
 ld a,(#67f0)
 inc a
 add a,a
 add a,#20
 ld b,a
 ld a,(ramlimit7)
 cp b
 jp c,#43c2
 ; Walk the effect bytes only within the validated pattern area.
 push de
 push hl
 ld a,(#71b2)
 ld c,a
 ld a,(#71b1)
 ld b,a
 ld hl,0
 xor a
 ld d,a
 ld e,c
.calc:
 add hl,de
 djnz .calc
 ld b,h
 ld c,l
 ld hl,#4406
 ld (#430a),hl
 call #4309
 ld hl,#843e
.page:
 ld e,64
.loop:
 bit 6,h
 call nz,.map
 ld a,(hl)
 and 15
 cp 9
 jr z,.hit
 inc hl
 inc hl
 inc hl
 inc hl
 dec e
 jr nz,.loop
 dec bc
 ld a,b
 or c
 jr nz,.page
 jr .out
.map:
 call #4309
 inc hl
 inc hl
 ret
.hit:
 ld (dupOK),a
.out:
 pop hl
 pop de
 jp #43c2
dupOK: db 0
total: ds 3
 ; Original descriptors use an inclusive loop endpoint encoded in
 ; one's complement. Copy complete valid loops for offsets inside them.
moreData:
 pop de
 push ix
 push iy
 push de
 ld hl,(total)
 ld a,(total+2)
 add hl,bc
 adc a,0
 ld (total),hl
 ld (total+2),a
 ld a,(dupOK)
 or a
 jp z,#617c
 ld a,b
 or a
 jp z,#617c
 ld a,(iy+5)
 cpl
 ld h,a
 ld a,(iy+6)
 cpl
 ld l,a
 inc hl
 ld d,(iy+3)
 ld e,(iy+4)
 push hl
 or a
 sbc hl,bc
 pop hl
 jr c,.valid
 jp nz,#617c
.valid:
 or a
 sbc hl,de
 jp c,#617c
 jp z,#617c
 ld a,h
 or a
 jr nz,.copy
 ld a,l
 cp 5
 jp c,#617c
.copy:
 ld (loopLen),hl
 ld b,h
 ld c,l
 ld h,(iy+1)
 ld l,(iy+2)
 ld a,(iy)
 add hl,de
 adc a,0
 ld (readPos),hl
 ld (readPos+2),a
 add hl,bc
 adc a,0
 ld (writePos),hl
 ld (writePos+2),a
.loop:
 ld hl,(loopLen)
 ld bc,128
 or a
 sbc hl,bc
 jr nc,.full
 add hl,bc
 ld c,l
 ld hl,0
.full:
 ld (loopLen),hl
 ld ix,quiet12a
 push bc
 ld a,(readPos+2)
 ld d,a
 ld hl,(readPos)
 call #450f
 pop bc
 ld hl,readPos
 call advance
 push bc
 ld a,(writePos+2)
 ld d,a
 ld hl,(writePos)
 ld ix,quiet12a
 call #453e
 pop bc
 ld hl,writePos
 call advance
 ld hl,(loopLen)
 ld a,h
 or l
 jr nz,.loop
 ld hl,(writePos)
 ld a,(writePos+2)
 ld de,(#4879)
 or a
 sbc hl,de
 ld hl,#487c
 sbc a,(hl)
 jp c,#617c
 ld hl,(writePos)
 inc hl
 ld (#4879),hl
 ld a,(writePos+2)
 ld (#487c),a
 ld a,h
 or l
 jp nz,#617c
 ld hl,#487c
 inc (hl)
 jp #617c
advance:
 ld a,(hl)
 add a,c
 ld (hl),a
 inc hl
 ld a,(hl)
 adc a,b
 ld (hl),a
 ret nc
 inc hl
 inc (hl)
 ret
readPos: ds 3
writePos: ds 3
loopLen: dw 0
saveWaves:
 ld hl,(total+1)
 srl h
 rr l
 srl h
 rr l
 ld (#71b6),hl
 push ix
 ld hl,quiet12a
 ld b,64
 xor a
.clear:
 ld (hl),a
 inc hl
 djnz .clear
 ld ix,quiet12a
 ld d,#20
 ld hl,#05c0
 ld bc,64
 call #453e
 pop ix
 ld hl,#71b9
 ld de,orig12a
 ld bc,372
 ldir
 ld hl,mem9
 ld b,24
 xor a
.z:
 ld (hl),a
 inc hl
 djnz .z
 ld hl,0
 ld d,#20
 ld bc,372
 jp #453e
rememberMod9:
 ld a,(ix+4)
 or a
 ret z
 ld l,(iy)
 ld h,#75
 ld de,#bc
 add hl,de
 ld (hl),a
 ret
newWave12a:
    ld a,(ix+3)
    cp 9
    jr nz,.plain
    ld h,#75
    ld l,(iy)
    ld de,#bc
    add hl,de
    ld a,(hl)
    or a
    jr nz,.offset
.plain:
    ld a,(iy+1)
    cp (iy+2)
    ret z
    ld (iy+2),a
    jp #4f05
.offset:
    ld d,a
    ld e,0
    bit 4,(iy+19)
    jr z,.full
    srl d
    rr e
.full:
    push ix
    push iy
    push de
    ld a,(iy+1)
    dec a
    cp 31
    jp nc,.mute
    call times12a
    ld de,orig12a
    add hl,de
    ld de,temp12a
    ld bc,12
    ldir
    pop de
    ; Start is 24-bit BE. End is one's complement, relative to start.
    ld hl,(temp12a+1)
    ld a,h
    ld h,l
    ld l,a
    add hl,de
    ld a,(temp12a)
    adc a,0
    ld (temp12a),a
    ld a,h
    ld (temp12a+1),a
    ld a,l
    ld (temp12a+2),a
    ld hl,(temp12a+5)
    ld a,h
    ld h,l
    ld l,a
    add hl,de
    jr c,.silent
    ld a,h
    ld (temp12a+5),a
    and l
    cp #ff
    jr z,.silent
    ld a,l
    ld (temp12a+6),a
    ld hl,(temp12a+3)
    ld a,h
    ld h,l
    ld l,a
    or a
    sbc hl,de
    jr nc,.loop
    ld a,(dupOK)
    or a
    jr z,.tail
    ; Rotate the full loop and make its first byte the alias loop start.
    ld hl,(temp12a+5)
    ld a,h
    ld h,l
    ld l,a
    or a
    sbc hl,de
    ld a,(temp12a+3)
    ld d,a
    ld a,(temp12a+4)
    ld e,a
    add hl,de
    ld a,h
    ld (temp12a+5),a
    ld a,l
    ld (temp12a+6),a
.tail:
    ld hl,0
.loop:
    ld a,h
    ld (temp12a+3),a
    ld a,l
    ld (temp12a+4),a
    ld ix,temp12a
    jr .load
.mute:
    pop de
.silent:
    ld ix,silent12a
.load:
    ld a,(iy)
    add a,32
    call times12a
    ld d,#20
    ld bc,12
    call #453e
    pop iy
    pop ix
    ld (iy+2),0
    ld a,(iy)
    add a,33
    jp #4f05
times12a:
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    ld d,h
    ld e,l
    add hl,hl
    add hl,de
    ret
; The alias may advance by more than one sample at high pitch.
silent12a: db #20,5,#c0,0,0,#ff,#c0,0,#f0,#ff,#0f,0
