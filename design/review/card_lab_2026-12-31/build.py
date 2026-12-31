import sys,json,glob,copy,collections as C; sys.path[:0]=['/tmp/claude-0/s/720573873230/scratchpad/s71']
import answers,openpyxl
from openpyxl.styles import Font,PatternFill,Alignment,Border,Side
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.utils import get_column_letter as L
R='/home/user/CoP-Deckbuilder/'; S='/tmp/claude-0/s/720573873230/scratchpad/'
OUT=R+'design/review/CARD_DRAFT_2026-12-31.xlsx'
W=openpyxl.load_workbook(R+'design/review/CARD_DRAFT_2026-12-27.xlsx')
Y=PatternFill('solid',fgColor='FFF2A8'); H=PatternFill('solid',fgColor='1F3A4D'); NEW=PatternFill('solid',fgColor='CFE8D5'); th=Border(bottom=Side(style='thin',color='D0D0D0'))
f=lambda **k: Font(name='Arial',size=k.pop('size',10),**k)
al=lambda h='left': Alignment(wrap_text=True,vertical='center',horizontal=h)
def put(c,v,fill=None,bold=False):
    c.value=v; c.font=f(bold=bold); c.border=th; c.alignment=al('center' if isinstance(v,(int,float)) else 'left')
    if fill: c.fill=fill
    if isinstance(v,str) and v[:1] in '=+-−': c.data_type='s'
