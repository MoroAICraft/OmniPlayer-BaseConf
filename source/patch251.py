# BaseConf only. TS-Conf already owns its own AY key display.
msg=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(msg)=='6d1cfc25eadffc3959b1117ddd52c2393a83a82fe0ea4afda662add88b317b0b'
assert h(ui)=='86c78172cb9b027aca2fefc2847d3226b71c0678a37dd7cf3a363055bc4d7254'
assert msg[0x13f6:0x13fd]==b'Info: \0'
assert msg[0x1227:0x1238].hex()=='21f6d3cd38d221d3d5063acd3ad2c3d8cd'
assert ui[0x3434:0x3482].hex()==(
 '3a3206fe61c03a3606fe79c03a3178b7c82108431e087eb7c8fe5b280cfe5d2810231c7bfe4838eec9'
 '3a3278b728f2180a3a3178473a3278b828e6d5160ecdf783114500cd0d847ecde583d118d3')
x251=install('keys251')
oldsize251=len(msg)
assert oldsize251+0xc000==x251['keys251']
hook(msg,0xd235,'c3d8cd',x251['keys251'],0xc3,start=0xc000)
msg+=(O/'keys251.bin').read_bytes()
assert len(msg)<0x2d00
for pos in (0xaf41,0xaf59):
 patch(ui,pos,word(oldsize251),word(len(msg)),0x8000)
(bin/'gp/gperr.bin').write_bytes(msg)
sy.update(x251)
