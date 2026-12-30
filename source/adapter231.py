from pathlib import Path
src=(S/'s3m14_origin.asm').read_text(encoding="utf-8")
def part(a,b):
 return src[src.index(a):src.index(b,src.index(a))].rstrip()+'\n'
def rep(a,b):
 global code
 assert a in code,a
 code=code.replace(a,b)
code=(S/'bank231.inc').read_text()
code+=part("prepare14:","    assert $ <= #7c00")
rep("    call mapOrders14","    call orders14")
rep("jp z,no_order13","jp z,#67d5")
rep("rt_files5+5","#67f0")
rep("    ld a,(preview14)\n    or a\n    jp z,#67d5\n    jp #65d8","""    ; The prefix validator has checked the table length, SCRM, all
    ; counts and tempo. Accept ONLY the two FF bytes as a preview.
    ld a,(#c020)
    cp 2
    jp nz,#67d5
    ld a,(#c060)
    ld de,#c061
    ex de,hl
    and (hl)
    ex de,hl
    inc a
    jp nz,#67d5
    inc a
    ld (preview14),a
    jp #65d8""")
rep("    ld a,(rt_pg2)\n    push af\n    ld a,#0a\n    call rt_map2\n    call layout14\n    pop af\n    call rt_map2","""    ; The header stays mapped into C000; the indexed period page
    ; holds the one-shot layout code in its tail at BC00.
    ld a,(#4159)
    rst #20
    call layout14
    ld a,(#441a)
    rst #20""")
rep("    ld de,info14\n    ld bc,24\n    ldir","    ld a,l\n    ld (labelMode),a")
code+="""
    assert $ <= #4a00
    ds #4a00-$,0
owners14: ds 48,0
ages14: ds 24,0
preview14: db 0
labelMode: db 0
wideLabel14 equ 1
patternLabel14 equ 2
fitLabel14 equ 3
empty14: ds 80,0
    assert $ <= #4b00
    ds #4b00-$,0
"""
code+=part('used14:','fitLabel14:')
code+=part('orders14:','    ld a,(prefs6+6)')+part('    ld a,(#c024)\n    cp 3','; Detect legacy writers')
code+="""
missing231:
    pop bc
    pop hl
    ld hl,missingMsg231
    jp #67e4
missingMsg231: db "S3M sample data past end of file.",0
info231:
    ld a,(labelMode)
    or a
    jp z,#614c
    ld hl,wideMsg231
    dec a
    jr z,.write
    ld hl,patternsMsg231
    dec a
    jr z,.write
    ld hl,fitMsg231
.write:
    ld (#6262),hl
    jp #614c
wideMsg231: db "Format: S3M | 24 voices",0
patternsMsg231: db "Format: S3M | Patterns",0
fitMsg231: db "Format: S3M | Fit 2:1",0
    assert $ <= #4e00
    ds #4e00-$,0
    ent
    assert $ == #fc00
    disp #bc00
"""
code+=src[src.index('; Detect legacy writers'):]
rep('rt_files5+5','#67f0')
rep('rt_files5+3','#67ee')
code+="""
    ent
    SAVEBIN "supplement.bin",#f300,#c00
"""
(O/'s3mbank.asm').write_text(code)
