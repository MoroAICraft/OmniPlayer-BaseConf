# Complete preimage of slot 8 in BaseConf 255 (includes its init tail).
at256=sum(sizes[:8])
classic=pl[at256:at256+sizes[8]]
assert len(classic)==0x4030 and h(classic)=='8da29a23c32a18b6298445d2b5b0c4a253691494a65eac802793e58252d9a1f4'
# Validate the DE path, both other format routes and the common error exit.
for addr,code in [
 (0x4115,'ed5b7642b7ed52c24a41cd7b67c24a41'),
 (0x677b,'3a7142fe02c2017e'),
 (0x7e01,'3a7142fe01c2bf41'),
 (0x41bf,'3a7142fe032802afc93a0080'),
 (0x4218,'f601c9'),(0x414a,'219942f601c9'),(0x65e8,'c34466')]:
 expected=bytes.fromhex(code)
 assert classic[addr-0x4000:addr-0x4000+len(expected)]==expected
gate=install('stc256')
assert gate['stc256']==0x65eb and gate['stcEnd256']<=0x65fe
p256=(O/'stc256.bin').read_bytes()
assert len(p256)==gate['stcEnd256']-gate['stc256']
patch(classic,0x65eb,bytes(len(p256)),p256)
patch(classic,0x41c4,'2802afc9',b'\xc2'+word(gate['stc256'])+b'\x00')
pl[at256:at256+sizes[8]]=classic
sy.update({k:v for k,v in gate.items() if k.endswith('256')})
# Directory and wide MOD consistency markers are words, including 255 -> 256.
assert (bin/'gp/gpwide.bin').read_bytes()[0x3ffe:0x4000]==word(stage)
cat256=(bin/'gp/gpcat.bin').read_bytes()
assert cat256[54:56]==cat256[7105:7107]==word(0xdc00+stage)
