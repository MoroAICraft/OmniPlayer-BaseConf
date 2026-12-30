    device zxspectrum128
    org #68aa
; BaseConf ABI: code, parsing state and UI text reside in slot 2.
; #8000-#8fff is ONLY the data buffer in the read callback. In the
; clock callback it is gpui. No mapping is changed by the extension.
ext235:
    jp displayed
init235:
    xor a
    ld (active),a
    ld a,(#4780)
    cp 1
    jr nz,legacy
    ld a,(#58be)
    or a
    jr nz,legacy
    ld hl,stat8
    ld de,stat8+1
    ld bc,statEnd8-stat8-1
    ld (hl),a
    ldir
    ld hl,pageFrames8
    ld de,pageFrames8+1
    ld bc,255
    ld (hl),a
    ldir
    ld hl,0
    ld (elapsed),hl
    ld (elapsed+2),hl
    ld (playing),a
    ld (tagdone),a
    ld (ready),a
    ld (refined),a
    inc a
    ld (active),a
    ld (poll8),a
    call gsPatch8
    ld hl,read235
    ld (#4a1a),hl
    ld hl,sent235
    ld (#47c2),hl
    jp #4ab1
original235: db #3a,#e0,#43,#b7,#20
legacy:
    ld hl,original235
    ld de,#4f30
    ld bc,5
    ldir
    ; The driver stays loaded across songs. Restore the exact ordinary
    ; upload, input and dispatch before a non-MP3 stream is opened.
    ld hl,#03f4
    ld (#4ab5),hl
    ld hl,#4e8a
    ld (#4adb),hl
    ld hl,#4000
    ld (#4aea),hl
    ld a,#21
    ld (#4ada),a
    ld (#4ae9),a
    ld a,#fe
    ld (#51eb),a
    ld hl,#3008
    ld (#51ec),hl
    ld a,#32
    ld (#520c),a
    ld hl,#43e0
    ld (#520d),hl
    ld hl,#528a
    ld (#4a1a),hl
    ld hl,#586e
    ld (#47c2),hl
    ld a,1
    ld (#5616),a
    jp #4ab1
sent235:
    push hl
    ld hl,sent8
    inc (hl)
    pop hl
    jp #586e
read235:
    call #528a
    or a
    ret nz
    push af,bc,de,hl,ix,iy
    ld a,h
    or l
    jr z,.exit
    ld bc,#1000
    or a
    sbc hl,bc
    add hl,bc
    jr c,.safe
    jr nz,.exit
.safe:
    push hl
    ld de,(#56dc)
    add hl,de
    ld (blockEnd8),hl
    ld a,(broken8)
    or a
    jr nz,.end
    ld a,(tagdone)
    or a
    call z,tag235
    ld a,(broken8)
    or a
    jr nz,.end
    ld hl,(#56dc)
    call scan8
.end:
    pop de
    ld hl,(#56da)
    ld a,h
    or l
    jr nz,.more
    ld hl,(#56d8)
    or a
    sbc hl,de
    jr nz,.more
    ld a,(final8)
    cp 2
    jr z,.exit
    ld hl,(blockEnd8)
    ld a,(origin8)
    add a,h
    xor #80
    ld (finalPage8),a
    ld a,1
    ld (final8),a
    ld a,(broken8)
    cp 2
    jr nc,.exit
    ld a,(pending8)
    or a
    jr nz,.exit
    ld a,1
    ld (exact8),a
    jr .exit
.more:
    ld hl,(blockEnd8)
    ld a,h
    cp #90
    jr nz,.exit
    ld a,(origin8)
    add a,16
    ld (origin8),a
.exit:
    pop iy,ix,hl,de,bc,af
    ret
tag235:
    ld a,1
    ld (tagdone),a
    ld hl,(blockEnd8)
    ld de,#800a
    or a
    sbc hl,de
    jr c,invalid
    ld hl,(#8000)
    ld de,#4449
    or a
    sbc hl,de
    ret nz
    ld a,(#8002)
    cp '3'
    ret nz
    ld ix,#8006
    ld hl,0
    ld de,0
    ld b,4
.loop:
    ld a,(ix)
    bit 7,a
    jr nz,invalid
    ld c,7
.bits:
    add hl,hl
    rl e
    rl d
    dec c
    jr nz,.bits
    or l
    ld l,a
    inc ix
    djnz .loop
    ld bc,10
    ld a,(#8003)
    cp 4
    jr nz,.add
    ld a,(#8005)
    bit 4,a
    jr z,.add
    ld c,20
.add:
    add hl,bc
    jr nc,.save
    inc de
.save:
    ld (gap8),hl
    ld (gap8+2),de
    ret
invalid:
    ld a,2
    ld (broken8),a
    scf
    ret
; HL is immediately after the first header. Do not read past this
; returned buffer even when a short positive read splits the header.
first235:
    ld a,(ready)
    or a
    jp nz,parseHead8
    ld a,(header8)
    cp 255
    jr nz,invalid
    ld a,(header8+1)
    and #e6
    cp #e2
    jr nz,invalid
    ld a,(header8+1)
    and #18
    cp 8
    jr z,invalid
    ld a,(header8+2)
    and 12
    cp 12
    jr z,invalid
    ld (frameStart),hl
    include "rate235.inc"
    ld a,1
    ld (ready),a
    ld (changed8),a
    ld a,(header8+2)
    call setRate8
    ld hl,(blockEnd8)
    ld de,(frameStart)
    or a
    sbc hl,de
    ld bc,36
    or a
    sbc hl,bc
    jp c,parseHead8
    ld hl,32
    add hl,de
    push hl
    ld de,xVbri
    call match4
    pop hl
    jr z,.var
    ld hl,(frameStart)
    ld de,32
    ld a,(index8)
    cp 3
    ld a,(mode8)
    jr nc,.low
    cp 3
    jr nz,.read
    ld e,17
    jr .read
.low:
    ld e,17
    cp 3
    jr nz,.read
    ld e,9
.read:
    add hl,de
    push hl
    ld de,xXing
    call match4
    pop hl
    jr z,.var
    ld de,xInfo
    call match4
    jp nz,parseHead8
    jr .tag
.var:
    ld a,1
    ld (variable8),a
.tag:
    ld a,1
    ld (skipTag8),a
    xor a
    ld (baseRate8),a
    jp parseHead8
match4:
    ld b,4
.loop:
    ld a,(de)
    cp (hl)
    ret nz
    inc hl
    inc de
    djnz .loop
    ret
xXing: db "Xing"
xInfo: db "Info"
xVbri: db "VBRI"
    include "runtime235.inc"
    include "frames235.inc"
    include "signal235.inc"
    include "labels235.inc"
    align 256
    include "tables235.inc"
end235:
    assert end235<#8000
    savebin "ext235.bin",ext235,end235-ext235
; A247/clock pages are NEVER touched by the input callback.
    org #9db4
exit235:
    jp #9dd0
select235:
    ld hl,(#400d)
    ld de,#5a2a
    or a
    sbc hl,de
    ld hl,#b938
    ret nz
    jp #68aa
    assert $<=#9dc9
    savebin "pick235.bin",exit235,$-exit235
