 DEVICE ZXSPECTRUM128
 ; UI S3M scanner, previously skipped code at 9B56 handles null pointers.
 ; Read-only against C000. The checked driver decides if preview is legal.
 org #9476
previewClock:
 ld a,(#9e34)
 cp 2
 jr nz,.done
 ld hl,(#9e4a)
 inc hl
 ld a,h
 or l
 jr nz,.done
 ld hl,(#c024)
 ld a,h
 or a
 jr nz,.done
 ld a,l
 dec a
 cp 100
 jr nc,.done
 inc a
 ld b,a
 ld (#9e34),a
 ld hl,#9e4a
 xor a
.loop:
 ld (hl),a
 inc a
 inc hl
 djnz .loop
.done:
 ld a,(#c031)
 ret
 assert $ <= #94a4
 SAVEBIN "view231.bin",previewClock,$-previewClock
