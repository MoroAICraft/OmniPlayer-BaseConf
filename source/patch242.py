# Match the executed BaseConf selector and the private S3M overlay.
assert sizes[0]==31043 and sy['owners14']==0x4a00 and sy['early231']==0x4700
driver242=pl[:sizes[0]]
assert h(driver242)=='43115e281f3b515696ba9255381bfc7cd35b2171617315a982c0456d8ab5fe68'
assert driver242[0x1337:0x1359].hex()=='cdaa532274533a20c05f16002160c01922b16f3a22c05f191922b36f3a24c05f2929'
assert driver242[0x13aa:0x13c3].hex()=='3a35c0fefc21bf53c821b753c9fe083e03d83e0cc97ee60fc9'
vx=install('pan242')
payload242=(O/'pan242.bin').read_bytes()
top242=0x8f6d+0x1300+(0xf500-sy['period231'])
assert driver242[top242-0x4000:top242-0x4000+0x700]==(O/'supplement.bin').read_bytes()[0x200:0x900]
assert 0x4945<=vx['pan242']<vx['end242']<=sy['owners14']
patch(driver242,top242+vx['pan242']-0x4700,bytes(len(payload242)),payload242)
# Both arrays hold 16-bit offsets. D remains 0 throughout.
patch(driver242,0x5357,'2929',bytes.fromhex('1919'))
patch(driver242,0x53aa,'3a35c0fe',b'\x21'+word(vx['pan242'])+b'\xc9')
assert len(driver242)==sizes[0]
pl[:sizes[0]]=driver242
sy.update(vx)
