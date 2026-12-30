 DEVICE ZXSPECTRUM128
 ; Two callers use #0897. #089e still holds the time reference.
 ; The two 9-byte strings occupy #08a3..#08b4. The destination pointer
 ; at #08b5 is consumed by gpui. The old decimal helper #08b7..#08ce
 ; was unreachable since its callers became these data fields.
 ORG #0897
 ld (#08b5),de
 jp enter
 ASSERT $<=#089e
 SAVEBIN "timeentry.bin",#897,$-#897
 ORG #08b7
other:
 ld a,#14
 call #3555
finish:
 ld hl,#0840
 ld (#08db),hl
 pop iy
 pop ix
 pop hl
 pop de
 pop bc
 pop af
 ret
 ASSERT $<=#08cf
 SAVEBIN "timeexit.bin",#8b7,$-#8b7
 ORG #3f5d
enter:
 push af
 push bc
 push de
 push hl
 push ix
 push iy
 ld c,#fb
 call 5
 ld a,(#358e)
 cp h
 jp nz,other
 call #b88b
 jp finish
stackFloor:
 ASSERT $<=#3f78
 ds #3f8d-$,0
 SAVEBIN "timebody.bin",#3f5d,$-#3f5d
