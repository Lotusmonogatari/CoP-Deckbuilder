import json,re
OLD={c['card_id']:c for c in json.load(open('/home/user/CoP-Deckbuilder/data/cards.json')) if c.get('tier') is not None}
CL='attack_bonus_if_self_gaffe_0'; T3='bonus_if_target_segment_ge_30'; BH='bonus_if_behind'; PG='pierce_guard'; S20='scale_per_20_target_segment'
# id: gain, attack, guard, draw, gaffe, special, value, segment, role  (role: S signature, P plain, B breaker, O own trick)
N={
'C02':(1,2,4,0,0,None,None,None,'P'),'C26':(0,0,2,0,-2,None,None,None,'P'),'C28':(3,4,0,1,0,CL,3,None,'S'),'C01':(5,0,0,0,0,None,None,None,'B'),
'C03':(4,0,3,0,-2,None,None,None,'P'),'C25':(1,8,0,0,0,CL,4,None,'S'),'C27':(4,0,2,0,0,None,None,None,'B'),'C04':(0,10,0,0,0,CL,4,None,'S'),'C29':(2,11,3,0,0,CL,4,None,'S'),
'C09':(4,0,0,0,0,T3,2,'SG02','S'),'C38':(2,0,0,0,0,T3,2,'SG02','S'),'C10':(4,0,0,0,0,S20,1,'SG03','O'),'C11':(0,0,0,0,0,'buff_next_card_this_turn',2,None,'O'),
'C12':(2,0,0,2,0,'reveal_next_intent',None,None,'O'),'C35':(0,8,0,0,0,None,None,None,'B'),'C36':(1,0,0,0,0,'discount_next_card_this_turn',1,None,'O'),
'C37':(7,0,0,0,0,T3,2,'SG02','S'),'C39':(7,0,0,0,0,T3,4,'SG02','S'),
'C14':(3,1,0,2,0,None,None,None,'P'),'C43':(2,1,0,1,0,T3,2,'SG05','S'),'C13':(3,0,0,1,0,T3,2,'SG05','S'),'C15':(3,4,0,2,0,None,None,None,'P'),
'C40':(4,2,0,1,0,T3,2,'SG05','S'),'C42':(4,2,0,2,0,None,None,None,'P'),'C16':(0,13,0,0,0,PG,3,None,'B'),'C41':(3,0,0,2,-1,None,None,None,'P'),
'C44':(5,3,0,1,-1,T3,2,'SG05','S'),'C55':(3,2,0,2,-1,None,None,None,'P'),'C63':(3,3,0,1,0,T3,2,'SG05','S'),'C56':(4,1,0,3,-1,None,None,None,'P'),'C64':(5,5,0,2,-1,T3,2,'SG05','S'),
'C19':(7,0,0,0,2,T3,3,'SG03','S'),'C17':(4,0,0,0,1,None,None,None,'P'),'C18':(6,0,2,0,1,None,None,None,'P'),'C20':(8,0,0,0,2,T3,3,'SG03','S'),
'C45':(0,11,0,0,1,None,None,None,'B'),'C46':(5,0,0,0,1,T3,3,'SG03','S'),'C47':(10,0,0,0,3,None,None,None,'P'),'C48':(5,0,0,1,1,None,None,None,'P'),
'C49':(0,16,0,0,1,PG,3,None,'B'),'C57':(2,0,0,2,0,None,None,None,'P'),'C65':(7,0,1,0,2,None,None,None,'P'),'C58':(2,0,1,1,-1,None,None,None,'P'),'C66':(11,0,0,0,3,T3,3,'SG03','S'),
'C23':(2,4,0,0,1,None,None,None,'P'),'C22':(0,0,3,1,-1,None,None,None,'P'),'C21':(3,3,0,1,1,None,None,None,'P'),'C24':(6,0,0,0,1,None,None,None,'B'),
'C50':(1,4,0,1,1,PG,2,None,'S'),'C51':(4,6,0,0,2,PG,3,None,'S'),'C52':(0,9,0,2,1,PG,2,None,'S'),'C54':(3,5,0,1,1,PG,3,None,'S'),'C53':(9,0,0,0,2,BH,3,None,'B'),
'C61':(2,2,0,2,0,None,None,None,'P'),'C69':(2,8,0,0,2,PG,2,None,'S'),'C62':(2,3,0,2,-1,None,None,None,'P'),'C70':(0,17,0,0,2,PG,3,None,'S'),
'C05':(3,0,0,0,0,BH,4,None,'S'),'C07':(1,0,0,1,0,None,None,None,'P'),'C30':(3,0,0,0,1,BH,3,None,'S'),'C33':(3,0,0,1,0,BH,5,None,'S'),
'C06':(5,0,0,0,1,BH,4,None,'S'),'C31':(0,10,0,0,0,None,None,None,'B'),'C32':(4,0,0,1,1,None,None,None,'P'),'C34':(6,0,0,0,1,BH,4,None,'S'),'C08':(9,0,0,0,2,BH,5,None,'S'),
'C59':(2,0,0,1,0,None,None,None,'P'),'C67':(5,0,0,0,1,BH,3,None,'S'),'C60':(2,0,0,3,1,None,None,None,'P'),'C68':(10,0,0,1,1,None,None,None,'P'),
}
assert set(N)==set(OLD), set(OLD)^set(N)
def rows(n=N):
    return [dict(card_id=i,self_plus=v[0],opp_minus=v[1],guard=v[2],draw=v[3],gaffe=v[4],special=v[5],special_value=v[6],target_segment_id=v[7]) for i,v in n.items()]
if __name__=='__main__':
    import sys,collections
    json.dump(rows(),open('/tmp/claude-0/s/720573873230/scratchpad/s70/%s.json'%(sys.argv[1] if len(sys.argv)>1 else 'draft'),'w'))
    print({s:dict(collections.Counter(N[i][8] for i in N if OLD[i]['suit']==s)) for s in {c['suit'] for c in OLD.values()}})
