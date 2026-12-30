# Execute after all RC1 input hashes and RC2 module checks.
# Only slot 13's two-byte helper checksum and the private helper are changed.
assert __debug__ and 265<=stage<=276 and sizes[13]==16550
assert off258==sum(sizes[:13])
assert h(a258)=='77d1edf40e1234fa3027a5a63cbfb2aa7ba70de5c147c5b0ccb754f8bcd62ec9'
assert a258==pl[off258:off258+sizes[13]]
assert h(fast263)=='637f350f8c28a69dad61ce2cbb293a9167a95d391590452094e0accca4b33fe7'
assert (bin/'gp/gpay249.bin').read_bytes()==fast263 and len(fast263)==0x2fd7
assert h(prefix263)=='ee096bd080da203f2949065bf42cf5d333104b968d320e69316a6c811a48f520'
io265d=install('digital265',['digitalLoops265.inc','digitalAux265.inc','quiet263.inc'])
prefix265d=(O/'digital265.bin').read_bytes()
assert h(prefix265d)=='016df1c6153b57b319d77b803d2428a67b32c18db1662a0445ec3d9961a3e4ca'
assert len(prefix265d)==len(prefix263)==0x2764
assert prefix265d[:0x30d]==prefix263[:0x30d] and prefix265d[0x379:0x131a]==prefix263[0x379:0x131a]
assert io265d['auxBoost263']==0x9824 and [u for u in range(0x1824,len(prefix263)) if prefix265d[u]!=prefix263[u]]==[0x186d,0x1876]
assert prefix265d.count(sig262)==1 and prefix265d.index(sig262)==prefix263.index(sig262)
for field265d in ('gate258','return258','test258','drop258','guestBit258','setThan','srcThan','thanPush','thanDec','thanGroup263','thanLimit','setBoost','boostStart','readDE263','row263','scatter263','auxBoost263','auxEnd263','end258'):
 assert io265d[field265d]==io263[field265d],field265d
assert io265d['lineFire265']==0x830d and io265d['srcHi265']+io265d['endHi265']-io265d['hi265']<=0x8380
assert io265d['readDE263']==0x6609 and io265d['hi265']==io265d['row263'] and io265d['endHi265']<=0x67c0
assert io265d['auxEnd263']<=0x67f8 and io265d['boostEnd']<=io265d['guestBit258']==0x6c6f
assert io265d['end258']==ix263['test262']==0xa764 and ix263['end262']==0xafd7
helper265d=bytearray(prefix265d)+fast263[len(prefix265d):]
patch(helper265d,prefix265d.index(sig262)+1,word(io265d['test258']),word(ix263['test262']),0)
assert len(helper265d)==len(fast263) and h(helper265d)=='8dd089f4b7d3484071da6e73b9e1e424df1cc159c68ad839671d1f156d0625ff'
assert helper265d[0x1877:]==fast263[0x1877:]
patch(a258,0x77e4,word((-sum(fast263))&65535),word((-sum(helper265d))&65535))
assert h(a258)=='c2e87fdb51369461395c2ea93b7476ef1b367edf1437ed1b361f80b8fcd1809a'
(bin/'gp/gpay249.bin').write_bytes(helper265d)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay265.'+k:v for k,v in io265d.items() if k.endswith('265') or k in ('auxEnd263','boostEnd','end258','guestBit258','thanLimit','row263')})

# Keep the two auxiliary jumps tied to their assembled target symbols.
for pos265,op265,key265 in [(0x186d,0xc3,'boostLowDE'),(0x1876,0xc2,'screen259')]:
 for buf265,sym265 in ((prefix263,io263),(prefix265d,io265d)):
  assert buf265[pos265-1:pos265+2]==bytes([op265])+word(sym265[key265])
