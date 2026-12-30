 DEVICE ZXSPECTRUM128
 ; Only the BaseConf MTC/FYM driver, loaded at 4000, is extended.
 ; The raw-page ledger remains the owner of the file, the two PT3
 ; data/core pairs and the optional TFE adapter. No physical page IDs.
 INCLUDE "abi239.inc"
 ORG #777d
start239:
 xor a
 ld (kind239),a
 ld (alco239),a
 jp m_parse

; Called for a TRCK/DATA commencing with 'T'. m_get8 cannot
; cross the unpadded DATA end. m_parse owns all IFF padding.
scan239:
 ld a,(m9_mask)
 bit 1,a
 jp nz,m_invalid
 call m_get8
 call m_get8
 cp 'F'
 jp nz,m_invalid
 call m_get8
 cp 'M'
 jp nz,m_invalid
 call m_get8
 cp 'D'
 jr z,.dump
 cp 'f'
 jr nz,.old
 ld a,2
 ld (kind239),a
.old:
 ld hl,m9_start
 ld de,m_cursor
 call m_copy3
 ld a,2
 jp #637b
.dump:
 ld b,3
.str:
 call m_get8
 or a
 jr nz,.str
 djnz .str
 ld hl,m_cursor
 ld de,first239
 call m_copy3
 ld hl,m_limit
 ld de,last239
 call m_copy3
 ld a,1
 ld (kind239),a
 ld hl,m9_mask
 set 1,(hl)
 ret

