# The previous loader starts with BC = max(50 - ticks,0). Its first tick
# fires on the first frame, then ceil(i * 50/r) for every step i >= 1.
# At 48/49 Hz the nearest raster instant is available without a new timer.
assert __debug__ and 267 <= stage <= 276
phase_off=sum(sizes[:12])
phase_bytes=bytearray(pl[phase_off:phase_off+sizes[12]])
assert h(phase_bytes)=='c0106f48a2364c0ec4888ea0ce3f2f753a7b5db87d760d574fb2695345841437'
phaseSymbols=install('phase267')
assert phaseSymbols['start267']==0x69ba and phaseSymbols['save267']==0x69cc
patch(phase_bytes,0x69ba,'300d2116753e3296234f9f96471803010000',(O/'phase267.bin').read_bytes())
pl[phase_off:phase_off+sizes[12]]=phase_bytes
sy.update({'timing267.'+k:v for k,v in phaseSymbols.items()})
# Timer 1 on confirmed YMF278B only. All other profiles retain 12500.
# The opcodes at #6EB5 / #6EC3 feed the quotient and remainder, respectively.
timerSymbols=install('tbase267')
timerCode=(O/'tbase267.bin').read_bytes()
assert timerSymbols['base267']==0x73a8 and timerSymbols['limit267']<=0x7400
assert phase_bytes[0x33a6:0x33a8]==b'\x37\xc9'
assert phase_bytes[0x2eb1:0x2ecd].hex()=='ed5b167521d430cddb6eed53b475ed5b167521d430cd1f6fed53b675'
patch(phase_bytes,0x73a8,bytes(len(timerCode)),timerCode)
for site in (0x6eb5,0x6ec3):
 hook(phase_bytes,site,'21d430',timerSymbols['base267'])
pl[phase_off:phase_off+sizes[12]]=phase_bytes
assert timerSymbols['arm267']==0x73c0 and timerSymbols['poll267']==0x73cb
hook(phase_bytes,0x4252,'cdf341',timerSymbols['arm267'],0xc3)
hook(phase_bytes,0x41ad,'3a9043',timerSymbols['poll267'],0xc3)
pl[phase_off:phase_off+sizes[12]]=phase_bytes
sy.update({'timing267.'+k:v for k,v in timerSymbols.items()})
