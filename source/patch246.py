# Only actual parent / child changes are eligible, never first entry,
# another disk, automatic reread after writing or manual refresh.
assert cs['finish237']==0x2bfe and cs['page237']==0x2b50 and cx['dispatch238']==0x2c69
assert ds['park246']==0x7700 and ds['time246']+2<=ds['enterDir']
assert ds['dirEnd']<=0x8000 and ds['mark246']+110<0x7700
assert word(0x24a1) not in catalog and word(0x24a1) not in gp
catput(0x24a1,'227a29dd213e29118629060cc5d52a7a29dd5e001600197ed11213dd23c110ecc9',(O/'key246.bin').read_bytes())
catput(0x2c52,'692c',word(ds['keyGate']))
catput(0x2329,'cd502b',dircall('checkBlock'))
for loc,was,new in [(0x6a7,'cd9907','up246'),(0x6dc,'cd9907','down246'),(0x6b3,'cdd007','afterUp')]:
 patch(gp,loc,was,dircall(new),256)
# Add the shortcut to Help without increasing its line width.
# Keep the action column aligned. Remain inside the 241 help region.
txt246=[b'Enter     Open / play',b'Tab / R   Panels / Refresh',
 b'Space     Add/remove',b'S         Save playlist',b'Backspace Clear playlist',
 b'F         Find (Tab EN/RU)',b'O / C     Options/CD Play',
 b'P         Pause/resume',b'Esc       Cancel/stop/exit']
ptr246=0x2a14
old246=catalog[ptr246-0x2250:0x2af2-0x2250]
assert len(old246.split(b'\0'))==10
for i,t in enumerate(txt246,1):
 assert len(t)<=32
 q='desk.h'+str(i)
 catput(0x309a+19+5*(i-1),word(sy[q]),word(ptr246))
 sy[q]=ptr246
 ptr246+=len(t)+1
assert ptr246<=0x2af2
catput(0x2a14,old246,(b'\0'.join(txt246)+b'\0').ljust(len(old246),b'\0'))
(bin/'gp/gpcat.bin').write_bytes(catalog)
