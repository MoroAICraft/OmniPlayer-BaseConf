 DEVICE ZXSPECTRUM128
 include "version.inc"
 ; Slot 2 remains resident across GS MOD / MP3 changes. Only the GS
 ; driver owns this range. The 1K four-channel probe is done before render.
 IF VERSION >= 248
modDelta equ #0a00
modWindow equ #7700
seenPan equ #7b00
 ELSE
modDelta equ 0
modWindow equ #6c40
seenPan equ #7050
 ENDIF
seenFour equ #7100+modDelta
modState equ #71b1+modDelta
modFx equ #7500+modDelta
 IF VERSION >= 248
 ASSERT modWindow+1024<=seenPan && seenPan==seenFour
 ASSERT seenFour+128<=modState && modState+8+654<=modFx
 ASSERT modFx+16<=#8000
 ENDIF
 ORG #64e1
boot:
 ld (initial),hl
 ld de,1084
 or a
 sbc hl,de
 jp c,stock
 ld hl,(#8438)
 ld de,(#843a)
 ld a,d
 cp '1'
 jr z,.cd
 cp 'N'
 jp nz,tryfour
 ld a,e
 cp 'H'
 jp nz,tryfour
 ld a,h
 cp 'C'
 jp nz,tryfour
 ld a,l
.digit:
 cp '8'
 jr z,.eight
 cp '6'
 jp nz,tryfour
 jr .set
.cd:
 ld a,e
 IF VERSION < 248
 cp '8'
 jp nz,tryfour
 ENDIF
 ld de,#4443
 or a
 sbc hl,de
 jp nz,tryfour
 IF VERSION >= 248
 ; D was '1' and the prefix is CD. Check E like the first CHN digit.
 jr .digit
 ds 3,0   ; keep the version test and all entry points at the same offsets
 ENDIF
.eight:
 ld a,'8'
.set:
 sub '0'
 ld (mode10),a
 ld b,31
 call numbers
 ld a,(#83b6)
 dec a
 cp 128
 jp nc,bad11
 ld a,(#4676)
 or a
 jp nz,small11
 ld a,(#4675)
 cp 16
 jp nc,small11
 ; Of two scratch pages, one is the file header and the other
 ; the overlay. Map the first 16K at C000, the second at 8000.
 ld a,(#425c)
 ld (pages),a
 rst #28
 ld a,(#425f)
 rst #20
 ld de,filename
 call #0e13
 or a
 jp nz,missing
 ld a,b
 ld (handle),a
 ld de,#8000
 ld hl,#4000
 ld c,#48
 call 5
 push af
 push hl
 ld a,(handle)
 ld b,a
 ld c,#45
 call 5
 pop hl
 pop af
 or a
 jp nz,missing
 ld de,#4000
 or a
 sbc hl,de
 jp nz,missing
 ld hl,(#bffe)
 ld de,VERSION
 or a
 sbc hl,de
 jp nz,missing
 ld a,1
 ld (taken),a
 jp loadwide
tryfour:
 IF VERSION >= 229
 call scanFour
 jr z,stock
 ld a,52
 jp boot.set
 ENDIF
stock:
 ld hl,(initial)
 push hl
 call normalInfo
 jp #4333
selectWide:
 ld a,(#425f)
 rst #20
 ld a,(#425c)
 rst #28
 ret
run:
 ld a,(live)
 or a
 jp z,#4771
 ld a,(#401f)
 or a
 jr nz,.wait
 call selectWide
 jp tick10
.wait:
 ld c,#f2
 call 5
 or 1
 ret
toggle:
 ld a,(live)
 or a
 jp z,#4448
 ld a,(#401f)
 xor 1
 ld (#401f),a
 ld a,#34
 jr z,.resume
 dec a
.resume:
 out (#bb),a
 call #5a3f
 ld hl,#541e
 ld a,(#401f)
 or a
 jp z,#4490
 ld hl,#542d
 jp #4490
leave:
 ld a,(live)
 or a
 call nz,release
 jp #474c
release:
 xor a
 ld (live),a
 ld a,(#425f)
 rst #28
 ld a,(#425c)
 rst #20
.more:
 ld a,(taken)
 cp 2
 ret c
 dec a
 ld (taken),a
 ld l,a
 ld h,0
 ld de,pages
 add hl,de
 ld e,(hl)
 ld c,#fd
 call 5
 jr .more
fail:
 ld (#4014),hl
 ld a,(live)
 or a
 jr nz,finish
 ld sp,(#442e)
 ld a,(sent)
 or a
 jr z,.none
 ld a,#f3
 out (#bb),a
.none:
 xor a
 ld (sent),a
 call release
 jp #44e5
finish:
 ld sp,(saved)
 xor a
 ret
bad11:
 ld hl,invalid
 jr fail
small11:
 ld hl,small
 jr fail
missing:
 ld hl,lost
 jr fail
unsupported11:
 ld hl,wrong
 jr fail
timefail11:
 ld hl,timeout
 jr fail
filename: db "/bin/gp/gpwide.bin",0,0,0
initial: dw 0
saved: dw 0
handle: db 0
mode10: db 0
live: db 0
sent: db 0
taken: db 0
 IF VERSION >= 248
 ; GS slot only, just past end240. The old table overwrote displayed
 ; at #6C0C from file page 12 onwards, even during the UI clock IRQ.
pages equ #7640
 ASSERT pages+64 <= #7680
 ELSE
pages equ #6c00
 ENDIF
invalid: db "Invalid MOD data.",0
small: db "Not enough MOD RAM.",0
lost: db "Check gpwide.bin.",0
wrong: db "Unsupported GS card.",0
timeout: db "GS timeout.",0
 IF VERSION >= 229
 include "four.inc"
 ENDIF
 include "info.inc"
bootend:
 ASSERT bootend <= #68b3
 SAVEBIN "wideboot.bin",boot,bootend-boot
 ORG #8000
loadwide:
 ; Size remaining after page 0. Next source pages are individually
 ; allocated. Never assume that the DOS allocator hands out a range.
 ld hl,(#4673)
 ld a,(#4675)
 ld de,#4000
 or a
 sbc hl,de
 sbc a,0
 jp c,.done
 ld (left),hl
 ld (left+2),a
 ld a,(#528b)
 ld b,a
 ld hl,#4000
 ld de,0
 ld c,#4a
 call 5
 or a
 jp nz,bad11
.loop:
 ld hl,(left)
 ld a,(left+2)
 or h
 or l
 jr z,.done
 ld a,(taken)
 cp 64
 jp nc,small11
 ld c,#fc
 call 5
 or a
 jp nz,small11
 ld a,(taken)
 ld l,a
 ld h,0
 ld bc,pages
 add hl,bc
 ld (hl),e
 inc a
 ld (taken),a
 ld a,e
 rst #28
 ld hl,(left)
 ld a,(left+2)
 ld de,#4000
 or a
 sbc hl,de
 sbc a,0
 jr nc,.full
 add hl,de
 ex de,hl
 xor a
 ld hl,0
.full:
 ld (left),hl
 ld (left+2),a
 ex de,hl
 push hl
 ld de,#c000
 call #528a
 pop de
 or a
 jp nz,bad11
 or a
 sbc hl,de
 jp nz,bad11
 jr .loop
.done:
 call #5a8c
 xor a
 ld (sent),a
 jp begin11
left: ds 3
rt_map3:
 push hl
 push de
 ld e,a
 ld a,(taken)
 cp e
 jr z,.past
 jp c,bad11
 ld d,0
 ld hl,pages
 add hl,de
 ld a,(hl)
 push bc
 rst #28
 pop bc
.past:
 pop de
 pop hl
 ret
busy_arm:
 ld a,1
 ld (sent),a
busy_stop:
 ret
includehost:
 include "host.inc"
initready:
 xor a
 ld hl,modFx
 ld b,8
.z:
 ld (hl),a
 inc hl
 djnz .z
 call setupPan12e
 ld hl,0
 ld (phase10),hl
 inc h
 ld (unit10),hl
 ld a,1
 ld (live),a
 xor a
 ld (sent),a
 jp #43f9
tick10:
 ld (saved),sp
 ld c,#f2
 call 5
 ld hl,(phase10)
.loop:
 ld a,h
 or a
 jr nz,.finished
 push hl
 call play11
 pop hl
 ret z
 ld de,(unit10)
 add hl,de
 jr .loop
.finished:
 dec h
 ld (phase10),hl
 or 1
 ret
jump10:
 ld hl,modState+8
 cp (hl)
 jp c,finish
 jp z,finish
 ld (hl),a
 ret
phase10: dw 0
unit10: dw 256
pan12e: db 0
 include "common.inc"
 include "panner.inc"
 include "prepan.inc"
row: ds 32
ptr: dw 0
 IF VERSION >= 248
; The last sample byte was consumed. Only now let GS post its response.
ack248:
 ld a,#37
 call command11
 jp reply11
 ENDIF
hostend:
 ASSERT hostend<=#9000
 ORG #9000
 incbin "gsneo.bin"
 ORG #a000
lut12: incbin "lut12.bin"
 ORG #b000
 incbin "tracker.bin"
 ORG #bffe
 dw VERSION
 SAVEBIN "gpwide.bin",#8000,#4000
