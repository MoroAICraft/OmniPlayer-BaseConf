# Reuse the shipped BaseConf engine, including 208's index/Cancel fixes.
# Its 4000 window may move during decompression only. No TS memory map.
a20=sum(sizes[:20]); end20=a20+sizes[20]
mixed=pl[a20:end20]
assert h(mixed)=='b30786223963139075964aa09ecbf0886edb9ed36a57fdc8f828482ec121fe28'
assert sha(bin/'gp/gpmtc.bin')=='92d906a0aed8c9cfad04f4fee95d883da82144f3389776c594ef9963e66fcf85'
a7=sum(sizes[:7])+0x4000
engine=pl[a7:a7+16384]
assert h(engine)=='a8436f812212409d52c315e44a6599bd91e4e48dfd3ad5b4315dc87f3f45bb6c'
x239=install('mtc239',['abi239.inc'])
bridge=(O/'bank239.bin').read_bytes()
assert not any(engine[0x2d80:0x3000]) and not any(engine[0x3e00:])
patch(engine,0xad80,bytes(len(bridge)),bridge,0x8000)
# Use the SDCC scalar register writers instead of the standalone packet
# queue. Keep the original order of all pitch, instrument and level writes.
for adr,oldbytes,target in [(0x8c12,'c3466d',0x8a4f),(0x8c18,'c3ab6d',0x89b0),(0x949f,'c3a96c',0x83ae),(0x8d84,'c35e6e',0x8d87),(0x94ab,'c3266e',x239['write239']),(0xa238,'0e43cd',x239['source239'])]:
 hook(engine,adr,oldbytes,target,0xc3,0x8000)
patch(engine,0x94ae,'c33475',b'\xc9\0\0',0x8000)
for i,n in [(2,4),(8,0),(14,2),(108,0),(112,0),(117,2),(121,2),(222,4)]:
 patch(engine,0xa800+i,word(0x7764+n),word(x239['timeE']+n),0x8000)
(bin/'gp/gpmtfe.bin').write_bytes(engine)
mixed+=(O/'extra239.bin').read_bytes()
assert x239['end239']==0x4000+len(mixed)<=0x7da0
for addr,was,name,op in [
 (0x71d0,'cd445a','start239',0xcd),(0x6366,'3e0218','scan239',0xc3),
 (0x58d5,'ca2564','parts239',0xca),(0x666e,'cd0080','init239',0xcd),
 (0x652b,'cd3a66','prepare239',0xc3),(0x65a3,'cdb760','rewind239',0xcd),
 (0x696f,'cd3a66','mixed239',0xc3),(0x71be,'cd4d75','free239',0xcd),
 (0x658a,'2ab562','length239',0xcd),(0x6610,'210d70','ui239',0xcd)]:
 hook(mixed,addr,was,x239[name],op)
patch(mixed,0x7045,'d76f',word(x239['info239']))
patch(mixed,x239['checkE']+1,'0000',word(sum(engine)&65535))
pl[a20:end20]=mixed
sizes[20]=len(mixed)
sy.update({'mix.'+k:v for k,v in x239.items()})
