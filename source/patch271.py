# BaseConf standalone FM stop. Keep the original loader, live playback,
# pause, MTC and register reset implementations intact.
assert __debug__ and 271<=stage<=276
fs271=install('release271')
state271=(O/'fmState271.bin').read_bytes()
direct271=(O/'fmStop271.bin').read_bytes()
assert fs271['fmState271']==0x7c9e and fs271['fmStateEnd271']==0x7cc7 and len(state271)==41
assert fs271['fmStop271']==0x61ab and fs271['fmEnd271']==0x61ed and len(direct271)==66
assert gp[0xf2:0xf4]==b'\x3e\x00'  # live state in the resident GP
off7_271=sum(sizes[:7])
tf271=bytearray(pl[off7_271:off7_271+sizes[7]])
assert len(tf271)==32963
assert h(tf271)=='129378d36c7fb880798f4e8a460255e1c94d0f34b53b643f47b7c43fcbbda3d8'
# Stop first tests the pause byte. #65FE restores this byte to the old
# operand so testing it after the timer detach would be incorrect.
assert tf271[0x25fe:0x261b].hex()=='211166111840010a00edb0c94d494449c34a65fe54ca154dc28948f101'
assert tf271[0x1ecd:0x1ee3].hex()=='3afa3e2175450ed508cd0500cd6c4ccdec5ecda05dc9'
assert tf271[0x27f4:0x27fa].hex()=='cd4361c3e665'
assert tf271[0x25e6:0x25ec].hex()=='cdec65c3cd5e'
assert tf271[0x2b94:0x2b9a].hex()=='cdf4673a1d73'
assert tf271[0x21a6:0x21ab].hex()=='e1d1c1f1c9' and tf271[0x2200:0x2207].hex()=='f5c5d5e5cdec65'
assert tf271[0x3c94:0x3c9e].hex()=='3a095fef3a0a5fc3ef5e'
assert not any(tf271[0x3c9e:0x3d00]) and not any(tf271[0x21ab:0x2200])
patch(tf271,0x7c9e,bytes(len(state271)),state271)
patch(tf271,0x61ab,bytes(len(direct271)),direct271)
hook(tf271,0x4009,'c3946b',fs271['fmState271'],0xc3)
assert h(tf271)=='a10019ccdf4fb491c94008df14a692e2020ff0c1b7b16743c3e72b9c43d89085'
assert tf271[0x4000:]==pl[off7_271+0x4000:off7_271+sizes[7]]
pl[off7_271:off7_271+sizes[7]]=tf271
sy.update({'fm271.'+k:v for k,v in fs271.items()})
