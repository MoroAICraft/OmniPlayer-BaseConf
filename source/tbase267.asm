 DEVICE ZXSPECTRUM128
 ; Installed only in the BaseConf gp.plr PSG engine. Loader and probe, no IRQ.
 ; Use the existing device byte and detected capabilities, never probe ports.
 ORG #73a8
base267:
 push af
 ld hl,12500
 ld a,(#0ff2)
 cp 2
 jr nz,.done
 ld a,(#0ff9)
 and 8
 jr z,.done
 ; YMF278B standard 33.8688 MHz clock / (19*36*4), nearest integer.
 ld hl,12379
.done:
 pop af
 ret
 ; An IRQ flag can hold only one timeout. Once the timer has passed
 ; the probe, wait for the UI to enter its polling loop before tick 0.
 ; Mode 3 has no timer in flight. #41F3 can clear it just like mode 1.
 ds #73c0-$,0
arm267:
 call #41f3
 ld a,3
 ld (#4390),a
 jp #4272
poll267:
 ld a,(#4390)
 cp 3
 jp nz,#41b0
 call #4255
 jp #41d9
limit267:
 ASSERT limit267 <= #7400
 SAVEBIN "tbase267.bin",base267,$-base267
