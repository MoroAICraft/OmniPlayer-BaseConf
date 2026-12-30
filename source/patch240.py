# Extend only the BaseConf MP3 decoder. Keep 235's UI entry and state.
start2=sum(sizes[:2])
end2=start2+sizes[2]
audio240=pl[start2:end2]
assert sy['end235']==0x4000+len(audio240)==0x7533
assert audio240[0x2c9a:0x2ca0].hex()=='11b2a1013c00'
sym240='end235 tag235 avg8 gap8 refined broken8 variable8 frameCount8 elapsed'.split()
(O/'abi240.inc').write_text(''.join(f'{k} equ {sy[k]}\n' for k in sym240)+'paint240 equ #6c9a\n')
x240=install('approx240')
hook(audio240,0x6990,'ccf469',x240['tag240'],0xcc)
hook(audio240,0x7086,'cdde70',x240['rate240'])
hook(audio240,0x6c1c,'3a6b6b',x240['show240'])
audio240.extend((O/'ext240.bin').read_bytes())
assert x240['end240']==0x4000+len(audio240)<0x8000
pl[start2:end2]=audio240
sizes[2]=len(audio240)
sy.update(x240)
