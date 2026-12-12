import re,sys
def count(s):
  s=re.sub(r'--\[\[.*?\]\]','',s,flags=re.S); s=re.sub(r'--[^\n]*','',s)
  toks=re.findall(r'"(?:\\.|[^"])*"|\'(?:\\.|[^\'])*\'|0x[0-9a-fA-F.]+|\d+\.?\d*|\.\d+|[A-Za-z_]\w*|\.\.\.|\.\.|==|~=|!=|<=|>=|\+=|-=|\*=|/=|\\=|%=|\.\.=|&=|\|=|::|[^\s\w]',s)
  free={',','.',':',';',')',']','}','end','local','::'}
  return sum(1 for t in toks if t not in free)
for f in sys.argv[1:]:
  print(f,count(open(f).read()))
