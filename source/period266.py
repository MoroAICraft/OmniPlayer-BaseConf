# RC2 baseline, before any other changes to slot 12.
assert __debug__ and 266<=stage<=276 and sizes[12]==16269
at266p=sum(sizes[:12])
assert at266p>0
vg266p=bytearray(pl[at266p:at266p+sizes[12]])
assert h(vg266p)=='ae61dc2d2490bda54f4f78ee8fc26266a4ae1a3aa829a7c498916d70d76ada29'
assert vg266p[0x2c51:0x2c59]==bytes.fromhex('2a2275257cb52842')
for ref266p in (0x6c6d,0x6c83,0x6c95):
 assert vg266p[ref266p-0x4001:ref266p-0x3ffe]==bytes.fromhex('cd4a5d')
assert vg266p[0x3664:0x366a]==bytes.fromhex('dd7eff07e601')
assert vg266p[0x1d63:0x1d67]==bytes.fromhex('4f7dc680')
asm266p=install('period266')
assert asm266p['divPeriod']==0x682a and asm266p['divEnd']<=0x685a
assert asm266p['extended']==0x6ce5 and asm266p['mulEnd']<=0x6d37
assert asm266p['initPeriod']==0x6984
for ptr266p,file266p,n266p in ((0x682a,'div266',47),(0x6984,'init266',22),(0x6ce5,'mul266',82)):
 block266p=(O/(file266p+'.bin')).read_bytes()
 assert len(block266p)==n266p
 pre266p=bytes.fromhex('d1e1ebd5e5d5e51100f021b31acd4a76f1f1cd414a00') if ptr266p==0x6984 else bytes(n266p)
 patch(vg266p,ptr266p,pre266p,block266p)
assert h(vg266p)=='c0106f48a2364c0ec4888ea0ce3f2f753a7b5db87d760d574fb2695345841437'
pl[at266p:at266p+sizes[12]]=vg266p
sy.update({'vtx266.'+k:v for k,v in asm266p.items()})
