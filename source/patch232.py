for i,h0,base232 in [(3,'1eac72b9103baf58f90de449b4a2c2ac266d1cee6e071ac49ebe6bba73b48ee0',0x5791),(4,'0d737de735a581ce52e87ed1cce1299a2a169b1f12cce6d18ebcf622afc48d68',0x5512)]:
 start=sum(sizes[:i])
 midi=pl[start:start+sizes[i]]
 assert h(midi)==h0
 loc={k:base232+v for k,v in dict(now=0,state=0x306,writer=0x24,finish=0x7e,divide=0x1b3).items()}
 (O/'layout232.inc').write_text(''.join(f'{k} equ {v}\n' for k,v in loc.items()))
 tm=install('timeline232')
 for k in ('point','last','span'):
  plug(midi,tm[k],k)
  sy['MIDI'+str(i)+k]=tm[k]
 assert tm['point']==loc['writer']+6 and tm['last']==loc['finish']+5
 pl[start:start+sizes[i]]=midi
