first=sum(sizes[:2]); end=first+sizes[2]
dec=pl[first:end]
assert len(dec)==0x28aa and dec[0x258b:0x258d]==word(stage)
check235=dec.copy()
if stage>=248:
 # Reconstruct the pinned older bootstrap solely for its identity check.
 # The executable keeps the new code and private MOD page list.
 assert sy['pages']==0x7640 and sy['boot.cd']==0x6516 and sy['boot.digit']==0x650b
 patch(check235,0x6516,'7b114344b7ed52c29b6518e9000000',bytes.fromhex('7bfe38c29b65114344b7ed52c29b65'))
 for addr in [0x654d,0x6620]:patch(check235,addr,'4076',word(0x6c00))
 assert sy['window']==0x7700 and sy['state']==0x7742 and sy['seenFour']==0x7b00
 for addr in [0x4401,0x4491]:patch(check235,addr,'4277',word(0x6c82))
 for addr in [0x4420,0x4495,0x6768,0x677b,0x6855]:patch(check235,addr,'0077',word(0x6c40))
 patch(check235,0x6700,'21007b11017b',bytes.fromhex('210071110171'))
 patch(check235,0x6726,'267b',bytes.fromhex('2671'))
assert h(check235[:0x258b]+word(234)+check235[0x258d:])=='1e3e987ab457be70467147da0425886a7766f53b35030e557993d094d3fe15c3'
assert dec[0xf30:0xf36].hex()=="3ae043b7201a"
assert [i for i in range(len(sizes)) if pl[sum(sizes[:i])+13:sum(sizes[:i])+15]==word(0x5a2a)]==[2]
(O/'frames235.bin').write_bytes(tim[0x4c2:0x4c2+9*32])
x=install('stream235',[name+'235.inc' for name in ['runtime','frames','rate','signal','labels','tables']])
hook(dec,0x42bc,'cdb14a',x['init235'])
hook(dec,0x480f,'cd705b',x['service'])
hook(dec,0x56c9,'dd21cf',x['pause235'])
patch(dec,0x56cc,'55',b'\0')
plug(ui,0x9db4,'pick235',0x8000)
hook(ui,0xb88e,'2138b9',x['select235'],start=0x8000)
dec+=(O/'ext235.bin').read_bytes()
assert x['ext235']==0x68aa and x['end235']==0x4000+len(dec)<0x8000
pl[first:end]=dec;sizes[2]=len(dec);sy.update(x)
