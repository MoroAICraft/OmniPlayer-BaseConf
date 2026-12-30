# BaseConf AY slot only. The old call is reached after both bounds checks.
# Do not intercept 7008 (first open), 7083 (ignored key) or any VM dispatch.
at250=sum(sizes[:13])
slot250=pl[at250:at250+sizes[13]]
assert h(slot250)=='742c574df0cdb15d6fa74b13656588f7fc3e5d9694fb698ce8ca3cd22c2f1ad8'
assert slot250[0x305a:0x306a].hex()=='328d703e01328c702a1b78cd0c70200d'
assert slot250[0x232:0x235]==b'\xcd'+word(ar['stop'])
jump250=install('ay250')['switch250']
assert ar['vol']+3==ar['end54']==jump250
bridge250=(O/'switch250.bin').read_bytes()
assert jump250+len(bridge250)==0x54ff and slot250[0x14ff]==0
patch(slot250,jump250,bytes(len(bridge250)),bridge250)
hook(slot250,0x7065,'cd0c70',jump250)
pl[at250:at250+len(slot250)]=slot250
sy['switch250']=jump250
