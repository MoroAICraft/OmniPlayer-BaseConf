 DEVICE ZXSPECTRUM128
 ORG #12eb
 ld hl,packed
 ld de,#8000
 call dzx0_standard
 ; After consuming ZX0, reuse only its dead packed bytes, never #224e..f.
 ld hl,opts
 ld de,#2250
 ld bc,finish-opts
 ldir
 ret
 INCLUDE 'f001_dzx0_standard.asm'
packed
 INCBIN 'f002_startup.zx0'
opts
 ASSERT opts>=#26f6
 INCBIN '../options222.bin'
finish
 ASSERT $<=#34f3
 SAVEBIN "unpack.bin",#12eb,$-#12eb
