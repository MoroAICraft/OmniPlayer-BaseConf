 DEVICE ZXSPECTRUM128
 ; Only the transition from one actual PSG to two needs this update.
 ; Keep the full window for real song changes, before any sound.
 ORG #4341
notify252:
 call #413b
 ld a,(#431e)
 ld hl,#42f1
 cp (hl)
 ret z
 ld (hl),a
 push de
 ld a,#2f
 call #3555
 pop de
 ret
 ASSERT $<=#4357
 SAVEBIN "notify252.bin",notify252,$-notify252

 ; 70F6 is the last byte of the AY port detector. Stop before the
 ; first instruction of the next VM dispatch table at 7100.
 ORG #70f7
newSong252:
 ld a,#15
 call #3555
 jp #0b37
 ASSERT $<#7100
 SAVEBIN "newSong252.bin",newSong252,$-newSong252

 ; Common overlay. The original B44A scanner already skips both
 ; keys for current=last=0. Keep its checks, clip and cursor restore.
 ORG #ecb0
keys252:
 push de
 ld hl,(#dafa)
 ld de,#5941
 or a
 sbc hl,de
 jr nz,.done
 ld a,(#d5d3+2)
 cp ' '
 jr nz,.done
 push bc
 ld hl,#d5d3
 ld e,8+6
 call #b44a
 ld d,14
 call #83f7
 ld e,#0f
 call #840d
 pop bc
.done:
 pop de
 jp #cdd8
 ; At CD3D, CP 2F has already tested the subcommand. Preserve the
 ; exact targets and flags on both sides. 2F was previously unused.
delta252:
 jp c,#dddc
 jp nz,#cd40
 ; Only the digit in Chips and the two digits after Song in Info
 ; change. XY and PUT preserve DE. The Chips column (15) is also
 ; the normal #0F attribute fed to the existing theme mapper.
 ld de,#0c0f
 call #840d
 ld a,'2'
 call cell252
 ld de,#0e24
 ld a,'6'
 call cell252
 ld e,40
 ld a,'2'
cell252:
 call #83f7
 jp #83e5
 ASSERT $<#ed00
 SAVEBIN "overlay252.bin",keys252,$-keys252
