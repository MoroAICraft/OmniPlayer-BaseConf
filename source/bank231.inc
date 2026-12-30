 DEVICE ZXSPECTRUM128
 include "bcabi.inc"
 ; This 16 KiB block is copied by #4073 to a private, already allocated
 ; lookup page. Low periods C000-DFFF are untouched. For the upper half
 ; store 4096 low bytes and three 256-byte arrays describing the high
 ; byte before/after the only transition within a group of 16 words.
 ; Both decoders are entered only with the lookup page mapped to C000.
 ORG #f300
period231:
 ld a,h
 cp #e0
 jr nc,.high
 ld d,(hl)
 inc hl
 ld l,(hl)
 ret
.high:
 ; HL = E000 + 2*i. DE and A are scratch as in the stock clock code.
 srl h
 rr l
 ld a,h
 add a,#70
 ld h,a
 ld e,(hl)
 ld a,l
 and 15
 ld d,a
 dup 4
 srl h
 rr l
 edup
 ld h,#f0
 ld a,d
 cp (hl)
 inc h
 jr c,.first
 inc h
.first:
 ld d,(hl)
 ld l,e
 ret

; The mutually exclusive part of the driver occupies 4700..4DFF.
; Exchange seven pages in the private copy, retaining self-modified
; code and data for MOD. Neither global storage nor the SD is touched.
; Called at validation, before any file pages have been mapped.
route231:
 ld a,(#67ea)
 ld hl,mode231
 cp (hl)
 jr z,.ready
 ld (hl),a
 ld hl,#f500
 ld de,#4700
 ld b,7
.outer:
 push bc
 ld b,0
.loop:
 ld a,(de)
 ld c,(hl)
 ld (hl),a
 ld a,c
 ld (de),a
 inc hl
 inc de
 djnz .loop
 pop bc
 djnz .outer
.ready:
 xor a
 ld (#6921),a
 ld a,(#67ea)
 cp 2
 call z,reset231
 ld de,(#638b)
 ret
mode231: db 1
reset231:
 xor a
 ld (preview14),a
 ld (packed14),a
 ld (labelMode),a
 ld hl,owners14
 ld de,owners14+1
 ld bc,71
 ld (hl),a
 ldir
 ; Restore the standard 24-voice path on reuse after a wide module.
 ld (#5309),a
 ld a,#0c
 ld (#531a),a
 ld hl,#77fd
 ld (#5b2e),hl
 ld a,5
 ld (#5b30),a
 ld hl,#7efd
 ld (#5d69),hl
 ld (#5ec1),hl
 ld (#5ecd),hl
 ld (#5ee0),hl
 xor a
 ld (#5d6b),a
 ld (#5ec3),a
 ld (#5ecf),a
 ld (#5ee2),a
 ld a,#3a
 ld (#5bf1),a
 ld hl,#6ffc
 ld (#5bf2),hl
 ld hl,#6fcb
 ld (#6a7a),hl
 ld a,#ca
 ld (#6a7c),a
 ld hl,select12d
 ld (#54cc),hl
 ret
 assert $ <= #f500
 ds #f500-$,0
 disp #4700
early231:
 call ram7
 ld a,(#4406)
 jp #52b4
