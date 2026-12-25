import sys; sys.path.insert(0,'/home/user/CoP-Deckbuilder/tools/workbook')
from wbx import WB
w=WB('/home/user/CoP-Deckbuilder/design/Game_Workbook.xlsx')
NOTE="City looks abroad (2026-12-25, Cameron's mockups). Claude's draft."
T=[
('colour',dict(ground='#04040A',panel='#07070F',panel_edge='#4A4F82',paper='#07070F',paper_alt='#12132A',ink_on_dark='#F3F7FF',ink_on_paper='#F3F7FF',ink_quiet='#C3CBE4',
 accent='#6AD6FF',warning='#FF9A9A',ok='#7DE8B4',seat_player='#6AD6FF',seat_undecided='#1B1C33',
 brief_ground='#04040A',brief_on_ground='#F3F7FF',brief_on_ground_muted='#C3CBE4',brief_card='#05050C',brief_ink='#F3F7FF',brief_muted='#C3CBE4',brief_tile='#0A0A16',
 brief_accent='#6AD6FF',brief_on_accent='#04121A',brief_hot='#FF5CAB',frame_up='#7DE8B4',frame_down='#FF9A9A',scrim='#04040A',alarm='#D81E6E',
 scroll_paper='#07070F',scroll_ink='#F3F7FF',scroll_muted='#C3CBE4',scroll_edge='#4A4F82',scroll_kicker='#7FDDFF',scroll_rule_line='#4A4F82',scroll_dots='#4A4F82',scroll_fibre='#1B1C33',
 scroll_roller_top='#A9E8FF',scroll_roller_mid='#1FB8FF',scroll_roller_bottom='#A9E8FF',scroll_cap='#F3F7FF',scroll_seal='#D81E6E',scroll_seal_ink='#FFF0F7',scroll_cord='#FF3D9A',scroll_row_shadow='#04040A',
 line_a='#A9E8FF',glow_a='#1FB8FF',fill_a='#05050C',line_b='#FFB4D6',glow_b='#FF3D9A',fill_b='#0A0409',
 quiet_fill='#07070F',quiet_edge='#4A4F82',label='#7FDDFF',label_b='#FFA8CF',title='#FFF0F7',title_glow='#FF3D9A',sign='#DDF6FF',sign_glow='#1FB8FF',
 button='#FF5CAB',button_ink='#14020B',button_glow='#FF3D9A',button_two='#04040A',button_two_ink='#F3F7FF',energy_on='#6AD6FF',energy_off='#6F76AE',
 bar_player='#6AD6FF',bar_undecided='#1B1C33',bar_opponent='#FF5CAB',intent='#16040F',intent_ink='#FFE6F2')),
('font',dict(display='TiltNeon',body='ZenKakuGothicNew-Medium',strong='ZenKakuGothicNew-Bold',sign='ZenMaruGothic-Bold')),
('radius_px',dict(panel='10',button='26',chip='10')),
('shape',dict(frame='neon',energy='lamp',line_px='2',glow_px='9')),
('art',dict(ground='CITY_TOKYO_GROUND',map='CITY_TOKYO_MAP',window='CITY_TOKYO_SKYLINE',sign='東京')),
]
rows=w.rows('UI Styles'); have={(r.get('B'),r.get('C'),r.get('D')) for r in rows.values()}
n=max(int(r['A'][2:]) for r in rows.values() if r.get('A','').startswith('US') and r['A'][2:].isdigit())
new=[]
for g,d in T:
    for k,v in d.items():
        if ('city_tokyo',g,k) in have: continue
        n+=1; new.append({'A':'US%03d'%n,'B':'city_tokyo','C':g,'D':k,'E':v,'F':NOTE})
if new: w.append_rows('UI Styles',new)
r=w.rows('Regions')
if r[1].get('J')!='Look':
    for c,h in zip('JKLM',['Look','Hall Picture','Media Picture','Caucus Picture']): w.set_cell('Regions',1,c,h,style_from=1)
    for c,v in zip('JKLM',['city_tokyo','CITY_TOKYO_HALL','CITY_TOKYO_MEDIA','CITY_TOKYO_CAUCUS']): w.set_cell('Regions',w.find_row('Regions','RG01'),c,v)
if not any(x.get('A')=='city_battle_figures' for x in w.rows('Rules').values()):
    w.append_rows('Rules',[{'A':'city_battle_figures','B':'chest_up','C':'["chest_up", "full"]','D':"In a battle abroad, how are the two people drawn over the city's room?",
     'E':'{"chest_up": "Large, from the chest up, with the speech box over their lower half (the mockup).", "full": "Whole figures, head to foot, standing in the room."}',
     'F':"City looks abroad (2026-12-25). Cameron wants to try both with the real character art."}])
TX=[('city.levels_title','Levels in {city}','city'),('city.hours_left','{count} h left','count'),('city.choose_level','Choose a Level',None),('city.back_to_map','Back to the Map',None),
('city.map_back','‹ Map',None),('city.energy','{current} / {limit} energy','current, limit'),
('city.look_locked','You are in {city}, so everything wears its look. Your own look comes back when you are home in Sapporo.','city')]
tr=w.rows('Text'); print(tr[1]); last=tr[max(tr)]; print(last)
keys={x.get('A') for x in tr.values()}
add=[]
for k,e,p in TX:
    if k in keys: continue
    d={'A':k,'B':'City looks abroad','C':e,'E':'(Claude draft, 2026-12-25)'}
    if p: d['D']=p
    add.append(d)
if add: w.append_rows('Text',add)
w.save()
