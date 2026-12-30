if stage>=228:exec((S/'wide.inc.py').read_text())
sizes[0]=len(moon)
raw=pl
pl=moon+pl[old[0]:sum(old[:2])]+gs+pl[sum(old[:3]):]
assert sum(sizes)==len(pl) and len(pl)//16384==len(raw)//16384
for i in range(1,len(old)):
 if i!=2:assert pl[sum(sizes[:i]):sum(sizes[:i+1])]==raw[sum(old[:i]):sum(old[:i+1])]
if stage>=226:
 sy.update(install('stack'))
 for addr,fn,expected in [(0x897,'timeentry','c35d3fcd313e'),(0x8b7,'timeexit','3eff3c0938fced4201f62f048138fceb70eb13c6'),(0x3f5d,'timebody','ed53b508f5c5d5e5dde5fde50efbcd05003a8e35bc2005cd8bb818053e14cd553521400822db08fde1dde1e1d1c1f1c9')]:
  assert gp[addr-256:addr-256+len(expected)//2]==bytes.fromhex(expected)
  plug(gp,addr,fn,256)
 start=sum(sizes[:5])
 vgm=pl[start:start+sizes[5]]
 vs=install('vgm')
 sy.update(vs)
 for addr,fn in [(0x4345,'vresult'),(0x7f31,'scan'),(0x41d9,'gate'),(0x4366,'vchip'),(0x43b8,'vsecond'),(0x7dd4,'dispatch')]:plug(vgm,addr,fn)
 hook(vgm,0x4125,'2a5076',vs['reset'])
 for a in (0x7356,0x7d8d):
  patch(vgm,a,'c101',word(0x8000-0x7d70))
 pl[start:start+sizes[5]]=vgm
if stage>=227:
 start=sum(sizes[:13])
 ay=pl[start:start+sizes[13]]
 ar=install('ay')
 sy.update(ar)
 assert ay[0x2100:0x2200]==bytes(4 if i%8!=6 else 8 if 64<=i<128 else 11 for i in range(256))
 assert ay[0x1400:0x1500]==bytes(256)
 for a in (0x4e7a,0x4eb4,0x7ae0,0x7b18):patch(ay,a,'16546277',b'\xcd'+word(ar['two'])+b'\0')
 for a in (0x4f4f,0x4f82,0x4ff8,0x501a,0x503c,0x5070):hook(ay,a,'265477',ar['one'])
 patch(ay,0x4734,'2661fd7c96',b'\xcd'+word(ar['cb'])+bytes(2))
 hook(ay,0x40c3,'22a353',ar['init'])
 hook(ay,0x6c86,'cd0966',ar['link'])
 hook(ay,0x74d6,'cda775',ar['pause'])
 hook(ay,0x78ca,'cd3b41',ar['notify'])
 hook(ay,0x7072,'cd370b',ar['newSong'])
 hook(ay,0x4232,'01fdff',ar['stop'])
 hook(ay,0x4521,'7a326c',ar['index'],0xc3)
 for adr,val in [(0x4512,'3effed79'),(0x8045,'cdf17f00')]:patch(ay,adr,val,b'\xcd'+word(ar['send'])+b'\0')
 patch(ay,0x4396,'2943',word(ar['help']))
 patch(ay,0x42ea,bytes(ay[0x2ea:0x2fd]),b'Chips: 1 x AY/YM'.ljust(19,b'\0'))
 for addr,fn in [(0x42a1,'aylabel'),(0x5400,'ay54'),(0x6100,'ay61'),(0x4308,'ayinfo')]:plug(ay,addr,fn)
 pl[start:start+sizes[13]]=ay
if stage>=230:
 # Keep 220's drive-aware BDOS wrapper AND the host API range invariant.
 # The PCM plugins require the function pointer itself in the resident
 # 4000-7FFF page. A tail jump does not create an extra return address.
 start=sum(sizes[:12])
 ym=pl[start:start+sizes[12]]
 assert len(ym)==16269 and h(ym)=='7e25d2c37d1cca2cb5442befa2a5ed03c8dc61b10be322fff03a7dd45ef82b83'
 assert gp[0xe15-0x100:0xe23-0x100].hex()=='f579fe432808fee82804f1c3d648'
 assert ym[0x8d6:0x8e2]==bytes.fromhex('dde5fde5cd0500fde1dde1c9')
 assert ym[0x8e2:0x900]==bytes.fromhex('3a1575fe3221aa21117932280621203d1166783e01c90000000000000000')
 assert ym[0xb8f:0xb8f+2]==word(0x162)
 assert all(word(i) not in ym for i in range(0x48f8,0x48fb))
 patch(ym,0x48f8,'000000',bytes([0xc3])+word(0xe15))
 patch(ym,0x4bb1,word(0xe15),word(0x48f8))
 sy['ymPcmBdos']=0x48f8
 # A PCM module publishes the final frame in 751A on return. A new
 # YMT/MIX needs the exact same initial position as the ordinary 45FD
 # route before GP paints its progress and the helper verifies all cells.
 # Only the PCM success path returns here. HL=1, A=0, flags as before.
 assert ym[0x37f6:0x3804]==bytes.fromhex('c3db7b0000000000000079fe7828')
 assert all(word(i) not in ym for i in range(0x77f9,0x77fd))
 assert ym[0x977:0x980]==bytes.fromhex('cd436dcd a541cd376b')
 patch(ym,0x4980,'210100afc9',bytes.fromhex('afc3f97700'))
 patch(ym,0x77f9,bytes(7),bytes.fromhex('676f221a7523c9'))
 sy['ymPcmFrameReset']=0x77f9
 assert ym[0x76b:0x792]==b'Info: software YM timing (experimental)'
 assert ym[0x7e2:0x800]==bytes(30) and ym[0x9db:0x9f4].hex()=='af32a575e5d52a1675112c01ed52200621e248223345d1e1c9'
 assert all(word(i) not in ym for i in [0x476b,0x47e3,*range(0x49db,0x49f4)])
 yt=install('ympcm')
 for addr,fn in [(0x49db,'typed'),(0x476b,'tracker'),(0x47e3,'mixtext')]:plug(ym,addr,fn)
 assert ym[0xaf2:0xafe]==b'MIX1YMT1YMT2' and ym[0xad1:0xad3]==bytes([6,3])
 patch(ym,0x4ae3,'79c1b7280410e9180137',(O/'versionym.bin').read_bytes())
 sy.update(yt)
 assert ym[0x7de:0x7e3]==b' MHz\0' and ym[0x3bed:0x3bf5]==bytes.fromhex('21de47010500edb0')
 pl[start:start+sizes[12]]=ym
 # Info only. The FUR driver starts its string with "FUR / ". Replace
 # those six bytes with "Tick: " in place instead of reading beyond the
 # current write pointer into leftover data from another track.
 err=bytearray((bin/'gp/gperr.bin').read_bytes())
 assert h(err)=='daf991d988677497013336194d74e3d76954d2f6e62d494cc9fe16e195691d20'
 assert err[0x14a8:0x14af]==b'FUR / \0' and err[0x13fe:0x1405]==b'Tick: \0'
 # LD HL,Tick / LD DE,infoBuffer / LD BC,6 / LDIR / RET.
 patch(err,0xd14a,'21d9d511acd6013b00edb021fed3cd61d121acd6c3bfd1',bytes.fromhex('21fed311d3d5010600edb0c9').ljust(23,b'\0'),0xc000)
 # The normalizer missed TFD. Point the TFE-only check to the other
 # exact "tfe" string. The existing tfmtfctfd list still starts at D414.
 assert err[0x1d1b:0x1d1f]==b'tfe\0' and err.count(word(0xd410))==1
 patch(err,0xd0f2,word(0xd410),word(0xdd1b),0xc000)
 patch(err,0xd410,b'tfe\0tfmtfctfd\0',b'\0tfetfmtfctfd\0',0xc000)
 patch(err,0xd7f2,word(0xdd15),word(0xd411),0xc000)
 (bin/'gp/gperr.bin').write_bytes(err)
for level in (*range(232,274+1),stage):
 exec(compile(rd(S/f"patch{level}.py"),str(S/f"patch{level}.py"),"exec"))
assert sum(sizes)==len(pl)
tables=[i for i in range(len(gp)-len(old)*3) if all(gp[i+j*3:i+j*3+2]==word(n) for j,n in enumerate(old))]
assert len(tables)==1
patch(gp,tables[0],word(old[0]),word(sizes[0]),0)
if stage>=228:patch(gp,tables[0]+6,word(old[2]),word(sizes[2]),0)
if stage>=239: patch(gp,tables[0]+60,word(old[20]),word(sizes[20]),0)
if stage>=249:patch(gp,tables[0]+39,word(old[13]),word(sizes[13]),0)
if stage>=255:patch(gp,tables[0]+18,word(old[6]),word(sizes[6]),0)
def checklen(n):
 return b'\x01'+word(n&65535)+bytes.fromhex('b7ed42211d0dc021')+word(n>>16)+bytes.fromhex('ed52')
assert gp.count(checklen(len(raw)))==1
total=gp.index(checklen(len(raw)))
patch(gp,total,checklen(len(raw)),checklen(len(pl)),0)
pack=O/'pack';src=pack/'startup.bin'
assert sha(src)=='c5285b08312f18a6baad3cf46239e63d4565ae581fc4c66d1e92199641340c9c'
title=titles[stage]
boot=src.read_bytes();old=b'OmniPlayer 223 PSG TS TEST'.ljust(30)
assert boot.count(old)==1
boot=bank_start276(boot)
# The startup label is 30 bytes including the product name.
screen_title=title.removesuffix(' TEST') if stage in (270,271) else title
label_bytes=('OmniPlayer '+screen_title).encode()
assert len(label_bytes)<=len(old)
src.write_bytes(boot.replace(old,label_bytes.ljust(len(old))))
subprocess.run([zx0_exe,'-f',str(src),str(pack/'f002_startup.zx0')],capture_output=True,check=True)
asm(pack,'f000_unpack')
lo,hi=js(pack/'config.json')
payload=(pack/'unpack.bin').read_bytes()
assert (lo,hi)==(0x12eb-256,0x34f3-256) and len(payload)<=hi-lo
assert gp[lo:hi]==(S/'unpack224.bin').read_bytes().ljust(hi-lo,b'\0')
gp[lo:hi]=payload.ljust(hi-lo,b'\0')
for n,data in [('gp.com',gp),('gp/gp.plr',pl),('gp/gpui.bin',ui)]:
 if n!='gp/gp.plr':assert len(data)==(base/'bin'/n).stat().st_size
 (bin/n).write_bytes(data)
files=hashes(bin);diff=sorted(n for n,v in files.items() if v!=B['files'].get(n))
added=['gp/gpwide.bin'] if stage>=228 else []
if stage>=239:added.append('gp/gpmtfe.bin')
if stage>=249:added.append('gp/gpay249.bin')
if stage>=234:diff_extra=['gp/gptime.bin']
else:diff_extra=[]
if stage>=237:diff_extra.append("gp/gpcat.bin")
assert diff==sorted(diff_extra+['gp.com','gp/gp.plr','gp/gpui.bin']+added+(['gp/gperr.bin'] if stage>=230 else [])) and files.keys()==set(B['files'])|set(added)
out=dict(build=title,base='224',files=files,player_sizes=sizes,changed_files=diff,after13=dict(symbols=sy,player_table=tables[0],size_test=total,startup_range=[lo,hi],packed=len(payload),base_metadata=sha(base/'BUILD.json')))
# Preserve the reference manifest's CRLF on every host.
(O/'BUILD.json').write_text(json.dumps(out,indent=2),encoding='utf-8',newline='\r\n')
