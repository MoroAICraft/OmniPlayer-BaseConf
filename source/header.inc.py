from pathlib import Path
import sys, subprocess, hashlib, re, json, shutil
S=Path(__file__).resolve().parent
W=S.parent
rd=lambda p:p.read_text(encoding="utf-8-sig")
js=lambda p: json.loads(rd(p))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
h=lambda a:hashlib.sha256(a).hexdigest()
assert __debug__ and len(sys.argv)==2 and re.fullmatch('[a-zA-Z0-9_]+',sys.argv[1])
# Resolve the tools before changing the assembler's working directory.
import os

def executable(variable, default):
    name = os.environ.get(variable) or default
    found = shutil.which(name)
    if not found:
        raise SystemExit(f"Cannot find {name}. Set {variable} to the executable path.")
    return str(Path(found).resolve())

if (W / sys.argv[1]).exists() or (W / sys.argv[1]).is_symlink():
    raise SystemExit("Output already exists. Choose a new folder name.")
sjasmplus_exe = executable('SJASMPLUS', 'sjasmplus')
zx0_exe = executable('ZX0', 'zx0')
base=S/'base224'
assert sha(base/'BUILD.json')=='e142ac085e0afebfcd04ccc7bb685cb110cf527c8f11db4a19f248868d7089d4'
B=js(base/'BUILD.json')
def hashes(folder):
 return {p.relative_to(folder).as_posix():sha(p) for p in sorted(folder.rglob('*')) if p.is_file()}
assert hashes(base/'bin')==B['files']
O=W/sys.argv[1]
assert O.resolve().parent==W and not O.exists()
O.mkdir()
shutil.copytree(base/'bin',O/'bin')
shutil.copytree(S/'pack',O/'pack')
assert sha(S/'options222.bin')=='e407b297787ae42c630ce5bdef0d5dcde97d061c59e1f400776ac9a5b4c4a612'
shutil.copy2(S/'options222.bin',O/'options222.bin')
def asm(directory,name):
 p=subprocess.run([sjasmplus_exe,'--nologo','--sym='+name+'.sym','--lst='+name+'.lst',name+'.asm'],cwd=directory,capture_output=True)
 (directory/(name+'.log')).write_bytes(p.stdout+p.stderr)
 if p.returncode:raise RuntimeError((p.stdout+p.stderr).decode(errors='replace')[-1300:])
 return {n:int(v,16) for n,v in re.findall(r'^(.*?): EQU 0x([A-Fa-f0-9]+)',(directory/(name+'.sym')).read_text(),re.M)}
def word(x):return x.to_bytes(2,'little')
def patch(raw,adr,old,new,start=0x4000):
 i=adr-start;old=bytes.fromhex(old) if isinstance(old,str) else old
 assert i>=0 and raw[i:i+len(old)]==old and len(new)==len(old),(hex(adr),raw[i:i+len(old)].hex(),old.hex())
 raw[i:i+len(old)]=new

bin=O/'bin'; gp=bytearray((bin/'gp.com').read_bytes()); pl=bytearray((bin/'gp/gp.plr').read_bytes())
old=B['player_sizes'];sizes=old.copy()
assert sum(old)==len(pl) and old[:3]==[29319,16384,9441]
moon=pl[:old[0]];gs=pl[sum(old[:2]):sum(old[:3])];ui=bytearray((bin/'gp/gpui.bin').read_bytes())
