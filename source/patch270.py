# Lock the verified input to the AY audit, including register release and
# the first-entry fix for YM. Additional patches must follow this stage.
assert __debug__ and 270 <= stage <= 276
def checked270(index):
 pos=sum(sizes[:index])
 return bytes(pl[pos:pos+sizes[index]])
assert len(sizes)==24 and list(sizes[12:14])==[16269,16550]
assert h(checked270(12))=='cb6a81818f1a4855b6cc3c25b42d9a5f394528051a4bdeaa6b11e627d2e02169'
assert h(checked270(13))=='22c8dbf5cba78041e35076b6c15a4100d5a08f138a1f732a1503eca55f56712f'
assert h((bin/'gp/gpay249.bin').read_bytes())=='583c80c514ca899fb983a6156116b53d1e49fba1bbe77776ed5676978e65f668'
assert checked270(13)[0x2fb4:0x2fba]==bytes.fromhex('cdba6fc39841')
assert checked270(13)[0x2ff5:0x2ff8]==bytes.fromhex('c3106f')
assert len(('OmniPlayer '+titles[stage].removesuffix(' TEST')).encode())<=30

# BaseConf / NedoOS, after 269. Only install during a verified Booster load.
# The #6354 detector cannot succeed unless (DE)==#7E. Read the next opcode
# in the current virtual-code window. XOR + NEG produce C iff it differs.
# #47C7 restores A=#DD. Its JR C skips only that detector. In the equal
# case #6354 retains the full context test, including IXH at #637D.
# The guest charges, data, instruction fetch, registers and timers are unchanged.
assert __debug__ and stage>=270 and sizes[13]==16550
assert off258==sum(sizes[:13]) and a258==pl[off258:off258+sizes[13]]
assert h(a258)=='22c8dbf5cba78041e35076b6c15a4100d5a08f138a1f732a1503eca55f56712f'
assert a258[0x7c3:0x7d1]==bytes.fromhex('dd7cfec03edd3806cd5463da0c44')
assert a258[0x237d:0x2388]==bytes.fromhex('dd7cfec038231afe7e201e')
assert a258[0x33dd:0x33e0]==bytes.fromhex('c3c347')
ay270=bytearray((bin/'gp/gpay249.bin').read_bytes())
assert h(ay270)=='583c80c514ca899fb983a6156116b53d1e49fba1bbe77776ed5676978e65f668'
assert len(ay270)==12247 and ay270==helper268d
assert io268d['boostEnd']==0x6c67 and io268d['guestBit258']==0x6c6f
assert io268d['prepare265']==0x8321 and io268d['kenCode260']+0x130==0xa764
assert ay270[0x29f:0x30d].count(bytes.fromhex('21c34722de73'))==1
assert ay270[0x1354:0x1362]==bytes.fromhex('21bd93110068016704edb0cd2183')
# #A745..#A760 is the unreferenced zero padding after the second
# send11_260 pattern. It can only be executed by the Booster binder.
assert ay270[0x2744:0x2764]==bytes([0xc9])+bytes(31)
gate270=bytes.fromhex('1a ee7e ed44 c3c747')
assert len(gate270)==8
# LD HL,src / LD DE,#6C67 / LD BC,8 / LDIR / LD HL,#6C67 /
# LD (#73DE),HL / JP prepare265. The existing close path restores
# #73DE and the complete loader region, including #6C67..#6C6E.
bind270=bytes.fromhex('2159a7 11676c 010800 edb0 21676c 22de73 c32183')+gate270
assert len(bind270)==28
assert (-sum(ay270))&65535==0x4643
ay270[0x2745:0x2761]=bind270
ay270[0x135f:0x1362]=bytes.fromhex('cd45a7')
assert h(ay270)=='2e69c7fc3ae35b76a1b25be062b9f6c1c02ec82ba688fa3a015754a4e47da0d1'
patch(a258,0x77e4,word(0x4643),word((-sum(ay270))&65535))
assert h(a258)=='b13dc664bcd54dbf0a88de5676c5d1001b3b81f4dd63b97b796f494e15800163'
(bin/'gp/gpay249.bin').write_bytes(ay270)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay270.bind':0xa745,'ay270.dd':0x6c67})
