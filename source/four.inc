 ; Keep GS ROM for ordinary four-channel music. The first 30
 ; patterns are already in memory. Probe later ones in private
 ; scratch without changing the resident file buffer.
scanFour:
 call #4b0e
 jp nz,.no
 ld a,(#4675)
 cp 15
 jp nc,.no
 ; If the overlay cannot handle an instrument, retain ROM playback.
 ld b,31
 ld hl,#802a
 ld de,30
.inspect:
 bit 7,(hl)
 jp nz,.no
 add hl,de
 djnz .inspect
 ld hl,seenFour
 ld de,seenFour+1
 ld bc,127
 ld (hl),0
 ldir
 ld a,(#83b6)
 dec a
 cp 128
 jp nc,.no
 inc a
 ld b,a
 ld ix,#83b8
.next:
 ld a,(ix+0)
 inc ix
 cp 128
 jp nc,.no
 ld h,high seenFour
 ld l,a
 bit 0,(hl)
 jr nz,.already
 inc (hl)
 push bc
 ld h,0
 add hl,hl
 add hl,hl
 ld a,h
 ld h,l
 ld l,0
 ld de,1084
 add hl,de
 adc a,0
 ld e,a
 ld d,0
 or a
 jr nz,.more
 ld a,h
 cp #7d
 jr nc,.more
 ld bc,(initial)
 ld a,h
 add a,4
 cp b
 jr c,.safe
 jr nz,.truncated
 ld a,l
 cp c
 jr c,.safe
 jr z,.safe
.truncated:
 pop bc
 jr .no
.safe:
 set 7,h
 jr .scan
.more:
 call .seek
 ld hl,1024
 ld de,modWindow
 call #528a
 or a
 jp nz,bad11
 ld a,h
 cp 4
 jp nz,bad11
 ld (refill),a
 ld hl,modWindow
 include "panflag.asm"
