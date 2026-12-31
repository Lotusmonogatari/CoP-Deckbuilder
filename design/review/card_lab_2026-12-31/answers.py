import json
# id: gain, attack, guard, draw, gaffe, which announced move, where the bonus goes, size
A={
'C02':(1,1,4,0,0,'attack','opp',4),'C27':(3,0,2,0,0,'gain','gain',3),
'C09':(4,0,0,0,0,'attack','gain',3),'C35':(0,6,0,0,0,'gain','opp',5),
'C15':(2,4,0,2,0,'attack','gain',3),'C42':(3,2,0,2,0,'gain','gain',3),
'C18':(5,0,2,0,1,'attack','gain',3),'C17':(3,0,0,0,1,'gain','gain',3),
'C21':(3,2,0,1,1,'attack','opp',4),'C23':(2,3,0,0,1,'gain','opp',4),
'C31':(0,8,0,0,0,'attack','opp',5),'C32':(3,0,0,1,1,'gain','gain',3)}
rows=[dict(card_id=i,self_plus=v[0],opp_minus=v[1],guard=v[2],draw=v[3],gaffe=v[4],special=('attack_' if v[6]=='opp' else '')+'answer_'+v[5],special_value=v[7],target_segment_id=None) for i,v in A.items()]
if __name__=='__main__': json.dump(rows,open('/tmp/claude-0/s/720573873230/scratchpad/s71/answers.json','w'))