; Recognise a single PT3.7+ AlCo track only alongside TFC.
; Split the orders in private copies, the file pages are read only.
parts239:
 ld a,(m9_ptcount)
 cp 2
 jp z,.check
 ld a,(kind239)
 or a
 jp nz,m_unsupported
 call m9_map_tf
 ld a,(m9_ptpage)
 rst #28
 ld a,(#c062)
 cp 32
 jp z,.old
 or a
 jp z,m_invalid
 cp 86
 jp nc,m_invalid
 ld (alco239),a
 ld hl,#c000
 ld a,(hl)
 cp 'P'
 jp nz,m_invalid
 ld a,(#c00d)
 cp '7'
 jp c,m_invalid
 cp ':'
 jp nc,m_invalid
 ld a,(#c065)
 or a
 jp z,m_invalid
 ld l,a
 ld h,0
 ld de,202
 add hl,de
 ld de,(m9_ptsize)
 ex de,hl
 or a
 sbc hl,de
 jp c,m_invalid
 ld a,32
 ld (#c062),a
 call m9_alloc
 ld (m12_ptpage),a
 rst #20
 ld hl,#c000
 ld de,#8000
 ld bc,(m9_ptsize)
 ld (m12_ptsize),bc
 ldir
 ld a,(alco239)
 dec a
 ld c,a
 add a,a
 add a,c
 ld c,a
 ld a,(#8065)
 ld b,a
 ld hl,#80c9
.mirror:
 ld a,c
 sub (hl)
 jp c,m_invalid
 ld (hl),a
 inc hl
 djnz .mirror
 ld a,2
 ld (m9_ptcount),a
.check:
 ld a,(kind239)
 or a
 jr z,.old
 ld hl,(m9_ptsize)
 call checkSpace
 ld hl,(m12_ptsize)
 call checkSpace
.old:
 jp m9_prepare
checkSpace:
 ld de,#3ff9
 or a
 sbc hl,de
 ret c
 jp m_unsupported

; Compatibility path for PT3 files enabling a channel before the
; first sample command. Only the two new private players use it.
init239:
 call #8000
 ret nz
 ld a,(kind239)
 or a
 ret z
 ld de,(#8168)
 ld (#8af8),de
 ld (#8b15),de
 ld (#8b32),de
 ld hl,blank239
 ld bc,6
 ldir
 ld (#8168),de
 xor a
 ret
blank239: db 0,1,1,#90,0,0

prepare239:
 ld a,(kind239)
 or a
 jr nz,.special
 call m9_map_tf
 jp #652e
.special:
 dec a
 jp nz,loadE239
 call rewindD
 ld de,0
 ld (tf_time),de
.loop:
 call poll_now
 ld a,#ff
 ld (qcache),a
 call dumpTick
 ld hl,(tf_time)
 inc hl
 ld a,h
 or l
 jp z,m_unsupported
 ld (tf_time),hl
 ld a,(doneD)
 or a
 jr z,.loop
 jp #658a
length239:
 ld hl,(tf_time)
 ld a,(alco239)
 or a
 ret z
 ; Count the terminating TFC callback in the AlCo route (like FM).
 inc hl
 ld a,h
 or l
 jp z,m_unsupported
 ret
rewind239:
 ld a,(kind239)
 or a
 jp z,tf_init
 dec a
 ret nz
rewindD:
 ld hl,first239
 ld de,m_cursor
 call m_copy3
 ld hl,last239
 ld de,m_limit
 call m_copy3
 xor a
 ld (doneD),a
 ld hl,0
 ld (delayD),hl
 ret

; Called by m12_compile once per tick, first frame is primed.
mixed239:
 ld a,(kind239)
 or a
 jr nz,.test
 call m9_map_tf
 call tf_tick
 jr .done
.test:
 dec a
 jr nz,.engine
 ld a,#ff
 ld (qcache),a
 call dumpTick
 jr .done
.engine:
 ld a,(bankE)
 rst #20
 call #a4d8
 call #a724
 ld a,(#a09c)
 or a
 ret nz
.done:
 jp #6975

; The 24-bit cursor uses only the original read-only pages. Scan
; the entire command stream before sound, including the 210-event
; bound of the standard MTC queue. TFD FE,n occupies n+3 ticks.
dumpTick:
 ld a,(doneD)
 or a
 ret nz
 ld hl,(delayD)
 ld a,h
 or l
 jr z,.begin
 dec hl
 ld (delayD),hl
 ret
.begin:
 xor a
 ld (tf_channel),a
 ld (countD),a
.next:
 call getD
 cp #ff
 ret z
 cp #fe
 jr z,.delay
 cp #fd
 jr z,.second
 cp #fc
 jr z,.beginFirst
 cp #fb
 jr z,.end
 cp #fa
 jr z,.next
 ld d,a
 call getD
 ld e,a
 ld hl,countD
 inc (hl)
 ld a,(hl)
 cp 211
 jp nc,tf_bad
 ld a,(m12_collect)
 or a
 jr z,.next
 ld a,d
 call m12_collect_fm
 jr .next
.beginFirst:
 xor a
 jr .select
.second:
 ld a,3
.select:
 ld (tf_channel),a
 jr .next
.delay:
 call getD
 ld l,a
 ld h,0
 inc hl
 inc hl
 ld (delayD),hl
 ret
.end:
 ld a,1
 ld (doneD),a
 ret
getD:
 push de
 call m_at_end
 pop de
 jp z,tf_bad
 jp m_get8
first239: ds 3
last239: ds 3
doneD: db 0
countD: db 0
delayD: dw 0
kind239: db 0
alco239: db 0

; Duplicate ONLY the BaseConf banked TFE core. Never call another
; slot's resident loader or allocate from its private page list.
loadE239:
 call m9_map_tf
 ld hl,#8000
 ld de,sigE
 ld b,8
.magic:
 ld a,(de)
 cp (hl)
 jp nz,m9_invalid
 inc de
 inc hl
 djnz .magic
 call m9_alloc
 ld (bankE),a
 rst #20
 ld de,fileE
 ld c,#43
 call #0e24
 or a
 jp nz,noE
 ld a,b
 ld (filehandle),a
 ld c,#da
 call 5
 or a
 jp nz,noE
 ld a,d
 or e
 jp nz,noE
 ld de,#4000
 or a
 sbc hl,de
 jp nz,noE
 ld a,(filehandle)
 ld b,a
 ld de,#8000
 ld hl,#4000
 ld c,#48
 call 5
 or a
 jp nz,noE
 ld de,#4000
 or a
 sbc hl,de
 jp nz,noE
 call closefile
 ld hl,#8000
 ld de,0
.sum:
 ld a,(hl)
 add a,e
 ld e,a
 jr nc,.ok
 inc d
.ok:
 inc hl
 bit 6,h
 jr z,.sum
checkE:
 ld hl,0
 or a
 sbc hl,de
 jp nz,noE
 ; The engine maps the source at 4000 temporarily. Keep SP in
 ; the caller's resident low page, per NedoOS TFE bank ABI.
 ld (keepSP),sp
 ld sp,(#4b9a)
 ld hl,0
 call #a200
 jr z,.loaded
 ld sp,(keepSP)
 ld a,(#bd04)
 cp 13
 jp z,cancel239
 cp 11
 ld hl,m_memory_error
 jp z,fail
 jp m9_invalid
.loaded:
 ld a,1
 ld (ownedE),a
 ; Duration calls the banked progress service too. Stay on the low stack.
 call #a800
 ld sp,(keepSP)
 ld hl,(timeE+2)
 ld a,h
 or l
 jp nz,m_unsupported
 ld a,(timeE+4)
 or a
 jp z,m9_invalid
 ld hl,(timeE)
 ld (tf_time),hl
 jp #658a
free239:
 ld a,(ownedE)
 or a
 jr z,.end
 xor a
 ld (ownedE),a
 ld a,(bankE)
 rst #20
 call #a46b
.end:
 jp #754d
cancel239:
 jp cancel
noE:
 ld hl,msgE
 jp fail
msgE: db 'Missing or incompatible /bin/gp/gpmtfe.bin',0
fileE: db '/bin/gp/gpmtfe.bin',0
sigE: db 'TFMfmtV2'
bankE: db 0
ownedE: db 0
keepSP: dw 0
ui239:
 ld a,(kind239)
 add a,'C'
 ld (m12_format+16),a
 ld (info239+12),a
 ld hl,m12_ui
 ret
info239: db "Info: MTC TFC | 12 ch/2 YM2203 | Tick:50 Hz | PSG:1.75 MHz",0
end239:
 ASSERT $<=#7da0
 SAVEBIN "extra239.bin",#777d,$-#777d
 ; Adapter runs inside the existing TFE bank. The source bank
 ; belongs to MTC and is NOT in the TFE cache owner array.
 ORG #ad80
source239:
 ld a,(m9_tfpage)
 ld (#9e41),a
 ld hl,(m9_tfsize)
 ld (#9da2),hl
 jp #a2e0
; SDCC call(1) A=channel,L=register, stack byte=value.
; Use bounded ordered MTC events, including repeated writes.
write239:
 ld (tf_channel),a
 ld a,l
 ld hl,2
 add hl,sp
 ld e,(hl)
 call m12_collect_fm
 pop hl
 inc sp
 jp (hl)
timeE: ds 5
 ASSERT $<#b000
 SAVEBIN "bank239.bin",#ad80,$-#ad80
