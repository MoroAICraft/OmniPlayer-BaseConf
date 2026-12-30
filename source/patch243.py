# Make no assumptions about physical page numbers. gpcat prefix length
# and all resident fixed entry points stay identical to 242.
assert cs["pages237"]==0x2b00 and len(catalog)==0x1351
assert gp[0x3e6c-256:0x3e73-256]==bytes.fromhex('215113dd215022')
assert gp[0x3ee1-256:0x3eee-256]==b'gp/gpcat.bin\0'
assert 256*(52+2)==0x3600
orig=bytearray(catalog[0x226b-0x2250:0x22dc-0x2250])
assert orig[:3]==bytes.fromhex('cd482c') and orig[-2:]==b'\xaf\xc9'
patch(orig,0x2287,'f122',word(0x22b0),0x226b)
(O/'install243.bin').write_bytes(orig)
(O/'abi243.inc').write_text(f'buildDir equ {stage}\n')
addons=[]
if stage>=244:
 fmt=ui[0xad45-0x8000:0xad45-0x8000+136]
 assert len(fmt)==136 and fmt[:3]==b's3m' and fmt[-4:]==bytes.fromhex('76743200')
 assert all(fmt[i] for i in range(0,135,3)) and ui[0x423:0x42d]==b'     (DIR)'
 assert ui[0x13b:0x143]==bytes.fromhex('115c84010400edb0') and ui[0x2b62:0x2b65]==bytes.fromhex('2a5c84')
 (O/'formats244.bin').write_bytes(fmt)
 addons.append(rd(S/'read244.inc'))
if stage>=245:addons.append(rd(S/'sort245.inc'))
if stage>=246:addons.append(rd(S/'cache246.inc'))
if stage>=247:addons.append(rd(S/'cache247.inc'))
(O/'addon243.inc').write_text(chr(10).join(addons))
ds=install('dir243')
def dircall(q):return b'\xcd'+word(ds[q])
assert ds['gateDir']==0x22b0 and ds['initOrig']==0x7700
catput(0x226b,catalog[0x1b:0x8c],(O/'gate243.bin').read_bytes())
catput(0x231e,'f122',word(ds['gateDir']))
patch(gp,0x107d,'2a6734',dircall('readEntry'),256)
catput(0x2420,'227e29',dircall('left'))
catalog.extend((O/'dir243.bin').read_bytes())
assert len(catalog)==0x1351+ds['dirEnd']-0x7700<=0x1c51
(bin/'gp/gpcat.bin').write_bytes(catalog)
sy.update({'dir.'+k:v for k,v in ds.items()})
