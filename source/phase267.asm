 DEVICE ZXSPECTRUM128
 ORG #69ba
start267:
 ; On entry HL = unsigned rate - 50, CF = rate < 50. 50+ is unchanged.
 jr nc,high267
 xor a
 sub l
 ld c,a
 ld b,0
 cp 3
 jr nc,save267
 ; First tick remains immediate. Phase of +23 (48) or +24 (49) after it.
 ; For a half-frame tie choose the later raster. Count is exact per second.
 ld c,25
 jr save267
high267:
 ld bc,0
save267:
 ASSERT $ == #69cc
 SAVEBIN "phase267.bin",start267,$-start267
