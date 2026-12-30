# Slot 0. Keep size and all other slots pinned to the checked 230 layout.
assert len(moon)==31043 and sy['residentEnd']==0x7fe3
(O/'bcabi.inc').write_text(''.join(f'{k} equ {sy[k]}\n'for k in ('ram7','ramlimit7','select12d')))
exec((S/'adapter231.py').read_text())
s=asm(O,'s3mbank')
def c231(a,old,label,op=0xcd):
 hook(moon,a,old,s[label],op)
assert h(moon)=='7e5f1f6bfa82ea1bdc4efe6df358722a81954273ac40591cee98226c6fcc378e'
periodData=bytes(moon[0x4f6d:0x6f6d])
assert len(periodData)==8192
# Lossless two-run representation per group. No dependency on monotonic
# pitches, octave arithmetic or rounding. Rebuild and compare every pair.
hi=periodData[::2]; low=periodData[1::2]
cuts=bytearray();lhs=bytearray();rhs=bytearray()
for n in range(0,4096,16):
 part=hi[n:n+16]
 cut=next((i for i in range(16) if part[i]!=part[0]),16)
 assert part==part[:1]*cut+part[-1:]*(16-cut)
 cuts.append(cut);lhs.append(part[0]);rhs.append(part[-1])
for k in range(4096):
 j=k//16
 assert bytes([(lhs if k%16<cuts[j] else rhs)[j],low[k]])==periodData[k*2:k*2+2]
supp=(O/'supplement.bin').read_bytes()
assert s['period231']==0xf300 and s['layout14']>=0xbc00
patch(moon,0x8f6d,periodData,bytes(low+cuts+lhs+rhs)+supp.ljust(0xd00,b'\0'))
for addr in (0x4f37,0x5d62):c231(addr,'56236e','period231')
# Preserve extension check and store the kind before the period bank swap.
assert moon[0x2435:0x2449].hex()=='af322169cd60413e01ca42643c32ea67ed5b8b63'
route=bytes.fromhex('cd60413e0128013c32ea673a5941efcd')+word(s['route231'])+bytes(2)
patch(moon,0x6435,moon[0x2435:0x2449],route)
# Tail entry is essential. On failed writable-RAM probe, ram7 drops
# one return address and exits via the common page-release routine.
c231(0x52b1,'3a0644','early231',0xc3)
patch(moon,0x52e0,bytes([0xcd])+word(sy['ram7']),bytes(3))
for addr,oldbytes,label,op in [
 (0x65d5,'cad567','checkOrders14',0xca),
 (0x6973,'af321c','prepare14',0xcd),
 (0x6b0b,'3a20c0','fit14',0xcd),
 (0x6b3a,'caaa6b','short14',0xca),
 (0x6ad3,'79fe19','count14',0xc3),
 (0x57e6,'dd7e01','guardIns14',0xc3),
 (0x69e7,'cab96b','emptyGap14',0xca),
 (0x5b99,'6faf29','pattern14',0xc3),
 (0x5bbe,'3afc6f','seek14',0xc3),
 (0x5c2d,'2a6c43','step14',0xc3)]: c231(addr,oldbytes,label,op)
patch(moon,0x6976,'6d',bytes(1))
# New order is constructed in the scanner only. Keep the original table
# addresses, so no header copy or instrument pointer can be displaced.
c231(0x6732,'c24e67','missing231',0xc2)
c231(0x41d8,'cd4c61','info231')
# controls_basic is an exact suffix of controls_pause. Reuse its first
# copy (46 bytes), leaving all scratch arrays including loop starts intact.
assert ui[0x1476:0x14a4]==ui[0x14b2:0x14e0] and ui.count(word(0x9476))==1
patch(ui,0x9432,'217694',bytes.fromhex('21b294'),0x8000)
sm=install('time231')
hook(ui,0x99f0,'3a31c0',sm['previewClock'],start=0x8000)
plug(ui,sm['previewClock'],'view231',0x8000)
assert ui[0x1b53:0x1b67]==bytes.fromhex('c355a21100c019222a9edd2102c03a369e323f9e')
patch(ui,0x9af2,'eb110000',bytes.fromhex('c3569b00'),0x8000)
patch(ui,0x9b56,ui[0x1b56:0x1b67],bytes.fromhex('eb7cb5200632389ec3ae9c110000c3f69a'),0x8000)
sy.update(s);sy.update(sm)
