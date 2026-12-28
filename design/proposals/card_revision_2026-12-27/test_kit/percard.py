import sys,math; sys.path.insert(0,'/tmp/claude-0/s/720573873230/scratchpad/s70'); import draft
def load(f):
    R={}
    for l in open('/tmp/claude-0/s/720573873230/scratchpad/cardt/'+f):
        p=l.split(); R[p[1].split('/')[0]]=(int(p[2]),p[3],int(p[4]))
    return R
def eff(R):
    b=R['none']; n=len(b[1]); out={}
    for k in R:
        v=[int(i)-int(j) for i,j in zip(R[k][1],b[1])]; m=sum(v)/n; out[k]=(100*m,196*math.sqrt(sum((q-m)**2 for q in v))/n)
    return out,100*b[0]/n
if __name__=='__main__':
    e,b=eff(load(sys.argv[1])); print('none',b)
    for s in ['Earnest','Appeal','Data Driven','Divisive','Duplicitous','Emotional']:
        L=[i for i in draft.N if draft.OLD[i]['suit']==s]; print(s,round(sum(e[i][0] for i in L)/len(L),1),' '.join(f"{i}{draft.N[i][8]}[T{draft.OLD[i]['tier']} {draft.OLD[i]['cost']}e]{e[i][0]:+.0f}" for i in L))
