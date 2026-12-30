.scan:
 inc hl
 inc hl
 ld de,4
 ld b,0
.cell:
 ld a,(hl)
 and 15
 cp 8
 jr z,.yes
 cp 14
 jr nz,.step
 inc hl
 ld a,(hl)
 dec hl
 and #f0
 cp #80
 jr z,.yes
.step:
 add hl,de
 djnz .cell
 pop bc
.already:
 dec b
 jp nz,.next
 ld a,(refill)
 or a
 ret z
 ld hl,#8000
 ld de,0
 call .seek
.no:
 xor a
 ret
.seek:
 ld a,(#528b)
 ld b,a
 ld c,#4a
 call 5
 or a
 ret z
 jp bad11
.yes:
 pop bc
 or a
 ret
refill: db 0
