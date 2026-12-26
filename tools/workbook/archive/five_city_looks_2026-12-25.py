import sys; sys.path.insert(0,'/home/user/CoP-Deckbuilder/tools/workbook')
from wbx import WB
w=WB('/home/user/CoP-Deckbuilder/design/Game_Workbook.xlsx')
NOTE="City looks abroad (2026-12-25, Cameron's mockups). Claude's draft."

def colours(ground,on,soft,panel,panel_edge,card,ink,muted,quiet,quiet_edge,accent,on_accent,label,label_b,line,button,button_ink,two,two_ink,two_edge,good,bad,g_good,g_bad,hot,**more):
    """One city's colours: on/soft are the inks on the ground and on plates, ink/muted the inks on cards and quiet panels."""
    d=dict(ground=ground,panel=panel,panel_edge=panel_edge,paper=card,paper_alt=quiet,ink_on_dark=on,ink_on_paper=ink,ink_quiet=soft,accent=accent,warning=g_bad,ok=g_good,
     seat_player=accent,brief_ground=ground,brief_on_ground=on,brief_on_ground_muted=soft,brief_card=card,brief_ink=ink,brief_muted=muted,brief_tile=quiet,brief_accent=accent,
     brief_on_accent=on_accent,brief_hot=hot,frame_up=good,frame_down=bad,scrim='#04040A',alarm=hot,
     scroll_paper=card,scroll_ink=ink,scroll_muted=muted,scroll_edge=quiet_edge,scroll_kicker=label,scroll_rule_line=quiet_edge,scroll_dots=quiet_edge,scroll_fibre=quiet,
     scroll_roller_top=accent,scroll_roller_mid=accent,scroll_roller_bottom=accent,scroll_cap=line,scroll_seal=hot,scroll_seal_ink='#FFF6E4',scroll_cord=hot,scroll_row_shadow='#04040A',
     line_a=line,fill_a=card,line_b=line,fill_b=card,quiet_fill=quiet,quiet_edge=quiet_edge,label=label,label_b=label_b,label_ground=on,
     button=button,button_ink=button_ink,button_two=two,button_two_ink=two_ink,button_two_edge=two_edge,letter=accent,letter_ink=on_accent,picture_edge=line,intent_edge=line,goal_ring=hot)
    d.update(more); return d