def table(s,r,head,rows,yellow=(),wid=None):
    for i,t in enumerate(head,1):
        c=s.cell(r,i,t); c.font=f(bold=True,color='FFFFFF'); c.fill=H; c.alignment=al()
    s.row_dimensions[r].height=34
    for k,row in enumerate(rows,r+1):
        n=1
        for i,v in enumerate(row,1):
            put(s.cell(k,i),v,Y if head[i-1] in yellow else None); n=max(n,-(-len(str(v if v is not None else ''))//max(1,int((wid or [20]*9)[i-1]*1.05))))
        s.row_dimensions[k].height=max(20,13.5*n+7)
    return r+len(rows)+1
def sheet(name,note,wid):
    s=W.create_sheet(name)
    for i,w in enumerate(wid,1): s.column_dimensions[L(i)].width=w
    s['A1']=note; s['A1'].font=f(italic=True); s['A1'].alignment=al(); s.merge_cells(start_row=1,start_column=1,end_row=1,end_column=len(wid)); s.row_dimensions[1].height=15*max(1,-(-len(note)//int(sum(wid)*1.0)))+8
    s.page_setup.orientation='landscape'; s.page_setup.fitToHeight=0; s.sheet_properties.pageSetUpPr=openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
    return s
def text(v):
    g,a,u,d,x,mv,to,n=v; p=[]
    if g: p.append(f'Gain {g}.')
    if a: p.append(f'Opponent −{a}.')
    if u: p.append(f'Guard {u}.')
    if d: p.append(f'Draw {d}.')
    if x>0: p.append(f'Gaffe +{x}.')
    p.append((f'+{n} more to gain' if to=='gain' else f'Opponent −{n} more')+f' if the opponent is about to {mv}.')
    return ' '.join(p)
# ---- card scores: three copies in the opening deck, beside the same 70 cards
G=C.defaultdict(dict)
for p in glob.glob(S+'lev8/*/out'):
    for l in open(p):
        a,b=l.split(' {',1); d=json.loads('{'+b)
        for i,x in enumerate(d['bits']): G[d['who']][d['from']+i]=int(x)
base=G['careful']; assert len(base)==300,len(base)
SC={i:round(100*sum(G['careful/three'+i][k]-base[k] for k in base)/len(base)) for i in answers.A}
# ---- tab 1
s=W['1 All 70 cards']; col={s.cell(2,i).value:i for i in range(1,s.max_column+1)}; last=s.max_column
s.unmerge_cells('A1:R1'); s.merge_cells('A1:S1')
s['A1']=("Change any yellow cell, or write in Your note. The 12 cards marked Gets ahead (green) are new on 2026.12.31: each has a bonus on a turn when the opponent has announced an attack, or a gain. To give another card such a bonus, pick attack or gain in the last column. "
 "Test = points added to (+) or taken from (-) the opening deck's fights won by three copies of the card, each measured beside its own full set of 70. Differences under about 5 may be chance."); s.row_dimensions[1].height=44
c=s.cell(2,last+1,'Gets ahead of'); c._style=copy.copy(s.cell(2,col['Your note'])._style); s.column_dimensions[L(last+1)].width=12
old={}; seen=set()
for r in range(3,73):
    i=s.cell(r,1).value; put(s.cell(r,last+1),None,Y)
    if i not in answers.A: continue
    v=answers.A[i]; seen.add(i)
    old[i]=[s.cell(r,col[k]).value for k in('Name','Suit','Tier','Energy','Draft','Role')]
    for k,x in zip(('Gain','Opponent −','Guard','Draw','Gaffe'),v[:5]): s.cell(r,col[k]).value=x
    s.cell(r,col['Bonus size']).value=v[7]; s.cell(r,col['Bonus size']).alignment=al('center'); s.cell(r,col['Role']).value='Gets ahead'; s.cell(r,col['Role']).fill=NEW; s.cell(r,col['Role']).font=f(bold=True)
    s.cell(r,col['Draft']).value=text(v); s.cell(r,col['Draft']).fill=NEW; s.cell(r,last+1).value=v[5]; s.cell(r,col['Test draft']).value=SC[i]
assert seen==set(answers.A)
cards=json.load(open(R+'data/cards.json')); cards=cards if isinstance(cards,list) else next(v for v in cards.values() if isinstance(v,list)); live={x['card_id']:x for x in cards}; fixed=[]
for r in range(3,73):
    i=s.cell(r,1).value; x=live[i]
    if s.cell(r,col['Today']).value!=x['effect_text']: fixed.append(i); s.cell(r,col['Today']).value=x['effect_text']
    e=s.cell(r,col['Energy']).value
    if e!=int(x['cost']): s.cell(r,col['Today']).value=x['effect_text']+f" (Energy {int(x['cost'])} today)"; print('energy',i,x['name_en'],x['cost'],'->',e)
    if s.cell(r,col['Name']).value!=x['name_en']: print('name',i,x['name_en'],'->',s.cell(r,col['Name']).value)
    assert s.cell(r,col['Suit']).value==x['suit'] and int(x['tier'])==s.cell(r,col['Tier']).value
print('today corrected',len(fixed),fixed)
dv=DataValidation(type='list',formula1='"attack,gain"',allow_blank=True); s.add_data_validation(dv); dv.add(f'{L(last+1)}3:{L(last+1)}72'); s.auto_filter.ref=f'A2:{L(last+1)}72'
# ---- tab Suits: roles recounted from tab 1
q=W['Suits']; roles=C.defaultdict(C.Counter); br=C.defaultdict(list)
for r in range(3,73):
    roles[s.cell(r,4).value][s.cell(r,col['Role']).value]+=1
    if s.cell(r,col['Role']).value=='Breaker': br[s.cell(r,4).value].append(s.cell(r,3).value)
q['A1']='Each suit with its job, its signature, and how a deck with seven of its cards does. The counts include the 12 cards that get ahead of a move. The fights won were measured on 2026-12-27, before those 12 changed. Gaps under about 5 points may be chance (7 in the Press Conference).'; q.row_dimensions[1].height=44
qh=[q.cell(2,i).value for i in range(1,13)]; q.unmerge_cells('A1:L1'); q.merge_cells('A1:M1')
c=q.cell(2,13,'Cards that get ahead'); c._style=copy.copy(q.cell(2,4)._style); q.column_dimensions['M'].width=11
for r in range(3,9):
    k=q.cell(r,1).value
    for n,t in(('Signature','Signature cards'),('Plain','Plain cards'),('Own trick','Cards with their own trick')): q.cell(r,qh.index(t)+1).value=roles[k][n]
    q.cell(r,qh.index('Breakers')+1).value=', '.join(br[k]) or None; put(q.cell(r,13),roles[k]['Gets ahead'])
# ---- tab 2: answering cards
s2=sheet('2 Cards that get ahead','For reading only: change the numbers on tab 1. At the start of each turn the game already shows what the opponent will do when you end it. These cards are a little weaker on their own, and stronger if you play them on a turn when that move has been announced. You act before the opponent does. Every suit has two: one for an attack and one for a gain.',[8,25,13,6,8,12,38,46,36,10])
WHY={'C02': 'Speaks plainly before the accusation lands', 'C27': 'Reaches people before the opponent does', 'C09': 'Asks people to stand together before the attack comes. It gives up its Party Members bonus', 'C35': 'Keeps members in line before the opponent can win them over', 'C15': 'Points out the contradiction before the opponent can attack with it', 'C42': 'Presses for an answer before the opponent can make promises', 'C18': 'Makes people choose a side before the attack', 'C17': 'Labels the opponent before they court the crowd', 'C21': 'Slips past an accusation before it is made', 'C23': 'Changes the subject before the opponent can win people', 'C31': 'Shows anger at what the opponent is about to do', 'C32': 'Speaks up before the opponent can win people'}
order=['C02','C27','C09','C35','C15','C42','C18','C17','C21','C23','C31','C32']
table(s2,2,['ID','Name','Suit','Tier','Energy','Gets ahead of','Draft of 2026.12.27','New draft','Why this card','Test'],[[i,old[i][0],old[i][1],old[i][2],old[i][3],answers.A[i][5].capitalize(),old[i][4],text(answers.A[i]),WHY[i],SC[i]] for i in order],wid=[8,25,13,6,8,12,38,46,36,10]); s2.freeze_panes='C3'
for r in range(3,15): s2.cell(r,10).number_format='+0;-0;0'; s2.cell(r,8).fill=NEW
# ---- tab 3: opponents' moves
s3=sheet('3 Opponent moves','Change the yellow cells. The bonus is added to each Attack and each Gain an opponent makes, rolled between the low and the high number every time. Raising only the high number makes some turns quiet and some dangerous.',[30,16,16,16,16,46])
o=json.load(open(R+'data/opponents.json')); o=o if isinstance(o,list) else next(v for v in o.values() if isinstance(v,list))
rows=[]
for t in(1,2):
    for w in('attack','gain'):
        z=C.Counter((x[f'tier_{t}_{w}_bonus']['min'],x[f'tier_{t}_{w}_bonus']['max']) for x in o if x.get(f'tier_{t}_{w}_bonus')); assert len(z)==1; (lo,hi),n=z.popitem()
        rows.append([f'Tier {t} gauntlets, {w.capitalize()}',lo,hi,lo,hi+2,f'{n} opponents share these numbers'])
rows=[['First gauntlets (Tier 0), Attack and Gain',0,0,0,0,'As agreed, no change. See the tab "5 Test results" before you decide: the new cards make these gauntlets very easy']]+rows
n=table(s3,2,['Where','Low today','High today','Low, new','High, new','Note'],rows,yellow=('Low, new','High, new'),wid=[30,16,16,16,16,46])
n=table(s3,n+1,['Arena','Share of the bonus','','','','What it means'],[['Press Conference and Caucus','Half','','','','A high number raised by 2 adds about 1 there'],['TV Debate','None','','','','Stays as you ruled on 2026-12-24'],['All other arenas','All','','','','']],wid=[30,16,16,16,16,46])
# ---- tab 4: starts
s4=sheet('4 Opponent start','Change the yellow cells. Each line is one group of arenas that share the same numbers today. The draft adds 10 to where the opponent begins. Your own start and the support needed do not change.',[22,12,14,16,16,16,48])
st=json.load(open(R+'data/stages.json')); st=st if isinstance(st,list) else next(v for v in st.values() if isinstance(v,list)); g=C.defaultdict(list)
for x in st:
    if x['stage_type'] in('Committee','Lobbyist Meeting','Policy Study'): g[(x['stage_type'],x['opp_start'],x['player_start'],x['win_threshold'])].append(x['stage_id'])
rows=[[k[0],len(v),k[2],k[3],k[1],k[1]+10,', '.join(sorted(v,key=lambda i:int(i[2:]))[:6])+(f', and {len(v)-6} more' if len(v)>6 else '')] for k,v in sorted(g.items(),key=lambda z:(z[0][0],-len(z[1])))]
table(s4,2,['Arena','How many','Your start','Support needed','Opponent today','Opponent, new','Which ones'],rows,yellow=('Opponent, new',),wid=[22,12,14,16,16,16,48]); s4.freeze_panes='A3'
json.dump({k:sum(r[1] for r in rows if r[0]==k) for k in('Committee','Lobbyist Meeting','Policy Study')},open(S+'s71/n.json','w'))
# ---- tab 5: results
D=C.defaultdict(dict); ids=open(S+'lev_stages.txt').read().split(';'); ty={x['stage_id']:x['stage_type'] for x in st}
for p in glob.glob(S+'lev7/*/out')+glob.glob(S+'lev9w/*/out'):
    for l in open(p):
        a,b=l.split(' {',1); d=json.loads('{'+b); nm,t=a.split()
        for i,x in enumerate(d['bits']): D[(nm,t,d['who'].split('/')[0],'wise' if 'wise' in d['who'] else '/' in d['who'])][d['from']+i]=int(x)
for k,v in D.items(): assert len(v)==320,(k,len(v))
pc=lambda v:round(100*sum(v.values())/len(v))
NAMES=json.load(open(S+'s71/names.json'))
s5=sheet('5 Test results','For reading only. Fights won out of 100, played by a simple computer player who thinks one turn at a time. 320 fights for each number, the same fights for every setting. Gaps under about 5 may be chance. Trust the gaps more than the numbers.',[58,17,17,17,17,17])
rows=[[NAMES[n]]+[pc(D[(n,'0','careful',False)])]+[pc(D[(n,t,'careful',True)]) for t in '012']+[pc(D[(n,'0','bignum',False)])] for n in NAMES]
n=table(s5,2,['Setting','Opening deck, first gauntlets','8 more cards, first gauntlets','8 more cards, Tier 1','8 more cards, Tier 2','Opening deck, careless play'],rows,wid=[58,17,17,17,17,17])
n=table(s5,n+1,['The same 8 more cards, but the deck is chosen with attacks counted at less than half','','8 more cards, first gauntlets','8 more cards, Tier 1','8 more cards, Tier 2'],[[NAMES[k],'']+[pc(D[(k,t,'careful','wise')]) for t in '012'] for k in ('today','plan')],wid=[58,17,17,17,17])
T=['Committee','Floor Debate','Town Hall','Press Conference','Caucus','TV Debate']
def by(v,t): z=[x for i,x in v.items() if ty[ids[i]]==t]; return round(100*sum(z)/len(z))
s5.cell(n+1,1,'By arena, 8 more cards, Tier 2 (20 to 60 fights for each number, so read only large gaps)').font=f(bold=True)
for i in range(7,8): s5.column_dimensions[L(i)].width=17
table(s5,n+2,['Setting']+T,[[NAMES[k]]+[by(D[(k,'2','careful',True)],t) for t in T] for k in NAMES]+[[NAMES[k]+' (deck with few attacks)']+[by(D[(k,'2','careful','wise')],t) for t in T] for k in ('today','plan')],wid=[58,17,17,17,17,17,17])
# ---- read me
r=W['Read me']
for row in r['A1:B13']:
    for c in row: c.value=None
for n,(a,b) in enumerate(json.load(open(S+'s71/readme.json')),1):
    r.cell(n,1,a).font=f(bold=True,size=14 if n==1 else 10); c=r.cell(n,2,b); c.font=f(); c.alignment=Alignment(wrap_text=True,vertical='top'); r.cell(n,1).alignment=Alignment(vertical='top',wrap_text=n>1); r.row_dimensions[n].height=24 if n==1 else 15*max(1,-(-len(b)//98))+5
W.active=0
r.page_setup.orientation='landscape'; r.page_setup.fitToHeight=0; r.sheet_properties.pageSetUpPr=openpyxl.worksheet.properties.PageSetupProperties(fitToPage=True)
for x in W: x.sheet_view.tabSelected=(x.title=='Read me')
W.save(OUT); print(SC); print([x.title for x in W], len(W['1 All 70 cards']._images))
for x in s5.iter_rows(min_row=2,values_only=True): print(x)
