import re,sys
src=open(sys.argv[1]).read()
lua=open(sys.argv[2]).read()
sec=lambda n: re.search(r'__%s__\n(.*?)(?=\n__|\Z)'%n,src,re.S).group(1).split('\n')
gff=''.join(sec('gff'));flags=[int(gff[i*2:i*2+2],16) for i in range(256)]
mp=[l for l in sec('map') if l.strip()]
print('map rows',len(mp))
M=[[int(r[i*2:i*2+2],16) for i in range(128)] for r in mp]
used=sorted({t for r in M for t in r})
print('tiles used',used)
for t in used:
  if t: print(' tile',t,'flags',bin(flags[t]))
print('flagged sprites',[ (i,bin(f)) for i,f in enumerate(flags) if f])
print('max tile',max(used))
# parse def
d=re.search(r'def=\{(.*?)\n\t\},',lua,re.S).group(1)
ents=[l for l in d.split('\n') if 'celx' in l]
for e in ents:
  cx=int(re.search(r'celx=(\d+)',e).group(1));cy=int(re.search(r'cely=(\d+)',e).group(1))
  rc=re.search(r'rnd_cb=(\w+)',e); rc=rc.group(1) if rc else 'default(true)'
  coins=[tuple(map(int,m)) for m in re.findall(r'\{w=(\d+),h=(\d+),x=(\d+),y=(\d+)\}',e)]
  gifts=[tuple(map(int,m)) for m in re.findall(r'\{x=\s*(\d+),\s*y=\s*(\d+)\}',e)]
  issues=[]; cells={}
  for bi,(w,h,x,y) in enumerate(coins):
    if x%8 or y%8: issues.append('offgrid coin %s'%((w,h,x,y),))
    for i in range(w):
      for j in range(h):
        c=(x//8+i,y//8+j)
        if c in cells: issues.append('overlap %s'%(c,))
        cells[c]=bi
        if c[0]>15 or c[1]>15: issues.append('outside %s'%(c,))
        else:
          t=M[cy+c[1]][cx+c[0]]
          if t: issues.append('coin on tile %d at %s flags %s'%(t,c,bin(flags[t])))
  for (x,y) in gifts:
    if x%8 or y%8: issues.append('offgrid gift %s'%((x,y),))
    c=(x//8,y//8)
    if c in cells: issues.append('gift over coin %s'%(c,))
    t=M[cy+c[1]][cx+c[0]]
    if t: issues.append('gift on tile %d at %s flags %s'%(t,c,bin(flags[t])))
  # adjacency between blocks
  adj=set()
  for (a,b),bi in cells.items():
    for da,db in((1,0),(0,1),(-1,0),(0,-1)):
      o=cells.get((a+da,b+db))
      if o is not None and o!=bi: adj.add(tuple(sorted((bi,o))))
  print(f'chunk ({cx},{cy}) rnd_cb={rc} blocks={len(coins)} coins={len(cells)} gifts={len(gifts)} adjacent_pairs={sorted(adj)}')
  for i in issues: print('   ',i)
