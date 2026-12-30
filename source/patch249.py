# Slot 13 only. Reuse 84 bytes of startup, never the ED/CB tables,
# TurboSound code, the 7800 page ledger, or any running GP workspace.
offset249=sum(sizes[:13])
slot=pl[offset249:offset249+sizes[13]]
assert h(slot)=='c93e5b815386c05e49f5e37bb85fff3ce668f50ebb1394832826cf4e3cef26fe'
assert ar['init']==0x5408 and ar['index']==0x549b
assert slot[0x403e:0x4041].hex()=='c3dd77' and len(slot)==0x4058
assert slot.count(bytes.fromhex('cd0062'))==slot.count(bytes.fromhex('c3dd77'))==1
def crc249(n):
 for _ in range(8):n=(n>>1)^(0xedb88320 if n&1 else 0)
 return n
(O/'crc249.dat').write_bytes(bytes((crc249(i)>>k)&255 for k in (0,8,16,24)for i in range(256)))
xs=install('dep249')
overlay=(O/'gpay249.bin').read_bytes()
assert len(overlay)==0x800 and xs['code249']>=xs['end249']
(bin/'gp/gpay249.bin').write_bytes(overlay)
(O/'defs249.inc').write_text('bytes249 equ %s\nsum249 equ %s\n'%(len(overlay),sum(overlay)&65535))
with (O/'defs249.inc').open('a')as inc:
 for k in ('base','selected','other','shadow','channels','count','sig','compare'):
  inc.write(f'{k} equ {ar[k]}\n')
ys=install('ay249')
# Exactly the bootstrap that the old 803E tail entered. All relative
# branches remain internal to the second block. The board patch at 62C9
# is still done by the very same 7FF7 trampoline.
bootstrap=slot[0x37dd:0x37fa]+slot[0x2200:0x2231]
assert bootstrap[18:21]==bytes.fromhex('cd0062')
bootstrap[19:21]=word(0x8058+29)
patch(slot,0x803e,'c3dd77',b'\xc3'+word(0x8058))
patch(slot,0x40c3,'cd0854',bytes.fromhex('22a353'))
hook(slot,0x40e7,'cd3242',ys['init'])
for a,n in [(ar['init'],'init249'),(0x6200,'alloc249'),(0x77dd,'verify249')]:plug(slot,a,n)
for a,n,prev,size in [(0x58f6,'add249',0xc9,10),(0x5df6,'again249',0xc9,10),(0x74f7,'ready249',0xe9,8)]:
 assert slot[a-0x4001:a-0x4000+size]==bytes([prev])+bytes(size)
 plug(slot,a,n)
assert ys['init']==ar['init'] and ys['sig']==ar['sig']
assert slot[0x147a:0x1500]==pl[offset249+0x147a:offset249+0x1500]
assert slot[0x3800:0x4000]==pl[offset249+0x3800:offset249+0x4000]
slot+=bootstrap
assert len(slot)<=0x4100
pl[offset249:offset249+sizes[13]]=slot
sizes[13]=len(slot)
assert len(pl)==364884+78 and len(pl)//16384==364884//16384
sy.update({'fast.'+k:v for k,v in {**xs,**ys}.items()})
