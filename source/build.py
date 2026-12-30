from pathlib import Path
import sys
S=Path(__file__).resolve().parent
# Only this candidate has a reference file set in this checkout.
if not __debug__:
    raise SystemExit("Run Python without -O. This build requires assertions.")
if len(sys.argv) != 2 or not sys.argv[1].isascii() or not sys.argv[1].replace('_', 'a').isalnum():
    raise SystemExit("Usage: python -B source/build.py build  (new folder name, letters/digits/_)")
stage=276
exec((S/'header.inc.py').read_text())
def install(name,extra=()):
 for n in (name+'.asm',*extra):shutil.copy2(S/n,O/n)
 return asm(O,name)
def plug(raw,adr,n,start=0x4000):
 a=(O/(n+'.bin')).read_bytes()
 at=adr-start
 patch(raw,adr,raw[at:at+len(a)],a,start)
def hook(raw,adr,expected,label,kind=0xcd,start=0x4000):
 patch(raw,adr,expected,bytes([kind])+word(label),start)
rates=bytearray()
for bpm in range(32,256):
 d=2736*bpm*(4 if bpm<125 else 1)
 q=(84672000*256+d//2)//d
 assert 0<q<65536
 rates.extend([q%256,256-(q//256)])
(O/'rates.bin').write_bytes(rates)
(O/'modstage.inc').write_text((S/'modwave.inc').read_text() if stage>=228 else '')
sy=install("sresident" ,["supload.inc","sram.inc","stimer.inc"])
assert sy['image']==len(moon)+0x4000 and sy['beginLoad']==0x7927
moon+=(O/'resident.bin').read_bytes()
assert len(moon)==sy['residentEnd']-0x7640+0x6fa0
patch(moon,0xaf9b,'e702',word(sy['residentEnd']-0x7640))
assert h(moon[0x1569:0x1696])=='38ecc56173a30bac9a6baa4742e13364942d4820f99db567ae9e0ed69b7b1dd0'
plug(moon,0x5569,'upload')
hook(moon,0x5493,'3aaf6f',sy['beginLoad'])
hook(moon,0x54cb,'cdd76b',sy['select12d'])
hook(moon,0x6ed7,'c42254',sy['refill12d'],0xc4)
hook(moon,0x56ca,'cd185d',sy['tune12d'])
hook(moon,0x5b7a,'af2160',sy['wrap'],0xc3)
patch(moon,0x5714,'e0',b'\xdf')
for addr in (0x52e0,0x4633):hook(moon,addr,'cd5f44',sy['ram7'])
for addr,label in [(0x4890,'limit_mod7'),(0x5541,'limit_s3m7')]:hook(moon,addr,'cd0045',sy[label])
for addr in (0x5321,0x5919,0x6dcd):patch(moon,addr,'804f',word(sy['setBpm']))
hook(moon,0x6f04,'c3ae4f',sy['stepBpm'],0xc3)
sc=install("sclock")
sy.update(sc)
for adr,name in [(0x9a7c,'init'),(0x9898,'call'),(0x9d25,'div'),(0x9cb3,'clock'),(0x9b67,'cell'),(0x9b90,'pay'),(0xa2a6,'round'),(0x9d7a,'tail'),(0xa314,'progress')]:
 plug(ui,adr,name,0x8000)
patch(ui,0xa06a,'c3739d',b'\xc9\0\0',0x8000)
if stage>=228:
 for adr,was,n in [(0x49a4,'cdc243','prepareWaves'),(0x493f,'cd3e45','saveWaves'),(0x4a92,'c90000','rememberMod9'),(0x4d6d,'fd7e01','newWave12a')]:
  hook(moon,adr,was,sy[n],0xc3 if adr in (0x4a92,0x4d6d) else 0xcd)
 patch(moon,0x48ea,'dde5fde5cd7c61',b'\xcd'+word(sy['moreData'])+bytes(4))
if stage>=231:exec((S/'patch231.py').read_text())
titles={276:"276 FINAL"}
exec((S/'footer.inc.py').read_text())
print(title,O.name,len(payload),sizes,files['gp/gp.plr'])
