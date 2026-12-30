# BaseConf slot 5. All locations are relative to the verified NedoOS image.
off253=sum(sizes[:5])
vg253=pl[off253:off253+sizes[5]]
assert off253==0x18ddd and len(vg253)==16703
assert h(vg253)=='2f91b096607472ce8339f5a8a610ce9540f0331aef5e72242f7c6c86b7b469b9'
assert h(ui)=='45dce03267eb2d0ac8eee105ca334734f08a3e29f37ce8476d12e74ae9608640'
assert vg253[0xe5:0xf0].hex()=='7bd1fe7a282ecd2144282f' and vg253[0x119:0x125].hex()=='cd1256c23240cdf775c23240'
assert vg253[0x400:0x417].hex()=='0e43cd0500f578320d44f1c906000e48cd0500cd0f76c9'
assert vg253[0x3f31:0x3f34]==bytes.fromhex('221551')
assert ui[0x1451:0x1454].hex()=='21a494' and ui[0x14a4:0x14e0]==b'P=Pause/Play  Left/Up=Prev  Right/Down/Space=Next  Esc=Stop\0'
assert ui[0x3005:0x300a].hex()=='fe11ca8fb5'
x253=install('vgm253')
assert x253['opened253']==0x5617
patch(vg253,0x742a,'e37e',word(0x94b2))
for addr,name,oldbytes in [
 (0x40eb,'enter253','cd2144282fcd584ccd32402a14407db4c03ae4463df8219f432214403df821b8432214403df82100002214403dc9'),
 (0x4421,'raw253','cd0044b73e0132e446c0cdfb55'),
 (0x5612,'seek253','cd0044b7c03a0d44470edacd0500cd127fb7ed4230011b3a0d44470e4acd050011e545210400cd0c443a0d4447210000545d0e4acd05002ae5453ae745cd0556'),
 (0x7ee3,'probe253',b'P=Pause/Play  Arrows/Space=Prev/Next  Esc=Stop\0'+bytes.fromhex('7ab32017e5011200b7ed42e1300de1cd174421de43221440f601c9010400c9'))]:
 patch(vg253,addr,oldbytes,(O/(name+'.bin')).read_bytes())
assert vg253[0xcf2:0xcf5].hex()=='c30f75' and vg253[0xd05:0xd08].hex()=='c32175'
tails253=list(range(0x4cf5,0x4d05))+list(range(0x4d08,0x4d18))
assert [(i+0x4000,int.from_bytes(vg253[i:i+2],"little")) for i in range(len(vg253)-1)
 if int.from_bytes(vg253[i:i+2],"little") in tails253]==[(0x4017,0x4d00),(0x5bd1,0x4d04),(0x5c91,0x4d04),(0x5d51,0x4d04),(0x5e11,0x4d04),(0x72ac,0x4d00)]
assert ui[0x14b2:0x14e0]==b'Left/Up=Prev  Right/Down/Space=Next  Esc=Stop\0'
patch(vg253,0x4cf5,'3ef8ed79ed78e60128fa112715c3614a',(O/'tick253.bin').read_bytes())
patch(vg253,0x4d08,'3ef8ed79ed78e60228fa11272ac3614a',(O/'device253.bin').read_bytes())
assert vg253[0xf37:0xf3a].hex()=='c33375' and vg253[0xf8c]==0xc0
assert vg253[0x177a:0x177d].hex()=='c30000'
assert [(i+0x4000,int.from_bytes(vg253[i:i+2],"little")) for i in range(len(vg253)-1)
 if 0x4f3a<=int.from_bytes(vg253[i:i+2],"little")<0x4f46]==[(0x56e8,0x4f44)]
hook(vg253,0x4f89,'cd7a57',x253['poll253'])
patch(vg253,0x4f3a,'ed78e60328fa111080c3984b',(O/'poll253.bin').read_bytes())
msg=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(msg)=='a6df8867d959b3a92de8463eec4f6d679c9816bbc490b8bd484801fca72ba32e'
assert msg[0x1cb4:0x1cbf]==b'Tick:50 Hz\0' and msg[0x13fe:0x1405]==b'Tick: \0'
assert msg[0x1535:0x1546]==b'Format: VGM 0.00\0'
assert msg[0x1248:0x1264].hex()=='e511080bcdf7830624c53e20cde583c110f711080bcdf783e1c338d2'
assert msg[0x39:0x42].hex()=='7dfe01200432d6c2c9' and msg[0x134:0x139].hex()=='3ad6c2b7c0'
assert msg[0xf1a:0xf29].hex()=='3a3206fe7620083a3606fe67ca64d2'
patch(msg,0xd29a,'11080bcdf7830624c53e20cde583c110f711080bcdf7832135d5cd38d2',(O/'display253.bin').read_bytes(),0xc000)
(bin/'gp/gperr.bin').write_bytes(msg)
pl[off253:off253+len(vg253)]=vg253
sy.update(x253)
