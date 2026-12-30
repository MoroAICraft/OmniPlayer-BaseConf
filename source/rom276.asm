 ; BaseConf/NedoOS, MIDI only. This tail exists only during startup.
 ; The standard Copyright probe has already read 9 bytes at 001200.
 ; Preserve the answer for every other driver, including the independent
 ; RAM probe at 200000. Do not select any new sound interface or page.
 DEVICE ZXSPECTRUM128
 ORG #adcb
bank276:
 xor a
 ld (empty276),a             ; every port attempt starts clean
 ld a,(#9017)                ; original LD A,(romprobe) at 8F7B
 or a
 ret nz                      ; matched Copyright
 ld a,(#9018)
 or a
 ret z                       ; no SRAM either, not a proven wave device
 push hl
 ld hl,(#0fe8)
 ld a,h
 or l
 jr z,possible276
 ld a,(hl)
 cp '0'
 jr z,possible276
 cp '1'
 jr nz,standard276           ; no extra reads for explicit UART
possible276:
 ; The first 3 bytes were reused by the SRAM proof. One remaining
 ; byte also binds the new reads to the ORIGINAL signature attempt.
 ld a,(#35d1)
 or a
 jr z,fill276
 cp #ff
 jr nz,standard276
fill276:
 ld (pad276),a
 push de
 push bc
 push ix
 call sample276
 call z,sample276            ; require two consistent passes
 jr nz,finish276
 ld a,1
 ld (empty276),a
finish276:
 ; Match the post-probe address after the existing single SRAM access.
 ; Only read, never rewrite the saved byte. Native reader ends in R2=10h.
 ld d,#20
 ld hl,0
 ld bc,1
 ld ix,scratch276
 call #8fd0
 pop ix
 pop bc
 pop de
standard276:
 pop hl
 ld a,(#9017)
 ret

 ; Same six ROM windows as TS-20n, via the native BaseConf reader.
 ; The address machine is 22-bit. Never read past the 2 MiB boundary.
sample276:
 ld hl,regions276
.next:
 ld a,(hl)
 or a
 ret z
 ld c,a
 ld b,0
 inc hl
 ld d,(hl)
 inc hl
 ld e,(hl)
 inc hl
 ld a,(hl)
 inc hl
 push hl
 ld h,e
 ld l,a
 ld ix,scratch276
 push bc
 call #8fd0
 pop bc
 ld b,c
 ld hl,scratch276
 ld a,(pad276)
.check:
 cp (hl)
 jr nz,.mismatch
 inc hl
 djnz .check
 pop hl
 jr .next
.mismatch:
 pop hl
 ret
regions276:
 db 12,0,0,0, 15,0,#12,0, 4,8,0,0
 db 4,#10,0,0, 4,#18,0,0, 2,#1f,#ff,#fe, 0
empty276: db 0
pad276: db 0
scratch276: ds 15,0

 ; 3E53 contains the *resolved* MIDI choice. AB80 retains the actual
 ; preference. Only override Auto and OPL4 when the wave interface was
 ; proven (not FM-only). Never write this internal code to the INI.
choose276:
 push af
 ld a,(#ab80)
 cp '0'
 jr z,check276
 cp '1'
 jr nz,keep276
check276:
 ld a,(#0ff2)
 cp 2
 jr nz,keep276
 ld a,(#9015)
 or a
 jr z,keep276
 ld a,(empty276)
 or a
 jr z,keep276
 pop af
 ld a,'8'
 ld (#3e53),a
 ret
keep276:
 pop af
 ld (#3e53),a
 ret

 ; No "using fallback" startup text for an unavailable bank.
announce276:
 ld a,(#3e53)
 cp '8'
 ret nz
 ld a,'1'
 ret
endBoot276:
 ASSERT endBoot276<#b000
 SAVEBIN "probe276.bin",bank276,endBoot276-bank276

 ; OPL4 MIDI slot 3. Replace only the old, unreferenced memory transfer
 ; helpers, including their private address setter.
 ORG #41e0
device276:
 ld a,(de)
 and #fe                     ; only '8' and '9' use the no-output path
 cp '8'
 ret
message276:
 push af
 ld hl,#6b01
 ld a,(#3e53)
 cp '8'
 jr nz,return276
 ld hl,romText276
return276:
 pop af
 ret
romText276:
 db "MIDI on MoonSound OPL4 needs the YRW801-M ROM.",10
 db "Check the instrument bank (yrw801.rom).",0
endText276:
 ASSERT endText276<=#424d
 SAVEBIN "message276.bin",device276,endText276-device276