STONE=dict(display='Cinzel-Bold',heading='Cinzel-Bold',body='ShipporiMinchoB1-Medium',strong='ShipporiMinchoB1-Bold',sign='ShipporiMinchoB1-Bold')
C={}
C['city_rome']=('RG04','ROME',[
('colour',colours('#C9B48F','#2E2114','#4A3721','#E9DDC3','#5E4A30','#EFE5CF','#2E2114','#4A3721','#E9DDC3','#5E4A30','#8E3A20','#FFF6E4','#7A2F19','#4A5A22','#6B563A',
  '#8E3A20','#FFF6E4','#E9DDC3','#2E2114','#5E4A30','#3E5E1E','#8A1414','#33521A','#7A0E0E','#A3261A',
  title='#4A3721',title_shadow='#FBF4E2',sign='#4A3721',lip='#6B563A',button_edge='#3F160A',button_lip='#3F160A',button_two_lip='#5E4A30',blocked_fill='#D6C7A6',blocked_edge='#84704F',blocked_ink='#4A3721',
  label_ground='#5E2412',energy_on='#C98A2E',energy_off='#4A3721',seat_undecided='#8C7552',bar_player='#A34A2A',bar_mark_a='#5E2814',bar_opponent='#F0E5CC',bar_mark_b='#84704F',bar_undecided='#8C7552',bar_edge='#2E2114',
  intent='#6E0E0E',intent_ink='#FFF6E4',intent_edge='#FBF4E2')),
('font',STONE),('radius_px',dict(panel='4',button='3',chip='3',pill='3')),
('shape',dict(place='numeral',place_inset_px='20',place_name_px='15.5',place_px='84',energy='coin',bar='bricks',sides='1',slab='1',line_px='2',quiet_line_px='2',glow_px='0',lip_px='5',button_line_px='2',button_lip_px='4',button_two_lip_px='4',
  letter_radius_px='3',intent_radius_px='3',quiet_opacity='1',map_title_px='50',map_title_drop_px='56',map_title_align='center',title_shadow_x='0',title_shadow_y='2',map_top_px='320',ground_top_px='40')),
('art',dict(grain='CITY_ROME_GRAIN')),
])
C['city_washington']=('RG02','WASHINGTON',[
('colour',colours('#EDEFDC','#14301F','#2B4636','#F6F7EA','#1F4A34','#F6F7EA','#14301F','#2B4636','#F6F7EA','#1F4A34','#1F4A34','#F6F7EA','#8E2323','#1F4A34','#1F4A34',
  '#1F4A34','#F6F7EA','#F6F7EA','#14301F','#1F4A34','#1F6B3A','#8E2323','#1F6B3A','#8E2323','#8E2323',
  title='#14301F',title_shadow='#8FB29B',sign='#14301F',inner='#1F4A34',button_edge='#14301F',button_inner='#B9CDBB',button_two_inner='#1F4A34',blocked_fill='#DCE0CB',blocked_edge='#5E7A68',blocked_ink='#2B4636',
  label_ground='#1F4A34',energy_on='#1F4A34',energy_off='#1F4A34',seat_undecided='#C9D3BC',bar_player='#1F4A34',bar_mark_a='#7FA38C',bar_opponent='#F6F7EA',bar_mark_b='#8E2323',bar_undecided='#C9D3BC',bar_edge='#14301F',
  intent='#FFFFFF',intent_ink='#8E2323',intent_edge='#8E2323',line_b='#8E2323')),
('font',dict(STONE,display='CityEngraved-Black',heading='CityEngraved-Black')),('radius_px',dict(panel='2',button='2',chip='2',pill='2')),
('shape',dict(place='rosette',place_px='84',energy='star',bar='engraved',sides='1',line_px='2',quiet_line_px='2',glow_px='0',inner_px='1',inner_at='3',button_line_px='2',button_inner_px='1',button_two_inner_px='1',blocked_dash='1',
  letter_radius_px='2',intent_radius_px='2',quiet_opacity='1',map_title_px='33',map_title_width_px='232',place_name_px='15',title_shadow_x='2',title_shadow_y='2',map_top_px='300',ground_top_px='40')),
('art',{}),
])
C['city_lima']=('RG03','LIMA',[
('colour',colours('#4A0E28','#FCEFD6','#F3D9B4','#4A0E28','#F4AE2A','#FCEFD6','#2B0A18','#54303F','#FCEFD6','#F4AE2A','#B0203E','#FFF6E4','#9A1734','#0B5A63','#F4AE2A',
  '#F4AE2A','#2B0A18','#4A0E28','#FCEFD6','#F4AE2A','#1D5E3C','#9A1734','#A9E5B8','#FFC2B0','#B0203E',
  title='#FCEFD6',title_shadow='#2B0A18',sign='#FCEFD6',line_b='#0F6F7A',button_edge='#FCEFD6',blocked_fill='#D9C6AE',blocked_edge='#7B2A3E',blocked_ink='#54303F',
  label_ground='#F9C75A',energy_on='#B0203E',energy_off='#2B0A18',seat_undecided='#D9BFA0',bar_player='#B0203E',bar_mark_a='#F4AE2A',bar_opponent='#0F6F7A',bar_mark_b='#FCEFD6',bar_undecided='#D9BFA0',bar_edge='#2B0A18',
  intent='#B0203E',intent_ink='#FFF6E4',intent_edge='#F4AE2A',mark_a='#B0203E',mark_b='#0F6F7A',mark_c='#C9800C',mark_d='#B0203E')),
('font',dict(display='Bungee',heading='ZenKakuGothicNew-Bold',body='ZenKakuGothicNew-Medium',strong='ZenKakuGothicNew-Bold',sign='ZenKakuGothicNew-Bold')),('radius_px',dict(panel='0',button='0',chip='0',pill='0')),
('shape',dict(place='woven',place_px='88',energy='diamond',bar='woven',sides='2',line_px='3',quiet_line_px='3',glow_px='0',button_line_px='3',blocked_dash='1',
  letter_radius_px='0',intent_radius_px='0',quiet_opacity='1',map_title_px='56',title_shadow_x='4',title_shadow_y='4',map_top_px='280',ground_top_px='60')),
('art',{}),
])
C['city_beijing']=('RG05','BEIJING',[
('colour',colours('#A8231B','#FFF3DC','#FFE3BF','#123E6B','#EDC25A','#7A1512','#FFF3DC','#F6DDB8','#123E6B','#EDC25A','#EDC25A','#2A1210','#FFD98A','#BFE0D2','#EDC25A',
  '#EDC25A','#2A1210','#123E6B','#FFF3DC','#EDC25A','#A9E5C4','#FFC2B0','#A9E5C4','#FFC2B0','#D8311F',
  title='#EDC25A',title_shadow='#071E36',sign='#EDC25A',lip='#F5F7F9',button_edge='#FFF0C2',blocked_fill='#3A2A3A',blocked_edge='#9A8A72',blocked_ink='#EADBC2',
  label_ground='#FFE3A3',energy_on='#D8311F',energy_off='#EDC25A',seat_undecided='#0A2542',bar_player='#EDC25A',bar_mark_a='#FFF6DC',bar_opponent='#17695A',bar_mark_b='#BFE0D2',bar_undecided='#0A2542',bar_edge='#EDC25A',
  intent='#7A1512',intent_ink='#FFF3DC',intent_edge='#EDC25A',goal_ring='#FFFFFF')),
('font',dict(display='NotoSerifSC-Black',heading='NotoSerifSC-Bold',body='ZenKakuGothicNew-Medium',strong='ZenKakuGothicNew-Bold',sign='NotoSerifSC-Black')),('radius_px',dict(panel='3',button='6',chip='3',pill='6')),
('shape',dict(place='studs',place_px='84',energy='lantern',bar='studs',sides='1',line_px='2',quiet_line_px='2',glow_px='0',lip_px='-4',lip_seasons='Winter, Spring',button_line_px='2',
  letter_radius_px='15',intent_radius_px='6',quiet_opacity='1',map_title_px='32',map_title_drop_px='69',place_name_px='15.5',map_title_align='center',map_sign='beside',title_shadow_x='0',title_shadow_y='2',map_top_px='190',map_bottom_px='160',ground_bottom_px='60')),
('art',dict(sign='北京')),
])
C['city_singapore']=('RG06','SINGAPORE',[
('colour',colours('#E5F4EE','#0E4747','#24544F','#FFFDF6','#0E4747','#FFFDF6','#0E4747','#24544F','#FFFDF6','#0E4747','#0E4747','#FFFDF6','#8C2B10','#1B5F57','#FFFDF6',
  '#A93A1C','#FFFFFF','#FFFDF6','#0E4747','#0E4747','#14583E','#94290F','#14583E','#94290F','#A93A1C',
  title='#0E4747',title_shadow='#FFFDF6',sign='#0E4747',fill_a='#BDE6D6',fill_b='#F7B0A2',fill_c='#FFE39C',fill_d='#BFE3F2',line_c='#FFFDF6',line_d='#FFFDF6',lip='#0E4747',ring='#0E4747',
  button_edge='#FFFDF6',button_ring='#A93A1C',blocked_fill='#DCE4E0',blocked_edge='#5E7D79',blocked_ink='#24544F',picture_edge='#0E4747',
  label_ground='#A93A1C',energy_on='#2A8C82',energy_off='#0E4747',energy_core='#FFE39C',seat_undecided='#D5E6E0',bar_player='#2A8C82',bar_mark_a='#BDE6D6',bar_opponent='#E77F6E',bar_mark_b='#FFE39C',bar_undecided='#D5E6E0',bar_edge='#0E4747',
  intent='#A93A1C',intent_ink='#FFFFFF',intent_edge='#FFFDF6',mark_a='#1F7A70',mark_b='#B0432C',mark_c='#3B7F4C',mark_d='#2F6C93')),
('font',dict(display='CityShophouse',heading='ZenKakuGothicNew-Bold',body='ZenKakuGothicNew-Medium',strong='ZenKakuGothicNew-Bold',sign='ZenKakuGothicNew-Bold')),('radius_px',dict(panel='8',button='26',chip='12',pill='16')),
('shape',dict(place='shutter',foot_plate='1',place_px='88',energy='tile',bar='tiles',sides='4',line_px='3',quiet_line_px='2',glow_px='0',lip_px='5',lip_opacity='0.35',ring_px='2',button_line_px='3',button_ring_px='2',button_two_line_px='2',blocked_dash='1',
  letter_radius_px='15',intent_radius_px='18',quiet_opacity='1',map_title_px='50',title_shadow_x='0',title_shadow_y='3',map_top_px='280',ground_top_px='60')),
('art',{}),
])
# The names the new boxes ask for, in Tokyo's own values, so its look stays exactly as it was.
TOKYO=[('colour',dict(label_ground='#7FDDFF',blocked_fill='#07070F',blocked_edge='#4A4F82',blocked_ink='#C3CBE4',letter='#6AD6FF',letter_ink='#04121A',button_two_edge='#A9E8FF',picture_edge='#A9E8FF',
  bar_edge='#4A4F82',goal_ring='#FF5CAB',intent_edge='#FFB4D6')),('font',dict(heading='ZenKakuGothicNew-Bold')),('radius_px',dict(pill='18')),('shape',dict(place='sign',bar='neon'))]

