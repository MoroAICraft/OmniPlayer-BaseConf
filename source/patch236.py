base5=sum(sizes[:5])
vg=pl[base5:base5+sizes[5]]
assert h(vg)=='b7c1f8913c2413ef3710c579e0ca5945298a0516394fb6de6ed08ab80ed8ec60'
assert sy['result']==0x435b and sy['capture']==0x7f31
clock236=install('clock236')
for addr,name in [(0x7f31,'main236'),(0x75d6,'write236'),(0x43de,'long236'),(0x7394,'short236')]:
 plug(vg,addr,name)
pl[base5:base5+sizes[5]]=vg
sy.update(clock236)
