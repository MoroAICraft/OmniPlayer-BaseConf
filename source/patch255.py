# BaseConf only. Check complete preimages including all displaced bytes.
for idx,now,guard,readVar,digest in [
 (3,0x5791,0x4960,0x49d6,'6c40ac06a3984378741c22ec9bd8c868befb9ff44ec6353dcf616b6ca87a38d3'),
 (4,0x5512,0x5cb9,0x5d2b,'4a6f4155f4ef5f5c72510e37f8a7660ee615a015f82510fa39f4a5193d0978d9')]:
 start=sum(sizes[:idx])
 md=pl[start:start+sizes[idx]]
 assert h(md)==digest
 state=now+0x306
 writer=now+0x24
 finish=now+0x7e
 layout=dict(now=now,guard=guard,readVar=readVar,state=state,writer=writer,finish=finish,initial=finish+0x2b)
 layoutfile=''.join(f'{k} equ {v}\n' for k,v in layout.items())
 (O/'layout255.inc').write_text(layoutfile)
 (O/f'layout{idx}255.inc').write_text(layoutfile)
 shutil.copy2(S/'map255.asm',O/f'map{idx}255.asm')
 tm=asm(O,f'map{idx}255')
 assert md[writer-0x4000:writer-0x4000+3]==b'\xc3'+word(guard)
 assert tm['match255']==guard and tm['guardEnd255']<=readVar
 assert tm['append255']==finish+0x48
 patch(md,now+18,b'\x21'+word(state+69),b'\x21'+word(state+80))
 hook(md,writer+36,'c9ed53',tm['index255'],0xc3)
 for piece in ('match255','cmp255','index255'):
  plug(md,tm[piece],piece)
 if idx==3:
  assert md[0x14bb:0x14be]==bytes.fromhex('c3a749')
  assert md[0x9a7:0x9c1]==pl[start+0x9a7:start+0x9c1]
 plug(md,tm['append255'],'append255')
 sy.update({f'time255.{idx}.'+k:v for k,v in tm.items()})
 if idx==4:
  pa=install('pt255')
  assert pa['gate255']==0x5fc9 and pa['gateEnd255']<=0x6004
  plug(md,pa['pos255'],'pos255')
  plug(md,pa['gate255'],'gate255')
  hook(md,0x6236,'d25b41',pa['gate255'],0xd2)
  sy.update({k:v for k,v in pa.items() if k.endswith('255')})
 pl[start:start+sizes[idx]]=md
start=sum(sizes[:6])
saamd=pl[start:start+sizes[6]]
assert h(saamd)=='5dcc949f3cc25dc7862e00e6e315c78d70f7b6d504b82f483f3e10ae87a3430d'
sa=install('saa255')
assert sa['leave255']==len(saamd)+0x4000 and sa['limit255']<=0x4c00
hook(saamd,0x41a7,'161c3e',sa['leave255'],0xc3)
hook(saamd,0x4639,'cd3248',sa['reset255'])
saamd+=(O/'saaoff255.bin').read_bytes()
assert len(saamd)==sa['limit255']-0x4000
pl[start:start+sizes[6]]=saamd
sizes[6]=len(saamd)
sy.update({k:v for k,v in sa.items() if k.endswith('255')})
