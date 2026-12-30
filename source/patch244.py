# Change only #1099 in the initialization fragment, not dispatch of a song.
catput(0x2250+0x1351+0x2276-0x226b,'b227',word(ds['allowed244']))
patch(gp,0x10e5,'01ff25eda005',dircall('row244')+bytes.fromhex('c3fa10'),256)
(bin/'gp/gpcat.bin').write_bytes(catalog)
