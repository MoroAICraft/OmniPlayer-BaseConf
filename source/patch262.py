# BaseConf only. Keep the 261 launch contract and all older overlays.
assert h(a258)=='20d844aa4bc741b40f12c19e9e00ce75a7f221ae411eb2470312b19616f183ef'
for addr,n in [('test258',0x8852),('return258',0x829f),('end258',0xa392),('guestBit258',0x6c6f)]:
 assert io260[addr]==n
for p,t in [(0x720d,'c35a7b'),(0x723d,'c30a7c'),(0x730b,'c34a7b'),(0x7210,'c3a549'),(0x7b5a,'d9080d08d9c31547'),(0x4715,'fd2c1a'),(0x65af,'cd7e65'),(0x5d00,'c3bf56'),(0x56a3,'11000c')]:
 expect258(p,t)
assert jump258[0x720e]==0x7b5a and len(fast260)==0x2392
# Runs of exact Z80 instructions. ".." = one live operand. The L handler
# of the second loop is never fused and is skipped by an explicit count.
def pattern262(hexcode):
 buf=bytearray()
 for n,chunk in enumerate(hexcode.split('..')):
  val=bytes.fromhex(chunk)
  assert 0<len(val)<255
  buf+=bytes([len(val)])+val
 buf+=bytes(1)
 return ' db '+','.join(map(str,buf))+'\n'
ma262=pattern262('0d285915283e1d28232528082d28bb000010ed'+
 'c926..3e..d3fe3e..3dc25c87afd3fe3e..3dc26587c34c87'+
 '1e..3e..d3fe3e..3dc27487afd3fe3e..3dc27d87c34987'+
 '16..3e..d3fe3e..3dc28c87afd3fe3e..3dc29587c34687'+
 '0e..3e..d3fe3e..3dc2a487afd3fe3e..3dc2ad87c34387')
mr262=pattern262('0dc2bca53e..d3fe0e..3e..3dc2afa5afd3fe3e..3dc2b8a5'+
 '15c2d5a53e..d3fe16..3e..3dc2c8a5afd3fe3e..3dc2d1a5'+
 '1dc2eea53e..d3fe1e..3e..3dc2e1a5afd3fe3e..3dc2eaa5'+
 '25c207a63e..d3fe26..3e..3dc2faa5afd3fe3e..3dc203a6'+
 '78e601ca10a61094c92dc22fa6')
mt262=pattern262('3e..3d3230a6c20da6')
(O/'signatures262.inc').write_text(' IF !second262\nmaskA262:\n'+ma262+' ELSE\nmaskR262:\n'+mr262+'tailR262:\n'+mt262+' ENDIF\n')
x262=install('fast262',['mix262.inc'])
fast262=bytearray(fast260)+(O/'fast262.bin').read_bytes()
assert x262['test262']==0xa392 and len(fast262)==x262['end262']-0x8000<=0x2f89
assert max(x262[k+'.localEnd262'] for k in ['One','Two'])<=0x6c6f
sig262=bytes.fromhex('cd52882a0068113a00')
assert fast260.count(sig262)==1
patch(fast262,fast260.index(sig262)+1,word(io260['test258']),word(x262['test262']),0)
for p in (0x621b,0x6229):patch(a258,p,word(len(fast260)),word(len(fast262)))
patch(a258,0x77e4,word((-sum(fast260))&65535),word((-sum(fast262))&65535))
(bin/'gp/gpay249.bin').write_bytes(fast262)
pl[off258:off258+sizes[13]]=a258
sy.update({'ay262.'+k:v for k,v in x262.items() if k.endswith('262')})

# Release only the constant-gated, continuously repeating envelope into
# the fixed ramp. No entry to the replaced label code except fallthrough.
expect258(0x6ecd,'cd856fe13333d5113c00cd856f4d')
assert h(a258[0x2edb:0x2f44])=='b4d0ca7fe6790a30526091d70f5505732ce79af417aa98d3f66e68dd3d8e50c6'
for i in range(0x6ed0,0x6f44):
 for op in (0x01,0x11,0x21,0xc3,0xcd,0xca,0xc2,0xda,0xd2):
  assert bytes([op])+word(i) not in a258
expect258(0x6ff2,'e61f3dfe0f300806bfed7906ffb2571c')
expect258(0x6f44,'2140783600')
xenv262=install('env262')
patch(a258,0x6ed0,a258[0x2ed0:0x2f44],(O/'label262.bin').read_bytes())
patch(a258,0x6ff5,'fe0f3008',b'\xc3'+word(xenv262['env262'])+b'\x00')
pl[off258:off258+sizes[13]]=a258
sy.update(xenv262)

# Identity of the pair tested together, including the return gate.
assert len(a258)==sizes[13]
assert h(a258)=='43799d56b564e5ffa68edf3a0b9d4ad0c08958b90c0b8a57fda96292afae7b3f'
assert h(fast262)=='44ab8bab7593772dc404bc8d8289d24f8794cce3c58742fab49eee9a67d14892'
