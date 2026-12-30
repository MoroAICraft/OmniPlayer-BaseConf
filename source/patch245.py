# Only the block sorting CALL in the NedoOS directory reader.
keys=bytes([51,47,48,49,*range(38,46)])
assert gp[0x115e-256:0x1176-256]==b''.join(word(k) for k in keys[::-1])
assert catalog[0x293e-0x2250:0x294a-0x2250]==keys
assert 0x154c+16*64<0x224c and 0xc000+2*64<=0xc300
patch(gp,0x1127,'cd9411',dircall('block245'),256)
catput(cs['refresh237']+12,'cda124',dircall('head245'))
catput(0x236c,'cd7124',dircall('merge245'))
(bin/'gp/gpcat.bin').write_bytes(catalog)
