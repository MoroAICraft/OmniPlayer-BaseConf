# BaseConf 274 RC4: keep the complete tested playlist and name overlay.
# Check a private copy with just the four build stamps normalised.
assert 274<=stage<=276 and len(catalog)==8711
assert (bin/'gp/gpcat.bin').read_bytes()==catalog
frozen274=bytearray(catalog)
for loc274,tag274 in [(0x36,0xdc00),(0x1c12,0xdc00),(0x1c00,0xbf00),(len(catalog)-2,0xbf00)]:
 assert frozen274[loc274:loc274+2]==word(stage+tag274)
 frozen274[loc274:loc274+2]=word(tag274)
assert h(frozen274)=='6465ccdf11b41a472c44814fcc90c7f7dbcd4498778c1e4ee1b6eb17f1bd42fc'
assert gp[0x3e50-256:0x3e53-256]==bytes.fromhex("c34831")
assert ns266['limit']==0xfbf3 and len(pl)==365512
