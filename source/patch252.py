# BaseConf. Keep the 251 bracket adapter and update just the three
# AY digits when the live VM first emits on PSG 2. No new RAM pages.
cursor252=sum(sizes[:13])
slot252=pl[cursor252:cursor252+sizes[13]]
msg=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(slot252)=='ad62ef1cdf87a8ff0e1ad692e363550680acfce99908efc6ba11e5cd9f524723'
assert h(msg)=='1b8f2608288789a75bfde96eb851baf8642fdafb73f6f9a9f404e1a8ef3483eb'
assert h(ui)=='d93d41d36b8dbc234c6e173d9ef361b1c5ca9526e8fafced35557de92bd6bdb1'
assert slot252[0x30ef:0x3103]==bytes.fromhex('af32f670c37e4500000000000000000000c3d757')
assert slot252[0x38ca:0x38cd]==b'\xcd'+word(ar['notify'])
assert ar['count']==0x431e and ar['channels']==0x431a
assert slot252[0x2ea:0x2f2]==b'Chips: 1'
assert slot252[0x308:0x322]==b'Song: ---/--- [ ] 3ch/1PSG'
assert not any(k in pl for k in (bytes.fromhex('3e2fcd5535'),bytes.fromhex('3e2fc35535')))
x252=install('notify252')
assert x252['notify252']==ar['notify'] and x252['keys252']==x251['keys251']
part252=(O/'notify252.bin').read_bytes()
patch(slot252,ar['notify'],'cd3b413a1e4321f142bec877c3370b3e15cd553518f6',part252.ljust(22,b'\0'))
hook(slot252,0x7072,'cd5043',x252['newSong252'])
patch(slot252,x252['newSong252'],bytes(8),(O/'newSong252.bin').read_bytes())
pl[cursor252:cursor252+len(slot252)]=slot252
assert msg[0xd37:0xd45].hex()=='fe283817fe2fdadcddfe30ca99e6'
hook(msg,0xcd3d,'dadcdd',x252['delta252'],0xc3,start=0xc000)
assert msg[0x2cb0:]==(O/'keys251.bin').read_bytes()
overlay252=(O/'overlay252.bin').read_bytes()
oldsize252=len(msg)
msg[0x2cb0:]=overlay252
assert len(msg)<0x2d00
for pos in (0xaf41,0xaf59):
 patch(ui,pos,word(oldsize252),word(len(msg)),0x8000)
(bin/'gp/gperr.bin').write_bytes(msg)
sy.update(x252)
