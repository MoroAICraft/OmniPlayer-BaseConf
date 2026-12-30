# Source-specific, length-preserving changes in the 259 slot only.
assert h(a258)=='e0fb05e0a77041f7156a6881fc620ef9676aa669bf501225b96e56d458c68ae6'
assert h(a258[0x2fb4:0x3008])=='147c9b33b3d7b6769a4da0814a5684efef3f4ed9dc32ad735a8931932487cf9f'
for pos,x in [(0x401c,'c3ae74'),(0x41c0,'cd9841cdd177c3b95d'),(0x54f9,'cd3242c30c70'),(0x7062,'2a1b78cdf954'),(0x6135,'e52afb0f6f7cfe0a7de1cad17fed79c9'),(0x7008,'af328c70e5'),(0x6f85,'7be680b22011')]:
 expect258(pos,x)
# Only consumers of the compiler's signed/modulo wrappers. MM:SS
# always uses non-negative arguments. Same 6F85 divider returns both
# quotient (DE) and remainder (HL); use L for the remainder directly.
u260=install('release260')
for p in range(0x6fb4,0x7008):
 for op in [0xcd,0xc3,0xda,0xd2,0xca,0xc2,0x21,0x11,1]:
  seq=bytes([op])+word(p)
  assert seq not in a258[0x3008:]
  if seq in a258[:0x2fb4]:assert op==0xcd and p in (0x6fc9,0x6fd8,0x6fbc)
patch(a258,0x6ed7,'cdc96f4b',bytes.fromhex('cd856f4d'))
patch(a258,0x6f15,'cdc96fc17b',bytes.fromhex('cd856fc17d'))
patch(a258,0x6f2c,'cdd86fc17b',bytes.fromhex('cd856fc17b'))
patch(a258,0x6f3b,'cdbc6f7b',bytes.fromhex('cd856f7d'))
expect258(0x6f5e,'213f78362d213e78362d213c78362d213b78362dddf9dde1c9')
plug(a258,0x6f5e,'unknown260')
plug(a258,0x6fb4,'release260')
hook(a258,0x41c0,'cd9841',u260['stop260'])
hook(a258,0x54f9,'cd3242',u260['switch260'])
assert u260['end260']<=0x7008 and len(a258)==sizes[13]
pl[off258:off258+sizes[13]]=a258
sy.update(u260)

# Rebuild from the complete, verified 259 artifact. Refuse a different
# dispatch, restore trampoline or assembler layout. No new pages.
expect258(0x725e,'c3594c')
expect258(0x569b,'f5c5d5e557c30045')
expect258(0x44c0,'7ce6c0feff2005')
io260=install('fast260',['loops260.inc'])
fast260=(O/'fast260.bin').read_bytes()
for n in ('gate258','return258','guestBit258','wait6','waitFlag','waitK','waitEnd','boxEnd259'):
 assert io260[n]==io258[n],n
assert io260['sendEnd260']<=io260['wait6'] and io260['av_limit258']<=0x6c6f
assert io260['end258']==0x8000+len(fast260)<=0xaf89
assert fast260[:0x285]==fast258[:0x285] and fast260[0x380:0x800]==fast258[0x380:0x800]
for p in (0x621b,0x6229):patch(a258,p,word(len(fast258)),word(len(fast260)))
patch(a258,0x77e4,word((-sum(fast258))&65535),word((-sum(fast260))&65535))
(bin/'gp/gpay249.bin').write_bytes(fast260)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay260.'+k:v for k,v in io260.items() if k.endswith('260')})

# Lock measured slot/overlay pair. A subsequent change must be audited.
assert h(fast260)=='3d5908f154d42f92f8d98cd8cf0e49c903f36fcdf1274db149dd8301579dc082'
assert h(a258)=='1d56a81966120a79ed9f6c2423b8fadc6cc237cd8c0fe5aaff6f17e4825e9301'
