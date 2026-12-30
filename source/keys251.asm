 DEVICE ZXSPECTRUM128
 ; The final Info pass at D202 clears the raw text and any earlier colour.
 ; Reuse the UI's direction checks, theme mapping and clipping on that
 ; final buffer. Never use the AY slot fields for AYC or another format.
 ORG #ecb0
keys251:
 push de
 ld hl,(#dafa)          ; format letters normalised by D797
 ld de,#5941            ; AY
 or a
 sbc hl,de
 jr nz,.done
 ld a,(#d5d3+2)         ; final token is AY followed by a space
 cp ' '
 jr nz,.done
 ld a,(#7831)           ; last zero-based subsong
 or a
 jr z,.done
 push bc
 ld hl,#d5d3
 ld e,8+6               ; x after "Info: "
 call #b44a             ; existing [ ] handler stops at NUL or column 72
 ld d,14
 call #83f7             ; restore cursor just past the text
 ld e,#0f
 call #840d             ; same normal attribute as D205
 pop bc
.done:
 pop de
 jp #cdd8               ; existing optional A indicator
 ASSERT $<#ed00
 SAVEBIN "keys251.bin",keys251,$-keys251
