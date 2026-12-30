# Verified 272 entry at #3E50 follows stop and bank restore. The old
# restart at #05BC is only reachable after validating a live playlist.
assert stage==276
assert ns266['end273']+2==ns266['limit']<=ns266['buffer273']==0xfd00
assert ns266['entry']==0xf600 and ns266['gate']==0x10ea and ns266['buffer273']+512<=0xff00
assert act['failure241']==0x315d and act['prior241.write']==0x312d
assert gp[0x3e4a-256:0x3e53-256]==bytes.fromhex('cde906cd3b10c3bc05')
assert gp[0x12a9-256:0x12c2-256]==bytes.fromhex('0eeacd050011fc0c0e43cd0500b7c29907c5c5cd5805cd7605')
assert gp[0x576-256:0x57e-256]==bytes.fromhex('3e00b7c8af327705')
assert gp[0x5ad-256:0x5b9-256]==bytes.fromhex('11cc352126080e49cd0500c9')
assert gp[0x0d0d-256:0x0d1d-256]==b'gp/playlist.gpl\0'
assert gp[0x1182-256:0x1194-256]==bytes.fromhex('06000e48cd0500c93a8311470e45cd0500c9')
assert gp[0x10ea-256:0x10fa-256]==bytes.fromhex('3a5000f5c53a012befc1cd00f6f1efc9')
assert (bin/'gp/gpcat.bin').read_bytes()==catalog
ab273=install('route273')
old273=bytes.fromhex('3eff32d1353a831147cdad05f5e5cd8a11d1c1b0201a212608ed52201311100dcdae063e01cd7a3138063d2003c31f0b')
catput(0x312d,old273,(O/'route273.bin').read_bytes())
patch(gp,0x3e50,'c3bc05',b'\xc3'+word(ab273['beforeOptions']),256)
(bin/'gp/gpcat.bin').write_bytes(catalog)
sy.update({'route.'+k:v for k,v in ab273.items()})
