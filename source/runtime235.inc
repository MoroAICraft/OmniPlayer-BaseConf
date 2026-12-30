active: db 0
tagdone: db 0
playing: db 0
ready: db 0
refined: db 0
frameStart: dw 0
lastPoll: dw 0
elapsed: dd 0
; Poll in the service loop only on a new OS tick. GS replies with
; elapsed seconds and samples its decoder AFTER replying. No IRQ owner.
service:
    push af
    ld a,(active)
    or a
    jr nz,.run
.old:
    pop af
    jp #5b70
.run:
    push bc
    ld c,#f1
    call 5
    ld de,(lastPoll)
    ld (lastPoll),hl
    ld a,(playing)
    or a
    jr nz,.delta
    inc a
    ld (playing),a
    ld de,1
    jr .sample
.delta:
    or a
    sbc hl,de
    jr z,.info
    ld e,l
    ld a,h
    or a
    jr nz,.drop
    ld a,e
    cp 51
    jr c,.sample
.drop:
    ld e,1
.sample:
    call sampleTime8
    call audioTime8
    ld d,0
    ld hl,(elapsed)
    add hl,de
    ld (elapsed),hl
    jr nc,.lead
    ld hl,(elapsed+2)
    inc hl
    ld (elapsed+2),hl
.lead:
    ld hl,lead8
    ld a,(hl)
    sub e
    jp pe,.clamp
    jp p,.ok
    cp -50 & 255
    jr nc,.ok
.clamp:
    ld a,-50 & 255
.ok:
    ld (hl),a
.info:
    pop bc
    ld a,(ready)
    or a
    jr z,.old
    pop af
    ld a,(exact8)
    or a
    call nz,refine
    ld a,(changed8)
    or a
    ret z
    call makeInfo8
    ld hl,caption
    ld (#5614),hl
    ld a,10
    ld (#5616),a
    ld ix,#560f
    jp #4749
pause235:
    ld c,#f1
    call 5
    ld (lastPoll),hl
    ld ix,#55cf
    ret
; Only called while gpui is mapped by BaseConf. Its standard counter
; keeps running independently in case the decoder has no reliable SCI.
displayed:
    ld a,(active)
    or a
    ret z
    ld a,(playing)
    or a
    ret z
    ld a,(#4780)
    cp 1
    ret nz
    ld a,(refined)
    dec a
    call z,finalize
    ld hl,elapsed
    ld de,#b938
    ld bc,4
    ldir
    ld hl,#b938
    ret
refine:
    xor a
    ld (exact8),a
    ld a,(variable8)
    or a
    jr z,.t
    ld (changed8),a
.t:
    ld hl,(sumTick8)
    ld a,(sumTick8+2)
    cp 5
    ret nc
    or h
    or l
    ret z
    ld a,1
    ld (refined),a
    ret
; Complete audio frames determine final progress, never driver EOF.
; No I/O and no new page while the UI page is mapped.
finalize:
    ld a,2
    ld (refined),a
    ld a,(#9e25)
    cp 3
    ret nz
    ld a,(#9e2f)
    or a
    ret z
    ld hl,(sumTick8)
    ld a,(sumTick8+2)
    ld (#ba88),hl
    ld (#ba8a),a
    ld ix,0
    ld de,50
.loop:
    or a
    sbc hl,de
    sbc a,0
    jr c,.end
    inc ix
    jr .loop
.end:
    push ix
    pop hl
    ld de,6000
    or a
    sbc hl,de
    ret nc
    add hl,de
    ld (#9e44),hl
    push hl
    ld hl,#9686
    ld de,#a1aa
    ld bc,6
    ldir
    pop hl
    ld de,#a1b2
    ld bc,60
    ld a,255
.min:
    inc a
    or a
    sbc hl,bc
    jr nc,.min
    add hl,bc
    ld c,l
    call #9de7
    inc de
    ld a,c
    call #9de7
    jp #97c5
