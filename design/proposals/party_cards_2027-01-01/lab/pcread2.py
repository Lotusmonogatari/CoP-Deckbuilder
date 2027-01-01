import json,glob,sys
d={}
for a in sys.argv[1:]:
  for f in glob.glob(a+'/*.out'):
    for l in open(f):
        r=json.loads(l[4:]); d.setdefault(r['card'],{})[r['from']]=r
def rows():
    N={k:v['bits'] for k,v in d['none'].items()}; out=[]
    for c in d:
        x=''.join(d[c][k]['bits'] for k in sorted(d[c])); b=''.join(N[k] for k in sorted(d[c])); n=len(x)
        up=sum(p>q for p,q in zip(x,b)); dn=sum(p<q for p,q in zip(x,b))
        out.append((100*(up-dn)/n,c,n,100*x.count('1')/n,200*(up+dn)**.5/n,sum(r['plays'] for r in d[c].values())/n,sum(r['gaffes'] for r in d[c].values())/n*100))
    return sorted(out,reverse=True)
for r in rows(): print(f"{r[1]:7} n{r[2]} {r[3]:.1f}% {r[0]:+.1f} ±{r[4]:.1f} plays {r[5]:.2f} gaffeloss {r[6]:.1f}%")
