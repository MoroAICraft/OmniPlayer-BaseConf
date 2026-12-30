# BaseConf release audit. Only the identity changes. Nothing here runs on Z80.
# Keep the size table and all payloads pinned to 263. Normalise build words
# in a private copy for verification only. No repair of mismatching input.
def verify263(data,offsets,signature,base=0):
 ref=bytearray(data)
 for off in offsets:
  assert ref[off:off+2]==word(base+stage)
  ref[off:off+2]=word(base+263)
 assert h(ref)==signature
assert list(sizes)==[31043, 16384, 13869, 24121, 16436, 16703, 2991, 32963, 16432, 8723, 15818, 15818, 16269, 16550, 13958, 16382, 2642, 3642, 4370, 14733, 15675, 7229, 26377, 16384]
verify263(pl,[sum(sizes[:2])+0x258b],'83bc20f3e0f79d2ec94118ee5705a279e07256eb865227514fd349b302d32707')
verify263((bin/'gp/gpcat.bin').read_bytes(),[0x36,0x1bc1],'969d1a7e3a6e80f2daf2ad790bc990e6fedfce0a7e21a8211c134be74eb46b42',0xdc00)
verify263((bin/'gp/gpwide.bin').read_bytes(),[0x3ffe],'63728bff8ad93da706571440d39fcd9a508c6290aed9564bab3e12a088e81937')
assert h((bin/'gp/gpay249.bin').read_bytes())=='637f350f8c28a69dad61ce2cbb293a9167a95d391590452094e0accca4b33fe7'
assert h((bin/'gp/gperr.bin').read_bytes())=='9712006818b25f8c09c92e4d0f9c6f4f43b81265514cdc3de11abc43fcc1bd56'
