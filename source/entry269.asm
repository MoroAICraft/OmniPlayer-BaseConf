; OmniPlayer BaseConf, restore keyboard ownership before playing YM.
 DEVICE ZXSPECTRUM128
 ; Slot 12, BaseConf only. The loader polls through #42AF. Then the
 ; application renders Info, and long-running helpers scan #FE under DI.
 ; A short press between those two points is still in the NedoOS queue.
 ; This is the foreground path, NOT the IRQ entry.
 ORG #73D9
arm269:
 ld (#4B76),a       ; replaced store, A=1 after #4BB7 installed #4BEE
 ld (armed269+1),a
 ret
enter269:
 push ix            ; original pushes, restored by #49A0
 push iy
armed269:
 ld a,0
 or a
 jp z,#4990
 push bc
 push de
 push hl
 call #0FB4         ; read deferred byte first, else NedoOS RST 08
 pop hl
 pop de
 pop bc
 ld (#0FB5),a       ; replay via original application key path including P
 or a
 jp nz,#49A0        ; NZ -> skip automatic advance, return to #01FD
 ld (armed269+1),a  ; queue empty, start helper; do not poll on live ticks
 jp #4990
limit269:
 ASSERT limit269<=#7400
 SAVEBIN "entry269.bin",arm269,$-arm269
