catalog=bytearray((bin/'gp/gpcat.bin').read_bytes())
assert h(catalog)=='c16582658062603c60b2618ecc124f5d8a7ee9901d3dea232c570a11abcf4fef'
assert not any(catalog[0x299e-0x2250:0x325e-0x2250])
assert gp[0x615:0x619].hex()=='dd2ab80a'
cs=install('catalog237')
def catput(a,old,data):
 patch(catalog,a,old,data,0x2250)
def catcall(name):return b'\xcd'+word(cs[name])
for a,name in ((0x23a6,'merge237'),(0x299e,'min237'),(0x2b40,'extra237')):
 plug(catalog,a,name,0x2250)
for a in [0x2252,0x2388,0x2621]:catput(a,'4a29',word(cs['pages237']))
catput(0x2624,'04',b'\x40')
catput(0x226b,'3e40320b11',catcall('hook237')+bytes(2))
catput(0x227c,'0b29',word(cs['title237']))
catput(0x2307,'cd2935',catcall('reset237'))
catput(0x2329,'5f3a6e2957ed537429214e294f060009737b', (catcall('page237')+bytes.fromhex('da6c235f3a6e2957ed5374297b')).ljust(18,b'\0'))
catput(0x2361,'fe102807',bytes(4))
catput(0x24ee,'115e2a19',bytes(4))
catput(0x24fc,'2a80295e235623228029',catcall('readRef237')+bytes(7))
assert len(catalog)==0x35a1-0x2250 and catalog[-130:]==(bin/'gp/gpcat.bin').read_bytes()[-130:]
sy.update(cs)
assert ui[0x2c9d:0x2ca0]==ui[0x352c:0x352f]==bytes.fromhex('214813')
catput(0x236f,'cdc224',catcall('finish237'))
(bin/'gp/gpcat.bin').write_bytes(catalog)
