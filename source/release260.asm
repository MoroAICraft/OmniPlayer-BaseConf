; 260 - slot 13 only
 DEVICE ZXSPECTRUM128
 ; Only the two accepted foreground transitions. No timing loops in
 ; the IRQ, no change to pause/resume, error or INIT, no new RAM.
 ; Keep the existing unknown-length string and common epilogue.
 ORG #6f5e
unknown260:
 ld hl,#2d2d
 ld (#783b),hl
 ld (#783e),hl
 jr #6f72
switch260:
 call release260
 jp #4232
 ds #6f72-$,0
 SAVEBIN "unknown260.bin",unknown260,$-unknown260
 ORG #6fb4
stop260:
 call release260
 jp #4198
release260:
 ld a,(#401f)
 or a
 ret nz
 push hl
 ld l,15
.pass:
 ld d,0
 ld a,(#431a)
 cp '6'
 jr nz,.one
 ld a,#fe
 call chip260
.one:
 ld a,#ff
 call chip260
 ld a,d
 or a
 jr z,.end
 dec l
 jr z,.end
 ld b,219
.hold:
 djnz .hold
 jr .pass
.end:
 pop hl
 ret
chip260:
 ld bc,#fffd
 call #6135
 ld e,8
level260:
 out (c),e
 nop
 nop
 in a,(c)
 and 31
 dec a
 cp 15
 jr nc,skip260
 ld b,#bf
 out (c),a
step260:
 ld b,#ff
 or d
 ld d,a
skip260:
 inc e
 ld a,e
 cp 11
 jr c,level260
 ret
end260:
 ASSERT $<=#7008
 ds #7008-$,0
 SAVEBIN "release260.bin",stop260,$-stop260
