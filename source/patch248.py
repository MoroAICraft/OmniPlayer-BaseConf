# BaseConf MOD. No additional banks and no change in slot lengths.
assert stage>=248 and sy['bootend']==0x68aa and sy['end240']==0x762d
assert sy['end240']<=sy['pages'] and sy['pages']+64<=0x7680
assert sy['pages']>=0x4000+sizes[2]
assert sy['pages']+64<=sy['window'] and sy['modFx']==0x7f00
assert sy['displayed']==0x6c0c and sy['residentEnd']==0x7fe3
assert sy['hostend']<=0x9000 and sizes[0]==31043 and sizes[2]==13869
data=(bin/'gp/gpwide.bin').read_bytes()
assert data[0x4b:0x4e]==b'\x01'+word(sy['pages'])
assert data[0xa2:0xa5]==b'\x21'+word(sy['pages'])
x248=install("cd248")
assert h(pl[:sizes[0]])=='02109f4f75df897985653b9726d7528e550a78fc66e0a420d037b39d48f4286f'
assert pl[0x112c:0x119c]==pl[0x71f6:0x7266]
assert pl[0x7266:0x726d]==b'CD81\x08\xbfQ'
assert 0xafa0+x248['cd61record']-0x7640==0xb26d
patch(pl,0x4693,'2196780611',bytes.fromhex('2196780612'))
patch(pl,0xb26d,'2a38c4114344b7ed52c2e6682a3ac4113831ed52c2e668c3d567',(O/'moon248.bin').read_bytes())
patch(pl,0x64f9,'c30d79',b'\xc3'+word(x248['strict248']))
assert pl[0x726d:0x7274]==b'CD61\x06\xbfQ'
assert h(ui[0x18fd:0x196e])=='8810537413ae422f40b8351e04a8d53654e8a16ef81e046a2b2533b08e039aaf'
assert ui[0x18b3:0x18c0]==bytes.fromhex('214aa1114ba1013f003600edb0')
assert len((O/'width248.bin').read_bytes())==0x996e-0x98fd
plug(ui,0x98fd,'width248',0x8000)
# Unmatched printable signatures must not re-enter the two tags.
patch(ui,0xa0d6,'d22ba1',bytes.fromhex('d2d09d'),0x8000)
for label,adr,oldbytes in [
 ('bar248',0xa302,'3a259efe022804fe032031'),
 ('tag248',0xa12b,'fe43201911e401ed5238122a39c4114438ed5220083a3bc4fe31caa79c189c'),
 ('large248',0x9ca7,'2169a135c31d99'),
 ('clock248',0x9d43,'cd5e9900003e0020017b32c19cc9c9')]:
 assert x248[label]==adr
 patch(ui,adr,oldbytes,(O/(label+'.bin')).read_bytes(),0x8000)
patch(ui,0xa2a6,'3a259efe02',b'\xcd'+word(x248['fine248'])+bytes(2),0x8000)
msg=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(msg)=='afba642d0e19b7f21456c372333ad3bea9abbda56e7c6a750b3afece10a01702'
assert len(msg)+0xc000==x248['info248']
hook(msg,0xd92a,'cd4eda',x248['info248'],start=0xc000)
msg+=(O/'info248.bin').read_bytes()
assert len(msg)<0x2d00
for pos in (0xaf41,0xaf59):patch(ui,pos,'982c',word(len(msg)),0x8000)
(bin/'gp/gperr.bin').write_bytes(msg)
sy.update(x248)