rows=w.rows('UI Styles'); have={(r.get('B'),r.get('C'),r.get('D')):n for n,r in rows.items()}
n=max(int(r['A'][2:]) for r in rows.values() if r.get('A','').startswith('US') and r['A'][2:].isdigit())
new=[]; changed=0
def put(style,groups):
    global n,changed
    for g,d in groups:
        for k,v in d.items():
            if (style,g,k) in have:
                at=have[(style,g,k)]
                if rows[at].get('E')!=v: w.set_cell('UI Styles',at,'E',v); changed+=1
                continue
            n+=1; new.append({'A':'US%03d'%n,'B':style,'C':g,'D':k,'E':v,'F':NOTE})
# Tokyo's row 'frame' named nothing the game reads: it now says how many frame colours take turns down a page.
if ('city_tokyo','shape','frame') in have:
    at=have[('city_tokyo','shape','frame')]; w.set_cell('UI Styles',at,'D','sides'); w.set_cell('UI Styles',at,'E','2'); have[('city_tokyo','shape','sides')]=at
put('city_tokyo',TOKYO)
for look,(region,name,groups) in C.items():
    dict(groups)['art'].update(ground='CITY_%s_GROUND'%name,map='CITY_%s_MAP'%name,window='CITY_%s_SKYLINE'%name)
    put(look,groups)
    r=w.find_row('Regions',region)
    if w.rows('Regions')[r].get('J')!=look:
        for c,v in zip('JKLM',[look,'CITY_%s_HALL'%name,'CITY_%s_MEDIA'%name,'CITY_%s_CAUCUS'%name]): w.set_cell('Regions',r,c,v)
if new: w.append_rows('UI Styles',new)
w.save(); print(len(new),'new rows,',changed,'changed')
