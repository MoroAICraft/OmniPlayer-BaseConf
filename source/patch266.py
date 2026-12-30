# RC2 already verified by patch264. Assemble both versions from the same
# sources, relocating only links to actual entries of the new directory.
(O/'nameVersion.inc').write_text(f'nameVersion equ {stage}\n')
ns266=install('names266',['persist273.inc'])
ext266=(O/'names266.bin').read_bytes()
assert ns266['entry']==0xf600 and len(ext266)<=0xa00 and ext266[-2:]==word(0xbf00+stage)
d0=ds.copy()
gate0=(O/'gate243.bin').read_bytes()
body0=(O/'dir243.bin').read_bytes()
assert catalog[0x1351:]==body0[:11]+word(d0['allowed244'])+body0[13:]
(O/'abi243.inc').write_text(f'buildDir equ {stage}\n    DEFINE withNames 1\nnameSize equ {len(ext266)}\n')
ds=install('dir243')
catput(0x226b,gate0,(O/'gate243.bin').read_bytes())
assert (O/'key246.bin').read_bytes()==catalog[0x24a1-0x2250:0x24c2-0x2250]
for k in ('gateDir','up246','down246','afterUp','keyGate','hit246','held','moveKind','keyOp'):
 assert d0[k]==ds[k]
for k,addr in [('open247',0x22ef),('checkBlock',0x232a),('merge245',0x236d),('left',0x2421),('head245',cs['refresh237']+13)]:
 catput(addr,word(d0[k]),word(ds[k]))
for k,addr in [('readEntry',0x107e),('row244',0x10e6),('block245',0x1128),('endCode247',0x107b)]:
 patch(gp,addr,word(d0[k]),word(ds[k]),256)
tail266=bytearray((O/'dir243.bin').read_bytes())
patch(tail266,0x770b,'b227',word(ds['allowed244']),0x7700)
catalog[0x1351:]=tail266
sy.update({'dir.'+k:v for k,v in ds.items()})
# BaseConf only. Reuse the fixed second directory page. Read-once
# suffix storage shares unused tails with neither Help nor cache state.
assert 266<=stage<=276 and cs['pages237']==0x2b00 and ds['dirEnd']<=0x8000
assert len(catalog)==0x1351+ds['dirEnd']-0x7700 and catalog[-2:]==word(0xdc00+stage)
assert len(catalog)+len(ext266)<0x4000
assert catalog[:6]==bytes.fromhex('dd21002b0604')
assert ds['dirEnd']-0x7700+0x1351 < 0x3600
assert ds['initOrig']==0x7700 and ds['gateDir']==0x22b0
# Keep the short alias at +38, type at +51, 52-byte stride and the
# 26-byte query prefix. Change both GP and GPUI row renderers.
patch(gp,0x10e8,'c3fa1028087eb720f7121310fcaf12cd4711',(O/'nameGate.bin').read_bytes(),256)
patch(gp,0xa75,'0626c5e57eb720023e20d7e1c12310f2110e0019',(O/'nameRow.bin').read_bytes(),256)
assert gp[0xf2:0x100]==bytes.fromhex('3e00b72806cd853ecc2b03cd003e')
patch(gp,0x1f4,'b72806',b'\xc3'+word(ns266['idle']),256)
assert gp[0xfd:0x100]==bytes.fromhex('cd003e')
for addr266,mode266 in [(0x8225,5),(0x8332,2)]:
 patch(ui,addr266,'0626cdd883',bytes([6,mode266,0xcd,0xea,0x10]),0x8000)
patch(gp,0x95c,'dd7dc6045fdd8c935719c3b50c',bytes.fromhex('dde5d113131313190606c3ea10'),256)
# #10f7 was a CALL patched by gpui at boot, unreachable since 244.
# Its old operand is now the page restore and RET. No other hook moves.
patch(ui,0x8084,'211f3522f810',bytes.fromhex('211f35000000'),0x8000)
catalog.extend(ext266)
(bin/'gp/gpcat.bin').write_bytes(catalog)
sy.update({'names.'+k:v for k,v in ns266.items()})
exec(compile(rd(S/'period266.py'),str(S/'period266.py'),'exec'))
