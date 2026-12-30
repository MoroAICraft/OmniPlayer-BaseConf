# BaseConf 276 FINAL: keep the complete tested playlist and name overlay.
# Check a private copy with just the four build stamps normalised.
assert stage==276 and len(catalog)==8711
assert (bin/'gp/gpcat.bin').read_bytes()==catalog
frozen276=bytearray(catalog)
for loc276,tag276 in [(0x36,0xdc00),(0x1c12,0xdc00),(0x1c00,0xbf00),(len(catalog)-2,0xbf00)]:
 assert frozen276[loc276:loc276+2]==word(stage+tag276)
 frozen276[loc276:loc276+2]=word(tag276)
assert h(frozen276)=='6465ccdf11b41a472c44814fcc90c7f7dbcd4498778c1e4ee1b6eb17f1bd42fc'
assert gp[0x3e50-256:0x3e53-256]==bytes.fromhex("c34831")
assert ns266['limit']==0xfbf3 and len(pl)==365512

# BaseConf only. Slot 3 reuses its NO OUTPUT path. The other 23 slots, 
# including UART and all OPL4 sample loaders, stay byte-identical apart
# from the existing build word in slot 2.
assert stage==276 and __debug__
rom276=install('rom276')
assert rom276['bank276']==0xadcb and rom276['device276']==0x41e0
start276=sum(sizes[:3])
mid276=bytearray(pl[start276:start276+sizes[3]])
assert h(mid276)=='d9baf1914e201557a339f641a90a617a40bda76ad1bf0019defc016009a1d605'
assert mid276[0x3f:0x4e].hex()=='1afe39200a3e0132006baf212f6bc9'
assert mid276[0xa3:0xb2].hex()=='3a006bb7280921016b221440f601c9'
assert not any(word(a) in mid276 for a in (0x41ef,0x421e))
assert [i for i in range(len(mid276)-1) if mid276[i:i+2]==word(0x41e0)]==[0x1f0,0x21f]
assert mid276[0x1dd:0x1e0]==bytes.fromhex('c30d41')
prev276=bytes.fromhex(
 '1e03cd1e41541ccd1e411c55c31e41'
 'cde041110211cd1e41cd091300003e06d3c2dd54dd5d790b044847cd09130000dbc3121310f50d20f2110210c31e41'
 'cde041110211cd1e41cd091300003e06d3c2dd54dd5d790b044847cd091300001ad3c31310f50d20f2110210c31e41')
text276=(O/'message276.bin').read_bytes()
assert len(text276)==rom276['endText276']-0x41e0<=len(prev276)==0x424d-0x41e0
patch(mid276,0x41e0,prev276,text276.ljust(len(prev276),b'\0'))
hook(mid276,0x403f,'1afe39',rom276['device276'])
hook(mid276,0x40a9,'21016b',rom276['message276'])
pl[start276:start276+sizes[3]]=mid276
sy.update({'rom.'+k:v for k,v in rom276.items()if k.endswith('276')})

def bank_start276(base_image):
 assert h(base_image)=='c5285b08312f18a6baad3cf46239e63d4565ae581fc4c66d1e92199641340c9c'
 a=bytearray(base_image)
 assert 0x8000+len(a)==rom276['bank276']
 assert a[0xf02:0xf11].hex()=='0109001600210012dd21ce35cdd08f'
 assert a[0x1f64:0x1f6d]==b'Copyright'
 assert a[0x2a2c:0x2a39].hex()=='2ae80f7e3280abcdf1a0cdfeab'
 hook(a,0x8f7b,'3a1790',rom276['bank276'],start=0x8000)
 hook(a,0xa19a,'32533e',rom276['choose276'],start=0x8000)
 hook(a,0xac0a,'3a533e',rom276['announce276'],start=0x8000)
 a+=(O/'probe276.bin').read_bytes()
 assert 0x8000+len(a)==rom276['endBoot276']<0xb000
 return bytes(a)
