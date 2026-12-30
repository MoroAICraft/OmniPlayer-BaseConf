 DEVICE ZXSPECTRUM128
; BaseConf gpcat. Only the 64-record view at #154c is temporary during
; merge. The list handle and the NedoOS path at #224c remain intact.
total237 EQU #2970
base237 EQU #2972
chunks237 EQU #296e
keys237 EQU #154c
heads237 EQU keys237+256*12
 ASSERT heads237+256==#224c
tree237 EQU #2a00
pages237 EQU #2b00
 ORG #23a6
merge237:
 ld hl,(total237)
 ld a,h
 or l
 ret z
 ld (#297e),hl
 ld hl,0
 ld (#297c),hl
 ld hl,heads237
 ld de,heads237+1
 ld (hl),#ff
 ld bc,255
 ldir
 xor a
.init:
 push af
 ld d,a
 ld e,0
 call refresh237
 pop af
 inc a
 ld hl,chunks237
 cp (hl)
 jr nz,.init
 ld a,255
.start:
 push af
 call winner237
 pop af
 dec a
 jr nz,.start
.output:
 ld a,(tree237+1)
 ld d,a
 ld l,a
 ld h,0
 ld bc,heads237
 add hl,bc
 ld e,(hl)
 push hl
 push de
 ld hl,(#297c)
 call mapRef237
 pop de
 ld (hl),e
 inc hl
 ld (hl),d
 pop hl
 ld a,(chunks237)
 dec a
 cp d
 ld a,64
 jr nz,.compare
 ld a,(last237)
.compare:
 inc e
 cp e
 jr nz,.new
 ld (hl),#ff
 jr .up
.new:
 push de
 call refresh237
 pop de
.up:
 ld a,d
 srl a
 or 128
.replay:
 push af
 call winner237
 pop af
 srl a
 jr nz,.replay
 ld hl,(#297e)
 dec hl
 ld (#297e),hl
 ld a,h
 or l
 jr nz,.output
 jp #2377
; Byte offset in the sorted directory. The 256 two-byte references per
; bank use #f400..#f5ff after its four #d00 chunks. No new index bank.
mapRef237:
 ld (#297c),hl
 inc hl
 inc hl
 ld (#297c),hl
 dec hl
 dec hl
 push hl
 ld a,h
 srl a
 ld l,a
 ld h,high pages237
 ld a,(hl)
 rst #28
 pop hl
 ld a,h
 and 1
 add a,#f4
 ld h,a
 ret
key237:
 ld l,a
 ld h,0
 add hl,hl
 add hl,hl
 ld b,h
 ld c,l
 add hl,hl
 add hl,bc
 ld bc,keys237
 add hl,bc
 ret
refresh237:
 ld l,d
 ld h,0
 ld bc,heads237
 add hl,bc
 ld (hl),e
 push de
 call #237e
 call #24a1
 pop de
 ld a,d
 call key237
 ex de,hl
 ld hl,#2986
 ld bc,12
 ldir
 ret
 ASSERT $<=#24a1
 SAVEBIN "merge237.bin",#23a6,$-#23a6
 ORG #299e
; Only one comparison per level. Ties go left, preserving the original
; directory order within identical 12-byte sort keys.
winner237:
 push af
 add a,a
 ld d,a
 jr c,.leaves
 ld h,high tree237
 ld l,a
 ld d,(hl)
 inc hl
 ld e,(hl)
 jr .resolve
.leaves:
 ld e,d
 inc e
.resolve:
 ld h,0
 ld l,d
 ld bc,heads237
 add hl,bc
 bit 7,(hl)
 jr nz,.right
 ld h,0
 ld l,e
 add hl,bc
 bit 7,(hl)
 jr nz,.left
 push de
 ld a,d
 call key237
 ex de,hl
 ld a,l
 call key237
 ld b,12
.cmp:
 ld a,(de)
 cp (hl)
 jr nz,.diff
 inc hl
 inc de
 djnz .cmp
.diff:
 pop de
 jr z,.left
 jr c,.left
.right:
 ld d,e
.left:
 pop af
 ld h,high tree237
 ld l,a
 ld (hl),d
 ret
 ASSERT $<=tree237
 SAVEBIN "min237.bin",#299e,$-#299e
 ORG #2b40
reset237:
 xor a
 ld (partial237),a
 ld ix,pages237+4
 ld b,60
 call #2625
 jp #3529
page237:
 ld hl,(total237)
 ld a,h
 cp #40
 jr nc,.full
 ld l,h
 ld h,high pages237
 ld a,(hl)
 or a
 jr nz,.ok
 push hl
 ld c,#fc
 call 5
 pop hl
 or a
 jr nz,.full
 ld (hl),e
.ok:
 ld a,(#1548)
 ld (last237),a
 or a
 ret
.full:
 ld a,1
 ld (partial237),a
 scf
 ret
readRef237:
 ld hl,(#2980)
 push hl
 call mapRef237
 ld e,(hl)
 inc hl
 ld d,(hl)
 pop hl
 inc hl
 inc hl
 ld (#2980),hl
 ret
title237:
 ld a,(partial237)
 or a
 jp z,#290b
 ld hl,warning237
 ret
endKey237:
 ld ix,(#0ab8)
 call #251f
 jp nz,#0719
 ld hl,(total237)
 ld a,h
 or l
 ret z
 ld de,64
 or a
 sbc hl,de
 jr nc,.base
 ld hl,0
.base:
 ld (base237),hl
 call #24c2
 ld a,(#1548)
 dec a
 ld (#1549),a
 cp 20
 jr c,.top
 sub 19
 ld (#154a),a
.top:
 jp #0ab6
hook237:
 ld a,64
 ld (#110b),a
 ld a,#c3
 ld (#0715),a
 ld hl,endKey237
 ld (#0716),hl
 ret
warning237: db "Partial list - entry or RAM limit",0
last237: db 0
partial237: db 0
finish237:
 ; Late GPUI paints the frame twice and uses its own path pointer.
 ; Restore both the ordinary path and the incoming NedoOS mapping.
 ld a,(#358e)
 or a
 jp z,#24c2
 ld c,#fb
 call 5
 ld a,h
 push af
 ld a,(#358e)
 rst #20
 ld de,#1348
 ld a,(partial237)
 or a
 jr z,.path
 ld de,warning237
.path:
 ld hl,(#ac9e)
 call .check
 jr nz,.pop
 ld hl,(#b52d)
 call .check
 jr nz,.pop
 ld (#ac9e),de
 ld (#b52d),de
.pop:
 pop af
 rst #20
 jp #24c2
.check:
 ld bc,#1348
 or a
 sbc hl,bc
 ret z
 ld bc,warning237-#1348
 or a
 sbc hl,bc
 ret
tail237:
 ASSERT $<=#325e
 SAVEBIN "extra237.bin",#2b40,$-#2b40
