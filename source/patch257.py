# BaseConf / NedoOS. 256 exact slot and overlay preimages (fail closed).
at257=sum(sizes[:13])
slot257=pl[at257:at257+sizes[13]]
msg=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(slot257)=='60e44c880c83f56a5515ca2e2d008d63bc5bb3008d2924e77d66c7a73e518045'
assert h(msg)=='30ee6dd4d49f7a74fee1e5b13845156cfe04cfa818c14e17d1bb47a3353a332b'
assert h(ui)=='45dce03267eb2d0ac8eee105ca334734f08a3e29f37ce8476d12e74ae9608640'
assert not any(op in pl for op in [bytes.fromhex(k) for k in ('3e33cd5535','3e33c35535')])
x257=install('beep257')
patch(slot257,0x6872,'3a3178213278963006110100c36b6d111200210000',(O/'entry257.bin').read_bytes())
# Reload errors need the full host error path, not the second byte of LD A,(0852).
hook(slot257,0x7080,'cd1a08',0x0809)
pl[at257:at257+len(slot257)]=slot257
for addr,pre,symbol in [(0xc000,'c313c0','prepare257'),(0xc003,'c327c1','report257'),(0xcd4f,'fe61c0','dispatch257'),(0xc1c4,'cffe1b','key257')]:
 hook(msg,addr,pre,x257[symbol],0xc3,start=0xc000)
old257=len(msg)
assert 0xc000+old257==x257['dispatch257']
msg+=(O/'beep257.bin').read_bytes()
assert len(msg)+0xc000==x257['limit257']<0xf000
for pos in (0xaf41,0xaf59):
 patch(ui,pos,word(old257),word(len(msg)),0x8000)
(bin/'gp/gperr.bin').write_bytes(msg)
sy.update({k:v for k,v in x257.items() if k.endswith('257')})
# Restore the standalone order in the existing MTC/TFE route only.
fpos=sum(sizes[:20])
fx=pl[fpos:fpos+sizes[20]]
fe=bytearray((bin/'gp/gpmtfe.bin').read_bytes())
assert h(fx)=='98538f65dee3f413b5df0bc72aa1a19585b8e0ba6a9aab299a6af987d3bb6b0a'
assert h(fe)=='1bd1cdc4cc48d7ad0c317190d9827c1fe924667f061c53ef3be6d6e25a0473ca'
fsy=install('fm257',['abi239.inc'])
assert fsy['source257']==0x4000+len(fx)==0x7b58
assert fsy['queue257']+210*3==0x6d03
assert x239['timeE']==0xad9e and not any(fe[0x2da3:0x3000])
assert fsy['work257']==0xad80 and fsy['time257']+5==0xb000
assert fe[0x2d80:0x2da3]==(O/'bank239.bin').read_bytes()
fe[0x2d80:0x2da3]=bytes(35)
for adr,oldbytes,target in [(0xa238,'c380ad','source257'),(0x94ab,'c38fad','write257'),(0x94ae,'c90000','mark257')]:
 hook(fe,adr,oldbytes,fsy[target],0xc3,0x8000)
for i,n in [(2,4),(8,0),(14,2),(108,0),(112,0),(117,2),(121,2),(222,4)]:
 patch(fe,0xa800+i,word(x239['timeE']+n),word(fsy['time257']+n),0x8000)
for adr,n in [(0x7a90,2),(0x7a98,4),(0x7a9f,0)]:
 patch(fx,adr,word(x239['timeE']+n),word(fsy['time257']+n))
patch(fx,x239['checkE']+1,word(0xf969),word(sum(fe)&65535))
hook(fx,0x7956,'cd24a7',fsy['order257'])
fx+=(O/'fm257.bin').read_bytes()
assert fsy['end257']==len(fx)+0x4000<=0x7da0
pl[fpos:fpos+sizes[20]]=fx
sizes[20]=len(fx)
(bin/'gp/gpmtfe.bin').write_bytes(fe)
sy.update({'mix.'+k:v for k,v in fsy.items() if '257' in k})
