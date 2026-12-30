; BaseConf 261 · foreground startup
 DEVICE ZXSPECTRUM128
 ; Module 13. Only the guest entry is moved. GP renders Info *after*
 ; returning from load and *before* polling the player on the main thread.
 ; The same boundary exists on the accepted [ ] path. Never interpret
 ; code in D5. No second VM run and no deferred PSG commands.
 ORG #4079
prepare261:
 ld hl,#424c
 ld (hl),#ff
 ld b,6
.clear2:
 inc hl
 ld (hl),0
 djnz .clear2
 ld hl,#53bb
 ld (hl),3
 ld b,5
.zero:
 inc hl
 ld (hl),0
 djnz .zero
 ld a,#dd
 ld (#476a),a
 ld a,#ff
 ld (#456c),a
 ld hl,#456d
 ld b,17
 xor a
.clear:
 ld (hl),a
 inc hl
 djnz .clear
 ; Fill ten guest pairs with the header word, PC=0 and SP from header.
 ld hl,(#7827)
 ld (#53a3),hl
 ld hl,#53a3
 ld de,#53a5
 ld bc,22
 ldir
 ld (#53ab),bc
 ld hl,(#7829)
 ld (#53b7),hl
 call #5408
 ; 424C is the slot's local debt byte, only consumed by foreground.
 ; At #78F0 it can be 0 or 1. FF denotes not yet activated.
 ; The pending mark above is set after the old stop. D5 remains
 ; inert until INIT completes. Includes stop before first poll.
 jp #410f
reset261:
 ld (#424c),a
 ld (#63e4),a
 ret
step261:
 ld hl,#424c
 ld a,(hl)
 inc a
 jp nz,#7897
 ld (hl),a
activate261:
 ld b,8
.next:
 push bc
 call #43b0
 call #413b
 pop bc
 ld a,(#53c2)
 or a
 jr nz,.done
 djnz .next
.done:
 ld a,(#456d)
 or a
 jr z,.ready
 ; VM fault before initial playback. Use the same GP cleanup as a
 ; failed subsong. Use GP's #0858 handshake to request the next item only on
 ; timeout. Manual cancellation returns NZ to the main loop.
 ld hl,#425b
 ld (#4014),hl
 call #06e9
 call #0809
 jp #0858
.ready:
 call #4103
 jp #7897
end261:
 ASSERT $<=#4103
 ds #4103-$,0
 SAVEBIN "prepare261.bin",prepare261,$-prepare261
