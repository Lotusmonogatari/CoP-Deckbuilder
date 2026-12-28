import sys; sys.path[:0]=['/tmp/claude-0/s/720573873230/scratchpad/s70']
import draft,percard,openpyxl
from openpyxl.styles import Font,PatternFill,Alignment,Border,Side
from openpyxl.utils import get_column_letter as L
from openpyxl.drawing.image import Image as XI
from PIL import Image
import io
N,OLD=draft.N,draft.OLD; SEG={'SG02':'Party Members','SG03':'Constituents','SG05':'Bureaucrats','SG01':'Press','SG04':'Boosters'}
ROLE={'S':'Signature','P':'Plain','B':'Breaker','O':'Own trick'}
def text(i):
    g,a,u,d,x,sp,sv,seg,_=N[i]; o=OLD[i]; p=[]
    n=int(o['discard_to_play'] or o['discard_for_draw'] or 0)
    if n: p.append('Discard %d card%s.'%(n,'s' if n>1 else ''))
    if g: p.append(f'Gain {g}.')
    if a: p.append(f'Opponent −{a}.')
    if u: p.append(f'Guard {u}.')
    if d: p.append(f'Draw {d}.')
    if x>0: p.append(f'Gaffe +{x}.')
    if x<0: p.append(f'Reduce your gaffe meter by {-x}.')
    if sp==draft.CL: p.append(f'Opponent −{sv} more if your gaffe meter is 0.')
    elif sp==draft.T3: p.append(f'+{sv} more to gain if {SEG[seg]} ≥ 30%.')
    elif sp==draft.BH: p.append(f'+{sv} more to gain while you trail the opponent.')
    elif sp==draft.PG: p.append(f"Ignores {sv} of the opponent's Guard.")
    elif sp==draft.S20: p.append(f'+{sv} more to gain for every 20% {SEG[seg]} (up to +5).')
    elif sp=='buff_next_card_this_turn': p.append(f'Your next card this turn gets +{sv}.')
    elif sp=='discount_next_card_this_turn': p.append(f'Your next card this turn costs {sv} less.')
    elif sp=='reveal_next_intent': p.append("Reveal the opponent's move after this one.")
    return ' '.join(p)
