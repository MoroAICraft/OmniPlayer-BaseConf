; OmniPlayer/BaseConf.
    device zxspectrum128
; Slot 4 only. 198 moved validation to MI98/MI02. Reuse its old body,
; never the active state at 5502+, the progress code or the PT3 overlay.
slow254 equ #5222
fast254 equ #5239
legacy254 equ #5a56
initcall254 equ #5b26
spin254 equ #6478
vector254 equ #38
    org #5241
; Reached instead of JP 40FA ONLY when both manual overrides are off.
select254:
    ld a,(#5a79)
    cp #ff
    jr nz,.old
    ld hl,calibrate254
    ld (initcall254),hl
.old:
    jp #40fa
; The new host is only called after the file and helper were validated.
; Restore the original init call for subsequent files in this driver.
calibrate254:
    ld hl,legacy254
    ld (initcall254),hl
    ld hl,(vector254)
    ld de,#c5f5
    or a
    sbc hl,de
    jr nz,safe254
    ld a,(vector254+2)
    cp #d5
    jr nz,safe254
    call slow254
    call measure254
    ld (target254),hl
    ld de,500
    or a
    sbc hl,de
    jr c,stay254
    ld de,181
    sbc hl,de
    jr nc,stay254
    call measure254
    call difference254
    jr nz,stay254
    cp 3
    jr nc,stay254
    call fast254
    ld c,#f2
    call 5
    call setup254
    ld hl,data254
    ld (gate254+1),hl
    jr search254

; Full original 3.5 MHz init on subsequent files too.
safe254:
    call notice254
    ld a,#cd
    ld (legacy254),a
    ld a,8
    ld (spin254),a
    jp legacy254
stay254:
    call notice254
    ld a,#cd
    ld (legacy254),a
    ld a,8
    ld (spin254),a
    jp legacy254+3

; Search 1..127 NOPs using the actual OUT / delay / branch path.
; A larger entry address shortens the interval. C is signed step.
search254:
    ld a,low (tail254-64)
.next:
    ld (slide254+1),a
    call measure254
    ld a,h
    or l
    jr z,safe254
    call difference254
    jr nz,.move
    ld hl,besterr254
    cp (hl)
    jr nc,.move
    ld (hl),a
    ld a,(slide254+1)
    ld (best254),a
    ld a,(besterr254)
    cp 2
    jr c,.done
.move:
    ld a,(step254)
    or a
    jr z,.done
    ld a,(slide254+1)
    sub c
    ld hl,step254
    srl (hl)
    jr .next
.done:
    ld a,(best254)
    or a
    jr z,safe254
    ld (slide254+1),a
    call confirm254
    jr nc,safe254
    call confirm254
    jr nc,safe254

; Self-modification is confined to the private driver page. No probe
; path is used during playback, even on pause, stop or note recovery.
    ; Scale the stop hold from the measured pad too. Fixed code,
    ; including R14 selection, follows it before any next start bit.
    ; 1..127 NOPs -> 5..36 delay loops, computed only once.
    ld hl,best254
    ld a,low (tail254+20)
    sub (hl)
    srl a
    srl a
    ld (hold254+1),a
    ld a,#1a              ; RR D in place of BIT 3,H
    ld (shift254+1),a
    ld a,#fa
    ld (level254+1),a
    ld hl,finish254
    ld (endjump254+1),hl
    ld hl,setup254
    ld (initcall254),hl
    ld hl,start254
    ld (#5a82),hl
    ld a,#c3
    ld (#5a81),a
    ret
confirm254:
    call measure254
    call difference254
    jr z,.ok
    or a
    ret
.ok:
    cp 6
    ret
difference254:
    ld de,(target254)
    or a
    sbc hl,de
    ld a,(step254)
    jr nc,.positive
    neg
    ex de,hl
    ld hl,0
    or a
    sbc hl,de
.positive:
    ld c,a
    ld a,h
    or a
    ld a,l
    ret
step254: db 32
besterr254: db 6
best254: db 0
target254: dw 0

; Two IM1 edges. Like the NedoOS benchmark, intercept only during
; the timed loop. No BDOS calls or paging in this section. Unlike HALT,
; either half always terminates after at most 2048 iterations.
measure254:
    di
    ld hl,(vector254)
    push hl
    ld a,(vector254+2)
    push af
    ld a,#c3
    ld (vector254),a
    ld hl,irq254
    ld (vector254+1),hl
    ld hl,#e800
    ld bc,#bffd
    ei
gate254:
    jp ref254
; Reference at forced 3.5 MHz. 7+5*14+7+4+6+8+10 = 112 T.
ref254:
    ld a,5
.spin:
    dec a
    jp nz,.spin
    ld a,0
    nop
    inc hl
    bit 3,h
    jp nz,ref254
captured254:
    di
    ld a,h
    and 7
    ld h,a
    ex de,hl
    pop af
    ld (vector254+2),a
    pop hl
    ld (vector254),hl
    ex de,hl
    ei
    ret
irq254:
    push af
    bit 4,h
    jr nz,.stop
    ld hl,#f800
    pop af
    ei
    ret
.stop:
    res 3,h
    pop af
    ret

; First entry at 5A76 still selects AY R14 and loads BC=BFFD under DI.
; The sentinel is shifted through D with the data, least significant
; bit first. Test and play use identical instruction lengths and timing.
    ; Keep the data path aligned as measured on BaseConf in turbo mode.
    db 0
data254:
    sbc a,a
    and 4
level254:
    or #fe
out254:
    out (c),a
    inc hl
slide254:
    jp tail254-64
shift254:
    bit 3,h
    jp nz,data254
    sbc a,a
    and 4
    or #fe
stop254:
    out (c),a
endjump254:
    jp captured254

start254:
    push hl
    ; Extra R14 address-to-data setup, outside the 10-bit character.
    ; Avoid back-to-back turbo writes without changing driver ports.
    jr $+2
    jr $+2
    scf
    ld a,#fa
    jp out254
finish254:
    pop hl
hold254:
    ld a,0
.stopbit:
    dec a
    jp nz,.stopbit
    ei
    ret
; The label is transient and only indicates automatic fallback.
notice254:
    ld hl,(#605f)
    ld de,18
    add hl,de
    ex de,hl
    ld hl,fallback254
    ld bc,12
    ldir
    ret
fallback254: db 'MS 3.5 MHz)',0
; R7 is the same as in 253. Give external cards time between both
; selector accesses, direction setup and a known high TX before reset.
setup254:
    ld bc,#fffd
    ld a,(#5a5e)
    out (c),a
    call gap254
    ld a,7
    out (c),a
    call gap254
    ld b,#bf
    ld a,#fc
    out (c),a
    call gap254
    ld b,#ff
    ld a,14
    out (c),a
    call gap254
    ld b,#bf
    ld a,#fe
    out (c),a
    ld a,36
    jr settle254
gap254:
    ld a,4
settle254:
    dec a
    jr nz,settle254
    ret
limit254:
    assert $ <= #5432
    savebin "u254.bin",select254,limit254-select254

    org #5434
pad254:
    ds 127,0
tail254:
    ; Constant phase trim. No data fetches from other pages, no stack
    ; traffic. Both jumps are also executed by the measurement loop.
    jr $+2
    jr $+2
    jp shift254
padend254:
    assert high pad254 == high (tail254+20)
    assert (tail254-64)-(32+16+8+4+2+1) == pad254
    assert (tail254-64)+(32+16+8+4+2+1) < tail254
    assert $ == #54ba
    savebin "pad254.bin",pad254,padend254-pad254
