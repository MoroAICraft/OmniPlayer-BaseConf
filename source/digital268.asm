; 268. NedoOS ZXAYEMUL
 DEVICE ZXSPECTRUM128
 ORG #540b
init258:
 ; Same initial state as 257. Keep IX intact even if NedoOS OPEN
 ; fails before the checked overlay has entered its own IX/IY guard.
 xor a
 ld (#54f3),a
 ld hl,#ffff
 ld (#54f4),hl
 ld hl,#456e
 ld (#450b),hl
 ld (#4553),hl
 ld hl,#61ed
 ld b,16
.clear:
 ld (hl),a
 inc hl
 djnz .clear
 ld a,'3'
 ld (#431a),a
 ld a,'1'
 ld (#431e),a
 ld (#42f1),a
 ld hl,(#782b)
 ld a,h
 cp #40
 jr nc,.go
 cp 2
 ret nz
 dec l
 ret nz
 ld a,(#7808)
 rst #20
 ld hl,#8201
 ld de,#5482
 ld b,12
 call #547a
 jr nz,.back
 ld hl,#834b
 ld b,13
 call #547a
 jr nz,.back
 ld a,(#0ffb)
 cp 2
 jr c,.go
 ld hl,(#7827)
 ld a,l
 xor 2
 or h
 jr nz,.go
 ld a,l
 ld (#53a4),a
.go:
 push ix
 call #6200
 pop ix
.back:
 jp #413b
 ASSERT $<=#547a
 ds #547a-$,0
 SAVEBIN "init258.bin",init258,$-init258
 ORG #8000
 INCBIN "gpay249.bin",0,#285
gate258:
 push ix
 push iy
 ld hl,(#782b)
 ld de,#0201
 or a
 sbc hl,de
 jp nz,detect258
 ; Rob F uses the whole area after 837F. Return into the lower stub.
 call #8000
drop258:
 pop iy
 pop ix
 jp #641f
return258:
 ld hl,#657e
 ld (#65b0),hl
 ld hl,#0c00
 ld (#56a4),hl
 INCLUDE "restore258.inc"
 ld hl,#4c59
 ld (#725f),hl
 ld hl,#b000
 ld de,#6609
 ld bc,#0667
 ldir
 jp #657e
 ; Firefly uses the tail of the auxiliary area for scatter code.
 ; Keep its read-only DE line in the last eight free bytes only.
 ; Called in the loader with the private helper at 8000, before playback.
lineFire265:
 ASSERT auxEnd263<=#67f8
 ld a,#f8
 ld (lineKey263.mask+1),a
 ld (lineKey263.align+1),a
 ld (lineKey263.target+1),a
 ld (lineKey263.index+1),a
 ld a,8
 ld (lineKey263.length+1),a
 ret
 ; Use the existing direct output loop if all SIX cursors stay in Q2/Q3.
 ; The display profile retains row263. All other profiles have the DE
 ; cache ending above this routine. Restore the original code on close.
prepare265:
 ld hl,boostStart
 ld (#7327),hl
 ld a,(#780b)
 ld (restore265+1),a
 ld a,(lineKey263.mask+1)
 cp #c0
 ret nz
 ld hl,srcHi265
 ld de,hi265
 ld bc,endHi265-hi265
 ldir
 ld hl,hi265
 ld (boostStart.test265+1),hl
 ret
srcHi265:
 DISP #6654
hi265:
 ASSERT hi265==row263
 or a
 jp p,boostStart.low
 call .ok
 ret nc
 ld hl,(#53b1)
 call .ok
 ret nc
 ld hl,(#f9ce)
 call .ok
 ret nc
 ld hl,(#f9d3)
 call .ok
 ret nc
 ld hl,(#f9d8)
 call .ok
 ret nc
 exx
 push de
 exx
 pop hl
 call .ok
 ret nc
 pop hl
 jp boostStart.direct265
.ok:
 ; Allow only mapped Q2/Q3. A cursor at FE00..FFFF would not be
 ; safe for ordinary samples. A *live* FF marker does not advance:
 ; it reloads a separately checked restart address before the next
 ; read. There are no guest writes inside this bounded batch.
 ld a,h
 or a
 ret p
 cp #fe
 ret c
 ld a,(hl)
 cp #ff
 ccf
 ret
endHi265:
 ASSERT endHi265<=#67c0
 ENT
 ASSERT $<=#8380
 ds #8380-$,0
 INCBIN "gpay249.bin",#380,#480
 ASSERT $==#8800
 MACRO local258
 DISP #6800
 ld a,(#7800)
 rst #20
 jp return258
 ENDM
 ; The host 257 VM filters FE. Retain the guest bit without writing
 ; a guest port into NedoOS. Trace this store in the model only.
 MACRO speaker258
 ld (guestBit258),a
 ENDM
guestBit258 equ #6c6f
detect258:
 ld a,(#780c)
 or a
 jp nz,drop258
 ld a,(#780d)
 cp 4
 jp nz,drop258
 ld a,(#470b)
 or a
 jp nz,drop258
 ; The four values in 7808..0B are the actual NedoOS handles.
 ; Save the loader incl. the 257 guard before using its retired buffer.
 ld a,(#780b)
 rst #28
 ld hl,#6609
 ld de,#b000
 ld bc,#0667
 ldir
 call test258
 ld hl,(#6800)
 ld de,#003a
 or a
 sbc hl,de
 jp nz,drop258
 ld a,(#6802)
 cp #78
 jp nz,drop258
 ; Keep the one auxiliary page alive as a raw allocation until the
 ; normal 65AF close/reload. Restore before 658F releases the handle.
 ld a,(#780e)
 ld (#7800),a
 ld a,1
 ld (#780c),a
 ld hl,#6800
 ld (#65b0),hl
 pop iy
 pop ix
 ret
 INCLUDE "digitalLoops268.inc"
end258:
 ASSERT end258<=#af89
 SAVEBIN "digital268.bin",#8000,$-#8000