if __name__=='__main__':
    new,nb=percard.eff(percard.load('o_c8.txt')); old,ob=percard.eff(percard.load('o_ct.txt'))
    W=openpyxl.Workbook(); W.remove(W.active); Y=PatternFill('solid',fgColor='FFF2A8'); H=PatternFill('solid',fgColor='1F3A4D'); th=Border(bottom=Side(style='thin',color='D0D0D0'))
    COL={'Earnest':'F3E3CC','Appeal':'D6E4F2','Data Driven':'D5EAE4','Divisive':'F0D3D3','Duplicitous':'DFD8EC','Emotional':'F6D9E6'}
    f=lambda **k: Font(name='Arial',size=k.pop('size',10),**k)
    def tab(name,note,head,data,wid,yellow=(),suitcol=None,h=None):
        s=W.create_sheet(name); s['A1']=note; s['A1'].font=f(italic=True); s.row_dimensions[1].height=30; s.merge_cells(start_row=1,start_column=1,end_row=1,end_column=len(head)); s['A1'].alignment=Alignment(wrap_text=True,vertical='center')
        for i,t in enumerate(head,1):
            c=s.cell(2,i,t); c.font=f(bold=True,color='FFFFFF'); c.fill=H; c.alignment=Alignment(wrap_text=True,vertical='center',horizontal='center' if wid[i-1]<12 else 'left')
        s.row_dimensions[2].height=44
        for r,row in enumerate(data,3):
            n=1
            for i,v in enumerate(row,1):
                c=s.cell(r,i,v); c.font=f(bold=(v in('Breaker',))); c.border=th; c.alignment=Alignment(wrap_text=True,vertical='center',horizontal='center' if isinstance(v,(int,float)) else 'left')
                if isinstance(v,str) and v[:1] in '=+-−': c.data_type='s'
                if head[i-1] in yellow: c.fill=Y
                elif suitcol is not None and i-1==suitcol: c.fill=PatternFill('solid',fgColor=COL.get(v,'FFFFFF'))
                if head[i-1].startswith('Test'): c.number_format='+0;-0;0'
                n=max(n,-(-len(str(v or ''))//max(1,int(wid[i-1]*1.05))))
            s.row_dimensions[r].height=h or max(18,13.5*n+6)
        for i,w in enumerate(wid,1): s.column_dimensions[L(i)].width=w
        s.freeze_panes='D3' if name.startswith('1') else 'A3'; s.page_setup.orientation='landscape'; s.page_setup.fitToHeight=0; s.sheet_properties.pageSetUpPr=openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
        return s
    order=['Earnest','Appeal','Data Driven','Divisive','Duplicitous','Emotional']
    import json
    from collections import Counter
    def lst(fn):
        R={}
        for l in open('/tmp/claude-0/s/720573873230/scratchpad/cardt/'+fn):
            p=l.split(); R[(p[0],p[1].split('/')[0])]=round(100*int(p[2])/len(p[3]))
        return R
    A=lst('o_s8.txt'); T=lst('o_s3.txt'); P=lst('o_pr8.txt'); TP=lst('o_pr.txt')
    J={'Earnest':('Attack and Guard','Gaffe meter at 0','Attack'),'Appeal':('Gain','Party Members at 30%','Gain'),'Data Driven':('Small numbers, new cards, fewer gaffes','Bureaucrats at 30%','Gain'),'Divisive':('Big gains with gaffes, a little Guard','Constituents at 30%','Gain'),'Duplicitous':('Big attacks and new cards, with gaffes','Cuts through Guard','Attack'),'Emotional':('Gain, most while behind','Trailing the opponent','Gain')}
    rows=[]
    for s in order:
        k='lean'+s.replace(' ','_'); ids=[i for i in N if OLD[i]['suit']==s]; c=Counter(N[i][8] for i in ids)
        rows.append([s,J[s][0],J[s][1],len(ids),c['S'],c['P'],c['O'],', '.join(OLD[i]['name_en'] for i in ids if N[i][8]=='B'),T[('today',k)],A[('v8',k)],TP[('todayp',k)],P[('v8p',k)]])
    rows.append(['Opening deck','','',None,None,None,None,'',T[('today','none')],A[('v8','none')],None,None])
    tab('Suits','Each suit with its job, its signature, and how a deck with seven of its cards does. Fights won, in percent; gaps under about 5 points may be chance (7 in the Press Conference).',
        ['Suit','Job','Signature condition','Cards','Signature cards','Plain cards','Cards with their own trick','Breakers','Fights won, today','Fights won, draft','Press Conference, today','Press Conference, draft'],rows,[14,30,22,8,10,8,11,40,10,10,12,12],suitcol=0)
    data=[]
    for s in order:
        for i in sorted((i for i in N if OLD[i]['suit']==s),key=lambda i:(int(OLD[i]['tier']),i)):
            o=OLD[i]; v=N[i]
            data.append([i,'',o['name_en'],s,int(o['tier']),int(o['cost']),ROLE[v[8]],o['effect_text'],text(i),v[0],v[1],v[2],v[3],v[4],v[6] if v[5] else None,None,round(old[i][0]),round(new[i][0])])
    s=tab('1 All 70 cards','Change any yellow cell, or write in Your note. Test = points added to (+) or taken from (-) the opening deck\'s fights won by three copies of the card, each measured beside its own full set of 70. Differences under about 5 may be chance.',
        ['ID','Picture','Name','Suit','Tier','Energy','Role','Today','Draft','Gain','Opponent −','Guard','Draw','Gaffe','Bonus size','Your note','Test today','Test draft'],data,[7,15,24,13,6,8,11,34,38,7,10,8,7,8,8,34,8,8],yellow=('Gain','Opponent −','Guard','Draw','Gaffe','Bonus size','Your note'),suitcol=3,h=66)
    for r,row in enumerate(data,3):
        p=Image.open(f'/home/user/CoP-Deckbuilder/assets/cards/art/{row[0]}.png').convert('RGB'); p.thumbnail((200,160)); b=io.BytesIO(); p.save(b,'JPEG',quality=80); b.seek(0)
        x=XI(b); q=min(104/p.width,82/p.height); x.width=int(p.width*q); x.height=int(p.height*q); s.add_image(x,f'B{r}')
    s.auto_filter.ref=f'A2:R{len(data)+2}'
    out='/home/user/CoP-Deckbuilder/design/review/CARD_DRAFT_2026-12-27.xlsx'
    import pickle; pickle.dump((new,old,nb,ob,A,T,P,TP),open('/tmp/claude-0/s/720573873230/scratchpad/s70/res.pkl','wb'))
    r=W.create_sheet('Read me',0); r.column_dimensions['A'].width=34; r.column_dimensions['B'].width=100
    lo=lambda d: min(d[i][0] for i in N); hi=lambda d:max(d[i][0] for i in N)
    lines=[('All 70 cards for the new suit identities: a draft',''),('Status','Nothing is in the game. Every card keeps its name, picture, suit, tier, and energy.'),
     ('What to do','Change the yellow cells on the tab "1 All 70 cards", or write a note. Leave a card alone to accept it.'),
     ('Roles','Signature: carries its suit\'s condition. Plain: does the suit\'s job. Breaker: does another suit\'s job, because its name and picture say so. Own trick: keeps an effect of its own (Appeal\'s set-up cards and Voice of the Hometown).'),
     ('Suits, strongest to weakest',f"Today {max(v for (a,k),v in T.items() if a=='today' and k!='none')}% to {min(v for (a,k),v in T.items() if a=='today' and k!='none')}% of fights won. Draft {max(v for (a,k),v in A.items() if k!='none')}% to {min(v for (a,k),v in A.items() if k!='none')}%."),
     ('Single cards, worst to best',f'Today {lo(old):+.0f} to {hi(old):+.0f} points. Draft {lo(new):+.0f} to {hi(new):+.0f} points.'),
     ('The game gets easier',f"The opening deck wins {A[('v8','none')]}% of fights, up from {T[('today','none')]}%. The opponents need another small rise once the cards are settled."),
     ('Fewer leftover gaffes','About 1.7 per fight with the opening deck, down from 2.6. Blunders!, Rumors!, and Scandals! would come less often unless their threshold is lowered too.'),
     ('Press Conference','Attacks still do nothing there. Several attack cards now also gain a little, but Duplicitous stays weak in that room.'),
     ('How it was tested','The game\'s own engine, 300 fights for each number (200 in the Press Conference), with a simple computer player. It judges Guard and drawing cards poorly, so treat those cards with more care.'),
     ('Weakest spot','Duplicitous. Its Guard-cutting cards score lowest (-8 to -10), because the opponent has Guard only a quarter of the time. They probably need bigger attacks.'),
     ('Reading the single-card scores','The draft deck already wins about nine fights in ten, so there is little room left to score above zero. Compare cards with each other more than with today.'),
     ('New code needed','One small effect: an attack that grows when the gaffe meter is 0. Everything else exists.')]
    for n,(a,b) in enumerate(lines,1):
        r.cell(n,1,a).font=f(bold=True,size=14 if n==1 else 10); c=r.cell(n,2,b); c.font=f(); c.alignment=Alignment(wrap_text=True,vertical='top'); r.cell(n,1).alignment=Alignment(vertical='top',wrap_text=n>1); r.row_dimensions[n].height=24 if n==1 else 15*max(1,-(-len(b)//98))+5
    W.move_sheet('Suits',0); W.save(out); print(lines[4:8],[ (i,round(new[i][0])) for i in sorted(N,key=lambda i:new[i][0])][:8],[ (i,round(new[i][0])) for i in sorted(N,key=lambda i:-new[i][0])][:8])
