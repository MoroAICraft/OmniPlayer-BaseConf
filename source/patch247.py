# This version changes only the SD directory snapshot and the selection
# on return to it. Check the allocator, page bounds and table ownership.
assert cs['pages237']==0x2b00 and cs['partial237']==0x2bfd
assert ds['held']==0x22d9 and ds['time246']+2<=ds['enterDir']
assert ds['files244']==ds['totals']+6 and ds['dirEnd']<=0x8000
assert catalog[0x2625-0x2250:0x2640-0x2250]==bytes.fromhex('dd5e007bb7280fc5dde50efdcd0500dde1c1dd360000dd2310e6c9')
assert catalog[0x24dc-0x2250:0x24e3-0x2250]==bytes.fromhex('af324915324a15')
# Ordinary list fill already resets both cursor fields. A hit restores
# them after fill. Do not clear the restored cursor in the child path.
patch(gp,0x06e2,'af324915',bytes(4),256)
patch(gp,0x107a,'c20f11',b'\xc2'+word(ds['endCode247']),256)

assert catalog[0x22e2-0x2250:0x22f1-0x2250]==bytes.fromhex('3a6f29b72002afc9af326f29c30500')
catput(0x22ee,'c30500',bytes([0xc3])+word(ds['open247']))
(bin/'gp/gpcat.bin').write_bytes(catalog)
# Preserve the original title formatter. Its own exact path match
# remains the only fast path, with both buffers in their original bounds.
assert catalog[0x27e5-0x2250:0x27f5-0x2250]==bytes.fromhex('214813115e321abe20062313b720f7c9')
assert catalog[0x280e-0x2250:0x2814-0x2250]==bytes.fromhex('215e32115e33')
assert catalog[0x3529-0x2250:0x3531-0x2250]==bytes.fromhex('3e01cd5535c3e527')
assert ds['mark246']+110<=ds['path246']+256 and ds['path246']==0x7600
