# Only the explicit S key. gp/playlist.gpl automatic persistence, ini
# and Options use independent paths. The #325e..#351e buffers are live.
assert cx['title']==0x30df and cx['hClose']==0x31d1
assert cs['merge237']==0x23a6 and cs['tree237']==0x2a00
assert cs['pages237']==0x2b00 and cs['partial237']==0x2bfd
assert len((O/'merge237.bin').read_bytes())==0x2471-0x23a6
assert gp[0xc10:0xc1d]==b'playlist.gpl\0'
assert gp[0x190:0x193]==b's\xad\x05'
dlg={'key241':cx['wait238'],'titlePL':cx['playlist'],'helpBytes':256,'partial':cs['partial237']}
(O/'abi241.inc').write_text(''.join(f'{k} equ {v}\n' for k,v in dlg.items()))
act=install('save241')
assert not any(catalog[0x2a00-0x2250:0x2b00-0x2250])
assert not any(catalog[0x294a-0x2250:0x296e-0x2250])
assert not any(catalog[0x29e0-0x2250:0x2a00-0x2250])
for name in ['title']+['h'+str(i) for i in range(1,10)]:
 v=cx[name]
 entry=word(v)
 hlp=catalog[0x309a-0x2250:0x30df-0x2250]
 offset=12 if name=="title" else 19+5*(int(name[1:])-1)
 assert hlp[offset:offset+2]==entry
 dst=0x2a00+v-0x30df
 catput(0x309a+offset,entry,word(dst))
 sy['desk.'+name]=dst
catput(0x2a00,bytes(242),catalog[0x30df-0x2250:0x31d1-0x2250])
catput(0x236c,'cda623',b'\xcd'+word(act['merge241']))
for code in ['merge241','choice241','dialog241','save241']:
 plug(catalog,act[code],code,0x2250)
plug(catalog,0x2af2,'title241',0x2250)
patch(gp,0x5ad,'11100dcd810511100dc3ae06',bytes.fromhex('11cc352126080e49cd0500c9'),0x100)
patch(gp,0x291,'ad05',word(act['save241']),0x100)
assert len(catalog)==0x1351 and catalog[0x325e-0x2250:]==(bin/'gp/gpcat.bin').read_bytes()[0x325e-0x2250:]
(bin/'gp/gpcat.bin').write_bytes(catalog)
sy.update({'save.'+k:v for k,v in act.items()})
