# Reuse only the verifier superseded by gpm198.bin. The live helper still
# reads the old validator's state and calls progress/tempo routines.
uoff=sum(sizes[:4])
uart=pl[uoff:uoff+sizes[4]]
assert sizes[4]==0x4034 and h(uart)=='51991a0642fdcddb103443b49dd9bd0a2f0ac17ead24aedb14d55282fda13229'
assert sha(bin/'gp/gpm198.bin')=='4819ced09b3c807ce41bb58d4aed32b8641d85f751d540d347831036818f1126'
assert uart[0x1b1f:0x1b2f]==bytes.fromhex('ebcdc55e200acd565a16ffcd765aafc9')
assert uart[0x1a76:0x1a85]==bytes.fromhex('f301fdff3e0eed7901fdbf3efaed79')
assert uart[0x1b57:0x1b62].find(bytes.fromhex('cd9cca'))>=0
assert h(uart[0x1241:0x1432])=='b0400f18c8abdd2ed8098fac0dabcecd9f56de143d1219cf454c8acceacd4aa6'
assert h(uart[0x1434:0x14ba])=='81ec528907a76319afb08cb160f01c3784ba858a87b7dc4243de4156e2ef58b5'
usym=install('uart254')
assert usym['select254']==0x5241 and usym['limit254']<=0x5432
assert usym['pad254']==0x5434 and usym['padend254']<=0x54ba
plug(uart,usym['select254'],'u254')
plug(uart,usym['pad254'],'pad254')
hook(uart,0x40d1,'c3fa40',usym['select254'],0xc3)
sy.update({k:v for k,v in usym.items() if k.endswith('254')})
pl[uoff:uoff+sizes[4]]=uart
