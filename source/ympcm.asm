    DEVICE ZXSPECTRUM128
; Reuse the version already matched by the hardware-independent detector.
; B is the remaining signature count. No assumptions about bank pointers
; or file names. No carry on mismatch. The same pop bc / RST and pop de
; at #4AED still restore the page and the original status.
    ORG #4ae3
ymVersion:
    ld a,c
    pop bc
    or a
    call z,ymTypedInfo
    jr c,#4aed
    djnz #4ad3
    ASSERT $ == #4aed
    SAVEBIN "versionym.bin",ymVersion,$-ymVersion
; Replaces an unreferenced pre-300Hz metadata routine immediately before
; the typed loader. Output is displayed only after the load succeeds.
    ORG #49db
ymTypedInfo:
    push hl
    ld a,b
    cp 3
    ld hl,ymMixText
    jr z,.set
    ld a,'3'
    sub b
    ld (ymTrackerText+9),a
    ld hl,ymTrackerText
.set:
    ld (#4533),hl
    pop hl
    xor a
    scf
    ret
    ASSERT $ <= #49f4
    SAVEBIN "typed.bin",ymTypedInfo,$-ymTypedInfo
    ORG #476b
ymTrackerText:
    db "Info: YMT1|3 ch/1 PSG|50 Hz|PCM:8 kHz",0
    ASSERT $ <= #4792
    SAVEBIN "tracker.bin",ymTrackerText,$-ymTrackerText
; #47E2 is the terminator of the five-byte MHz suffix copied at #7BED.
    ORG #47e3
ymMixText:
    db "Info: MIX1 | Mono PCM/1 PSG",0
    ASSERT $ <= #4800
    SAVEBIN "mixtext.bin",ymMixText,$-ymMixText
