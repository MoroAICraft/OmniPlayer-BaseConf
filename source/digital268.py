# Apply to the verified BaseConf 265 digital helper after the 267 patches.
# This stage only replaces the Booster path and its local loader in slot 13.
assert __debug__ and stage>=268 and off258==sum(sizes[:13]) and sizes[13]==16550
assert h(a258)=='c2e87fdb51369461395c2ea93b7476ef1b367edf1437ed1b361f80b8fcd1809a'
assert a258==pl[off258:off258+sizes[13]]
assert h(helper265d)=='8dd089f4b7d3484071da6e73b9e1e424df1cc159c68ad839671d1f156d0625ff'
assert (bin/'gp/gpay249.bin').read_bytes()==helper265d
assert h(prefix265d)=='016df1c6153b57b319d77b803d2428a67b32c18db1662a0445ec3d9961a3e4ca'
io268d=install('digital268',['digitalLoops268.inc','digitalAux265.inc','quiet263.inc'])
prefix268d=(O/'digital268.bin').read_bytes()
assert h(prefix268d)=='6fa8e3476633d0ee3fcf3e1331e3dba2a8c18a99079f81d11377044a47a4d8cc'
assert len(prefix268d)==len(prefix265d)==0x2764
assert prefix268d[:0x321]==prefix265d[:0x321]
assert prefix268d[0x380:0x131a]==prefix265d[0x380:0x131a]
assert [k for k in range(0x1824,len(prefix268d)) if prefix268d[k]!=prefix265d[k]]==[0x186d,0x1876]
# Only two jump operands in the original auxiliary area move.
for pos268,op268,key268 in [(0x186d,0xc3,'boostLowDE'),(0x1876,0xc2,'screen259')]:
 for buf268,sym268 in ((prefix265d,io265d),(prefix268d,io268d)):
  assert buf268[pos268-1:pos268+2]==bytes([op268])+word(sym268[key268])
for label268 in ('gate258','return258','drop258','test258','end258','setThan','srcThan','thanLimit','setBoost','boostStart','readDE263','row263','scatter263','guestBit258','auxBoost263','auxEnd263'):
 assert io268d[label268]==io265d[label268],label268
assert io268d['srcHi265']+io268d['endHi265']-io268d['hi265']==0x8380
assert io268d['hi265']==io268d['row263']==0x6654 and io268d['endHi265']==0x668f
assert io268d['auxEnd263']==0x67f8 and io268d['boostEnd']==0x6c67<io268d['guestBit258']==0x6c6f
assert io268d['end258']==ix263['test262']==0xa764 and ix263['end262']==0xafd7
for label268 in ('bHiff2','bLowff2'):
 pos268=io268d['srcBoost']-0x8000+io268d[label268]-0x6800
 assert prefix268d[pos268:pos268+3]==bytes.fromhex('32f354')
assert prefix268d.count(sig262)==1 and prefix268d.index(sig262)==prefix265d.index(sig262)
helper268d=bytearray(prefix268d)+helper265d[len(prefix268d):]
patch(helper268d,prefix268d.index(sig262)+1,word(io268d['test258']),word(ix263['test262']),0)
assert len(helper268d)==len(helper265d)==0x2fd7 and h(helper268d)=='583c80c514ca899fb983a6156116b53d1e49fba1bbe77776ed5676978e65f668'
assert helper268d[0x1877:]==helper265d[0x1877:]
patch(a258,0x77e4,word((-sum(helper265d))&65535),word((-sum(helper268d))&65535))
assert h(a258)=='22c8dbf5cba78041e35076b6c15a4100d5a08f138a1f732a1503eca55f56712f'
(bin/'gp/gpay249.bin').write_bytes(helper268d)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay268.'+k:v for k,v in io268d.items() if k in ('hi265','endHi265','boostStart','boostLoop','boostLowLoop','bHiff2','bLowff2','boostDone','restore265','auxEnd263','boostEnd','end258','guestBit258')})
