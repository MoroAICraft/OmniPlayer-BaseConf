# All addresses in this adapter refer to the checked 257 BaseConf slot.
off258=sum(sizes[:13])
a258=pl[off258:off258+sizes[13]]
assert h(a258)=='e7eeffadeb9ccc67ada8ec7d2699d926057a6d1fdf746da48ddc8a5cb6b1a4fe'
def expect258(adr,pre):
 pre=bytes.fromhex(pre)
 assert a258[adr-0x4000:adr-0x4000+len(pre)]==pre,hex(adr)
for adr,pre in [(0x44de,'f5c5d5e557c3a570'),(0x4512,'cd1b61003a6c45ed79'),(0x4521,'c39b54'),(0x4715,'fd2c1a'),(0x56a3,'11000c'),(0x65af,'cd7e65'),(0x6d83,'cdaf65'),(0x6d65,'cd2842'),(0x422d,'c38f65'),(0x40e7,'cd0854'),(0x5408,'cd3242'),(0x7080,'cd0908'),(0x6872,'2e013e33cd5535')]:expect258(adr,pre)
assert ar['send']==0x611b and ar['selected']==0x54f4 and ar['index']==0x549b
jump258={0x73c6:0x48af,0x720e:0x7b5a,0x733f:0x7f67,0x7107:0x57c5,0x7122:0x4a45,0x73e7:0x7fa1,0x7327:0x7f51,0x730f:0x7f2d,0x722c:0x7bda,0x7211:0x49a5,0x730c:0x7b4a,0x72ce:0x5514,0x73de:0x47c3}
for adr,ref in jump258.items():expect258(adr-1,'c3'+word(ref).hex())
assert xs['end249']<=0x8285 and len(overlay)==0x800 and overlay[0x285:0x400]==bytes(0x17b)
(O/'restore258.inc').write_text(''.join(f' ld hl,{v}\n ld ({a}),hl\n'for a,v in jump258.items()))
variant=259 if stage>=259 else 258
io258=install(f'fast{variant}',[f'loops{variant}.inc'])
fast258=(O/f'fast{variant}.bin').read_bytes()
assert io258['end258']<=0xaf89 and io258['return258']<0x8380 and io258['gate258']==0x8285
assert len(fast258)<0x3000 and fast258[:0x285]==overlay[:0x285] and fast258[0x380:0x800]==overlay[0x380:]
(bin/'gp/gpay249.bin').write_bytes(fast258)
# Same optional, checked loader. A short read or missing file goes to
# 641F and then the original interpreter without any installed entries.
for pos in (0x621b,0x6229):
 patch(a258,pos,word(len(overlay)),word(len(fast258)))
patch(a258,0x77e4,word((-sum(overlay))&65535),word((-sum(fast258))&65535))
patch(a258,0x74f9,'cc0080',b'\xca'+word(io258['gate258']))
ini258=(O/'init258.bin').read_bytes()
assert len(ini258)==0x547a-0x540b
patch(a258,0x540b,slot[0x140b:0x147a],ini258)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay258.'+k:v for k,v in io258.items() if k.endswith('258')})
