# Each signed input contributes 0..127, centred at 64.  No pair
# overflows an unsigned DAC even at maximum gain with correlated PCM.
def amplitude12(v,x):
    x=x if x<128 else x-256
    return min(127,64+(v*x+15)//30)
lut=bytes(amplitude12(v,x) for v in range(16) for x in range(256))
vol=bytes((max(1,(v*15+31)//63) if v else 0) for v in range(64))
assert min(lut)==0 and max(lut)==127 and lut[:256]==bytes([64])*256
(out/'lut12.bin').write_bytes(lut)
(out/'vol12.bin').write_bytes(vol)
(out/'neo12.bin').write_bytes(bytes((2*v+1)//3 for v in range(64)))
# Unroll just the pair of 64-sample kernels. The first writes the
# immediate operand of ADD A,n in the second, within local GS RAM.
for i12 in (0,1):
    kernel=[]
    for j in range(64):
        kernel+=["    ex af,af'",'    ld c,(hl)','    ld a,(bc)']
        if not i12:
            kernel.append(f'    ld (mix12_{j}+1),a')
        else:
            kernel+=[f'mix12_{j}:','    add a,0',f'    ld (ix+{j}),a']
        kernel+=["    ex af,af'",'    add a,iyh','    adc hl,de']
    (out/f'mix12_{i12}.inc').write_text('\n'.join(kernel)+'\n',encoding='ascii')
# A pair of lookup pages per MOD voice. The right gain occupies
# the high nibble, so no change to the 40-byte GS command.
levels = bytearray()
for pan in range(16):
    for vol in range(16):
        lo,hi = ((vol+1)//2,)*2 if pan in (7,8) else ((vol*(15-pan)+7)//15,(vol*pan+7)//15)
        levels.append(lo | hi<<4)
(out/'panlaw.bin').write_bytes(levels)
def panlevel(v,sample):
    signed=sample if sample<128 else sample-256
    return min(63,32+(signed*v+30)//60)
panlut=bytes(panlevel(v,i) for v in range(16) for i in range(256))
assert min(panlut)==0 and max(panlut)==63 and panlut[:256]==bytes([32])*256
(out/'panlut.bin').write_bytes(panlut)
for last in (0,1):
    kernel=[]
    for j in range(32):
        kernel+=["    ex af,af'",'    ld a,(hl)','    ld c,a','    exx','    ld c,a']
        for side in (0,1):
            if side:kernel+=['    ld a,(bc)','    exx']
            else:kernel+=['    ld a,(bc)']
            kernel+=['    add a,(hl)']
            if last:
                kernel+=['    ld (de),a','    ld (hl),0']
                kernel+=['    dec d','    dec d','    inc e'] if side else ['    inc d','    inc d']
            else:
                kernel+=['    ld (hl),a']
            kernel+=['    inc l','    exx']
        kernel+=["    ex af,af'",'    add a,iyh','    adc hl,de']
    (out/f'stereo12_{last}.inc').write_text('\n'.join(kernel)+'\n',encoding='ascii')
