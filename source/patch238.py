assert cs['tail237']<=0x2c48
assert gp[0xf5f:0xf64].hex()=='cd9d0d1807' and gp[0xc9d:0xc9f]==bytes([0x3e,0x45])
assert gp[0x108:0x10b].hex()=='c3a404'
assert gp[0xa28:0xa2d].hex()=='3e21cd5535'
(O/'abi238.inc').write_text('install237 equ '+str(cs['hook237'])+'\nref237 equ '+str(cs['readRef237'])+'\n')
cx=install("desk238")
assert not any(catalog[0x2c48-0x2250:0x325e-0x2250])
catput(0x226b,catcall('hook237'),b'\xcd'+word(cx['ui238']))
plug(catalog,0x2c48,'ui238',0x2250)
(bin/'gp/gpcat.bin').write_bytes(catalog)
sy.update({'desk.'+key:value for key,value in cx.items()})
