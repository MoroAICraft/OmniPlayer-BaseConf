out=O
exec((S/"levels.inc.py").read_text())
for name,sig in [('gsneo','96a668f8d8ce09adf3ab2146d9ba9b7111de032a5522767077ba3bdcdd3d9124'),('gspan','bd02ae27dba8a3e9af57aee649cdfe3bd6d93de82b37915e1af323cc6adbd202')]:
 if name=='gsneo':shutil.copy2(S/'mixpan12e.inc',O/'mixpan12e.inc')
 txt=('    DEFINE ACK248 1\n' if stage>=248 else '')+(S/'gsneo.asm').read_text()
 if name=='gspan':txt=txt.replace('    org #4000','    DEFINE PAN12E 1\n    org #4000',1)
 (O/(name+'.asm')).write_text(txt+'\n    SAVEBIN "'+name+'.bin",#4000,tail12-#4000\n')
 board=asm(O,name)
 refboard=bytearray((O/(name+'.bin')).read_bytes())
 if stage>=248:
  # Recover the two pre-248 byte ranges in a verification copy only.
  # The instruction addresses, IRQ and mixer are still pinned byte for byte.
  gate=board['await248']
  assert board['launch']==0x4350 and gate==board['finish']
  assert board['endAck248']<=0x4eff
  patch(refboard,0x4353,b'\xcd'+word(gate)+b'\0',bytes.fromhex('060010fe'))
  seq=bytes.fromhex('010000db041f38080b78b120f6c3')+word(board['reject'])+bytes.fromhex('db01fe37c2')+word(board['abort'])+bytes.fromhex('d305c9')
  assert board['endAck248']==gate+len(seq)
  patch(refboard,gate,seq,bytes(len(seq)))
 assert h(refboard)==sig
(O/'version.inc').write_text('VERSION equ '+str(stage)+'\n')
# Pinned MOD interpreter. Relocate only the listed word operands
# and high bytes. No change to the OPL4 driver used by other formats.
tracker=bytearray(0xd00)
for a,e in [(0x46e1,0x4784),(0x49a9,0x4fb9),(0x4ffa,0x504c),(0x51c9,0x52a5)]:tracker[a-0x4600:e-0x4600]=pl[a-0x4000:e-0x4000]
tracker[:24]=pl[0x5fc:0x614]
refs="""46e2 46e9 46fd 4710 4713 4724 4732 473a 4740 4747 4755 4775 49d9 49fe 4a01 4a73 4a78 4a84 4a8d 4a90 4a9c 4aa2 4aaa 4abe 4b12 4b21 4b2a 4b3b 4b3e 4b44 4b47 4b4a 4b4d 4b50 4b53 4b56 4b59 4b8f 4ba8 4bb7 4bc7 4be0 4be5 4be8 4beb 4bee 4bf1 4bf4 4bf7 4bfa 4c03 4c06 4c0c 4c0f 4c27 4c37 4c45 4c4e 4c51 4c54 4c57 4c5a 4c5d 4c6c 4c74 4c8a 4c93 4caa 4cb3 4cbc 4cbf 4ce5 4cfa 4d07 4d4c 4d53 4d62 4d6b 4d78 4d93 4db9 4dde 4dfe 4e13 4e42 4e62 4e84 4eac 4ecf 4f03 4f27 51d3"""
for a in [int(x,16)-0x4600 for x in refs.split()]:
 v=int.from_bytes(tracker[a:a+2],'little')
 assert 0x45fc<=v<0x52a5
 tracker[a:a+2]=word(0xb000 if v==0x45fc else v+0x6a00)
for adr in [0x4dae,0x4e55,0x4e9f]:
 patch(tracker,adr,'50',b'\xba',0x4600)
(O/'tracker.bin').write_bytes(tracker)
(O/'gsfoot.bin').write_bytes(gs[0x13a6:0x13b7])
wy=install('wide',['host.inc','panner.inc','common.inc','four.inc','info.inc','prepan.inc','panflag.asm'])
for a,k in [(0x4a0f,'ptr'),(0x4a69,'ptr')]:
 patch(tracker,a,word(0x436c),word(wy[k]),0x4600)
assert tracker[0x76d:0x774].hex()=='fd7e01fdbe02c8'
for a in [0x49d5,0x4f05,0x4fae,0x4f62]:tracker[a-0x4600]=0xc9
for a in [0x4a17,0x4a1e,0x4a25,0x4a41]:
 patch(tracker,a,'c40943',bytes(3),0x4600)
for a,k in [(0x49a9,'nextorder'),(0x49f5,'row11'),(0x4f18,'pitch11'),(0x4f4f,'gain11'),(0x4f74,'note11'),(0x4a92,'remember9'),(0x4cd0,'loop10'),(0x4f80,'bpm10'),(0x4c67,'jump10')]:
 i=a-0x4600
 tracker[i:i+3]=bytes([0xcd if a==0x4c67 else 0xc3])+word(wy[k])
if stage>=248:
 # Absolute operands in the pinned tracker. Include IX (row) and IY (channel).
 # Never scan data for possible references or modify the OPL4 tracker.
 assert wy['modDelta']==0xa00 and wy['modState']==0x7bb1
 operands={
  0x71b1:[0xb108,0xb170,0xb3e9,0xb412],0x71b9:[0xb3b5],
  0x71ba:[0xb3d3,0xb3dc,0xb408],0x71bb:[0xb15c,0xb165,0xb4b5,0xb618],
  0x71bc:[0xb0f2,0xb0f9,0xb5d6],0x71bd:[0xb0ec,0xb4ad],
  0x71be:[0xb0e5,0xb0ef,0xb159,0xb4b0,0xb660,0xb66f,0xb6c6],
  0x71bf:[0xb105,0xb16d],0x73b7:[0xb101,0xb169,0xb40c]}
 for addr,locations in operands.items():
  for loc in locations:patch(tracker,loc,word(addr),word(addr+wy['modDelta']),0xb000)
(O/'tracker.bin').write_bytes(tracker)
assert asm(O,'wide')==wy
if stage>=229:
 data=(O/'gspan.bin').read_bytes().ljust(4096,bytes(1))+(O/'panlut.bin').read_bytes()
 assert len(data)==8192 and (O/'gpwide.bin').stat().st_size==16384
 with (O/'gpwide.bin').open('ab') as outp:outp.write(data)
sy.update(wy)
for a,s0,k,op in [(0x432f,'e5cdf4','boot',0xc3),(0x4009,'c34c47','leave',0xc3),(0x5a35,'cd7147','run',0xcd),(0x401c,'c34844','toggle',0xc3)]:
 hook(gs,a,s0,wy[k],op)
assert gs[0x13ff:0x141e]==b'Info: 4 channels / GS firmware\0'
assert gs.count(word(0x53ff))==1 and gs[0x139f:0x13a1]==word(0x53ff)
plug(gs,0x53ff,'fields')
hook(gs,0x4414,'229353',wy['render'])
for a in (0x4401,0x4491):patch(gs,a,'a453',word(wy['state']))
for a in (0x4420,0x4495):patch(gs,a,'7153',word(wy['window']))
gs+=(O/'wideboot.bin').read_bytes()
sizes[2]=len(gs)
assert len(gs)==wy['bootend']-0x4000
shutil.copy2(O/'gpwide.bin',bin/'gp/gpwide.bin')
