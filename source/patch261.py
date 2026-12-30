# NedoOS ZXAYEMUL. All addresses below belong to the verified 260 module.
assert h(a258)=='1d56a81966120a79ed9f6c2423b8fadc6cc237cd8c0fe5aaff6f17e4825e9301'
assert pl[off258:off258+sizes[13]]==a258
assert h((bin/'gp/gpay249.bin').read_bytes())=='3d5908f154d42f92f8d98cd8cf0e49c903f36fcdf1274db149dd8301579dc082'
for pos,x in [(0x400c,'c39541'),(0x4076,'cd7278'),(0x40e7,'cd08540608c5cdb043cd3b41c13ac253b7200210f03a6d45b7c21441'),(0x4103,'3a4b422156410ed508cd0500210100afc9'),(0x4195,'c3e563'),(0x78e7,'cdd07528023eff3d324c42'),(0x75dc,'2a51422322167aaf3e01c9'),(0x707d,'cde906cd0908'),(0x63e5,'3a1f40b7ca9778')]:
 expect258(pos,x)
assert gp[0x1f7-256:0x200-256].hex()=='cd853ecc2b03cd003e'
assert gp[0x665-256:0x66d-256].hex()=='cd370baf328008c9'
assert [k+0x4000 for k in range(len(a258))if a258[k:k+2]==word(0x424c)]==[0x407b,0x78f0]
# The host refreshes the 4195 vector at each load, also dispatching the
# native FA-Digitune service. Enter only the unpaused VM path downstream.
err261=(bin/'gp/gperr.bin').read_bytes()
assert err261[0x1e99:0x1e9f].hex()=='21e563229641'
assert err261[0x1f43:0x1f49].hex()=='218f41229641'
assert err261[0x1e35:0x1e44].hex()=='e52a52de110800193655233641e1c9'
assert gp[0x858-256:0x866-256].hex()=='3a5308b72805af325308c9f601c9'
x261=install('startup261')
assert x261['prepare261']==0x4079 and x261['end261']<=0x4103
patch(a258,0x4079,a258[0x79:0x103],(O/'prepare261.bin').read_bytes())
patch(a258,0x4029,bytes.fromhex('32e463'),b'\xc3'+word(x261['reset261']))
patch(a258,0x63ea,word(0x7897),word(x261['step261']))
pl[off258:off258+sizes[13]]=a258
sy.update(x261)

assert h(a258)=='20d844aa4bc741b40f12c19e9e00ce75a7f221ae411eb2470312b19616f183ef'
