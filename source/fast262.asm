; Two bindings share the same 1136 byte, previously backed up buffer.
 ; All recognizers in the 261 overlay retain priority.
 DEVICE ZXSPECTRUM128
 ORG #a392
test262:
 call #8852
 ld hl,(#6800)
 ld de,#003a
 or a
 sbc hl,de
 ret z
 ld a,(#780a)
 rst #28
 ld hl,#c740
 ld de,srcA262+One.maskA262-#6800
 call srcA262+One.match262-#6800
 jr nz,.second
 ld hl,srcA262
 ld de,#6800
 ld bc,One.localEnd262-#6800
 ldir
 ld hl,One.gateA262
 ld (#720e),hl
 ld hl,One.bc262
 ld de,One.a262
 ld bc,One.b262
 jr .set
.second:
 ld hl,#e5a3
 ld de,srcR262+Two.maskR262-#6800
 call srcR262+Two.match262-#6800
 ret nz
 ld hl,#e62f
 ld de,srcR262+Two.tailR262-#6800
 call srcR262+Two.match262-#6800
 ret nz
 ld hl,srcR262
 ld de,#6800
 ld bc,Two.localEnd262-#6800
 ldir
 ld hl,Two.gateR262
 ld (#720e),hl
 ld hl,Two.bc262
 ld de,Two.a262
 ld bc,Two.b262
.set:
 ld (#730c),hl
 ld (#723e),de
 ld (#7211),bc
 ret
return262:
 ld hl,#7c0a
 ld (#723e),hl
 jp #829f
srcA262:
 MODULE One
second262 equ 0
 INCLUDE "mix262.inc"
 ENDMODULE
srcR262:
 MODULE Two
second262 equ 1
 INCLUDE "mix262.inc"
 ENDMODULE
end262:
 ASSERT $<=#af89
 SAVEBIN "fast262.bin",test262,end262-test262
