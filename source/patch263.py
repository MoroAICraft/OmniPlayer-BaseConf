# 263 BaseConf. Verify the exact slot and the private scanner from 262.
assert h(a258)=='43799d56b564e5ffa68edf3a0b9d4ad0c08958b90c0b8a57fda96292afae7b3f'
er263=bytearray((bin/'gp/gperr.bin').read_bytes())
assert h(er263)=='9431de90660e4ce389b7942743861f71f156d4a6a727afd6dfa9d46419434300'
assert x257['field257']==0xeef3 and x257['rel257']==0xeef6 and x257['valid257']==0xef19 and x257['word257']==0xef0b
g263=install('gate263')
for start263,end263,label263,hash263 in [(0x6808,0x685a,'head263','778d6888ba904aef937b9c94bae898e46af6f9650dad92376d9632606a7e6e35'),(0x6887,0x6a53,'directory263','cdf4182fb77e95fcf2e1099750a6714d9510e34d5d7e4fd3b47ca195899054fc')]:
 old263=a258[start263-0x4000:end263-0x4000]
 assert h(old263)==hash263 and g263[label263]==start263
 patch(a258,start263,old263,(O/(label263+'.bin')).read_bytes())
patch(er263,0xee81,'110c00cdf3eed0',b'\xcd'+word(g263['selected263'])+bytes([0xc8,0,0,0]),0xc000)
(bin/'gp/gperr.bin').write_bytes(er263)
sy.update({'gate263.'+k:v for k,v in g263.items()})
pl[off258:off258+sizes[13]]=a258

# A single 16K private helper. Append the 262 mixed routines before
# the saved loader. Tag scratch is now separate at B789..B7DB.
assert h(fast262)=='44ab8bab7593772dc404bc8d8289d24f8794cce3c58742fab49eee9a67d14892'
io263=install('fast263',['loops263.inc','extra263.inc','quiet263.inc'])
prefix263=(O/'fast263.bin').read_bytes()
for key263 in ('gate258','return258','test258','guestBit258','drop258'):
 assert io263[key263]==io260[key263]
assert len(prefix263)==io263['end258']-0x8000<=0x2f89
assert io263['auxEnd263']<=0x6800 and io263['boostEnd']<=0x6c6f
assert prefix263[:0x285]==fast260[:0x285] and prefix263[0x380:0x800]==fast260[0x380:0x800]
assert prefix263.count(sig262)==1 and 0xb000+0x6c70-0x6609<=0xb789 and 0xb789+0x53<=0xc000
code263=(S/'fast262.asm').read_text()
assert code263.count('ORG #a392')==code263.count('#af89')==1
(O/'resident263.asm').write_text(code263.replace('ORG #a392','ORG #a764').replace('#af89','#b000').replace('fast262.bin','resident263.bin'))
ix263=asm(O,'resident263')
assert ix263['test262']==io263['end258']==0xa764 and ix263['end262']<=0xb000
for mod263 in ('One','Two'):
 assert ix263[mod263+'.localEnd262']==x262[mod263+'.localEnd262']
fast263=bytearray(prefix263)+(O/'resident263.bin').read_bytes()
assert len(fast263)==ix263['end262']-0x8000<=0x3000
patch(fast263,prefix263.index(sig262)+1,word(io260['test258']),word(ix263['test262']),0)
for p in (0x621b,0x6229):patch(a258,p,word(len(fast262)),word(len(fast263)))
patch(a258,0x77e4,word((-sum(fast262))&65535),word((-sum(fast263))&65535))
(bin/'gp/gpay249.bin').write_bytes(fast263)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay263.'+k:v for k,v in io263.items() if k.endswith('263')})
sy.update({'res263.'+k:v for k,v in ix263.items() if k.endswith('262')})
