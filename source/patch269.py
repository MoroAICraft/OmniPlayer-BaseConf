# BaseConf only. A complete key press can be queued between the last YM
# loader poll (#42AF) and the first direct #FE scan by a resident helper.
# Hand the byte back to the original foreground key dispatcher before #C003.
assert __debug__ and 269 <= stage <= 276
off269=sum(sizes[:12])
mod269=bytearray(pl[off269:off269+sizes[12]])
assert sizes[12]==16269 and len(mod269)==16269
assert h(mod269)=='48ff081c0caf45d2d35f88e515c97c8cbe26688b0467bd02d9298e0503dff3b3'
def check269(raw,base,adr,expected):
 expected=bytes.fromhex(expected);idx=adr-base
 assert idx>=0 and raw[idx:idx+len(expected)]==expected,(hex(adr),raw[idx:idx+len(expected)].hex())
# Resident GP foreground loop, deferred key and case conversion.
check269(gp,256,0x01f7,'cd853ecc2b03cd003e')
check269(gp,256,0x0fb4,'3e00b7280947af32b50f78c3d20ccfc3d20c')
check269(gp,256,0x0cd2,'fe41d8fe5bd0c620c9')
check269(gp,256,0x3e00,'cd333ffe70c0f53af301b7280ecd1d3e2009cd4d3fb728')
check269(gp,256,0x3f33,'cdb40ff53e61cd5535f1')
check269(mod269,0x4000,0x400c,'c38549')
check269(mod269,0x4000,0x4985,'3a764bb7ca6b7bdde5fde53a774beffd218f4bcd03c0f5cd7e41f1fde1dde1c9')
check269(mod269,0x4000,0x4b66,'cdb74b110300d81100003e0132764bc9')
check269(mod269,0x4000,0x4bee,'3afd4bb7ca003ef5af32fd4bf1c9')
s269=install('entry269')
code269=(O/'entry269.bin').read_bytes()
assert timerSymbols['limit267']==s269['arm269']==0x73d9
assert s269['enter269']==0x73e0 and s269['armed269']==0x73e4
assert s269['limit269']==0x7400 and len(code269)==0x7400-0x73d9
assert mod269[0x33a8:0x33d9]==(O/'tbase267.bin').read_bytes()
assert not any(mod269[0x33d9:0x3400])
# No timer, IRQ, late helper or sound paths are replaced. Only arm once
# after a successful helper load, and drain through the GP event loop.
patch(mod269,0x73d9,bytes(len(code269)),code269)
hook(mod269,0x4b72,'32764b',s269['arm269'])
patch(mod269,0x498c,'dde5fde5',b'\xc3'+word(s269['enter269'])+b'\0')
assert len(mod269)==sizes[12]
assert h(mod269)=='cb6a81818f1a4855b6cc3c25b42d9a5f394528051a4bdeaa6b11e627d2e02169'
pl[off269:off269+sizes[12]]=mod269
sy.update({'entry269.'+k:v for k,v in s269.items()})
