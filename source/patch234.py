tim=bytearray((bin/'gp/gptime.bin').read_bytes())
assert h(tim)=='4b5577f222d75fb124a92753e898439a19d1cb613a8249587d8b62739d6c5aa8'
assert tim[0x15e:0x161]==bytes.fromhex('2abac4') and not any(tim[0x600:])
assert ui[0x1686:0x168c]==ui[0x21aa:0x21b0]==b'Length'
assert ui[0x1a97:0x1abd].hex()=='3a379e672e001100003a339e47dd210000fd210000e5d1dd19d2b59afd2310f7dde5e1fde5d1'
x234=install('load234',['fast234.inc','tail234.inc'])
hook(tim,0xc2fc,'cc4ac3',x234['refill234'],0xcc,0xc000)
plug(tim,0xc600,'early',0xc000)
patch(tim,0xc006,b'4',b'5',0xc000)
patch(ui,0xa217,'4d34',b'M5',0x8000)
hook(ui,0xa223,'cd00c0',x234['start234'],start=0x8000)
plug(ui,0x9a97,'label234',0x8000)
hook(ui,0x9894,'cdbaa0',x234['reset234'],start=0x8000)
(bin/'gp/gptime.bin').write_bytes(tim)
sy.update(x234)
