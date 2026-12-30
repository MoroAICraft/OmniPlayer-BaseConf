assert h(pl[:sizes[0]])=='50fe9338c195cb2a77e12d923456933d44d977ca1f95878c38aa5e526b99530c'
assert h(ui[0x18fd:0x196e])=='597fa46d86c504b521a68385cd9c7300e16d3824cbaae876ef29bf192d41c08a'
x233=install("scan233")
assert sy['memtext']==x233['message']==0x7afc and sy['setBpm']==0x7b24 and sy['stepBpm']==0x7b51
assert sy['residentEnd']==0x7fe3 and pl[0x6f9b:0x6f9d]==word(0x7fe3-0x7640)
assert pl[0x6fa0+0x7afc-0x7640:0x6fa0+0x7b24-0x7640]==b'Insufficient MoonSound RAM for samples.\0'
plug(pl,0xafa0+0x7afc-0x7640,'mode233')
hook(pl,0x4680,'cd804f',x233['set233'])
hook(pl,0x4aa9,'d2804f',x233['set233'],0xd2)
hook(pl,0x46e1,'cdae4f',x233['wait233'])
plug(ui,0x98fd,'width233',0x8000)
patch(ui,0x9cac,'5499',word(x233['eight']),0x8000)
sy.update(x233)
hook(ui,0x9d43,'3a259e',x233['fine233'],start=0x8000)
patch(ui,0x9d46,'fe02',bytes(2),0x8000)
