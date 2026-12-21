"""Join authored 4D.4 notes with the original 768 directions and check local evidence."""
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
D = ROOT / 'docs/veyr'
R = ROOT / 'reviews/held_sea/4d4'
def read(p):
    return json.loads(p.read_text(encoding='utf-8-sig'))

def dump(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n',encoding='utf8')

rows = read(D/'targets.json')
source = {x['id']: x for x in rows}
assert len(rows)==len(source)==768 and sum(x['scope']=='Game' for x in rows)==680
art = 'art_source/environment/veyr/'
sky = 'ui/veyr.gd'
map_script = 'ui/chart.gd'
menu = 'ui/demo_hud.gd'
cell = 'scripts/intake/intake.gd'
dialogue = 'scripts/count/records.gd'
route = 'scripts/count/second.gd'
yard = 'scripts/count/rusk.gd'
street = 'scripts/veyr/street.gd'
office = 'doors/after/09_reverse'
table = {}

def add(prefix,n,master,scene,condition,ev,decision='create',review='human review',status='campaign',note='',tag=None):
    key = f'{prefix}-{n:02}'
    assert key in source and key not in table
    if '.' not in ev.split('/')[-1]: ev += '.png'
    if master in ('livery','ring','lookout','yoke','workcourt','signet','watch_bay'):
        tag = 'assets/environment/veyr/'+master+'.png'+(' · '+tag if tag else '')
        master = art+master+'.aseprite'
    if not tag: tag = master
    table[key] = dict(id=key,source=master,export=tag,scene=scene,condition=condition,evidence=ev,
                      decision=decision,integration=status,review=review,notes=note)

for n in range(1,17):
    add('TTL',n,'lookout' if n in (13,16) else 'signet' if n==15 else sky if n==14 else 'ring',sky,
        'Startup · '+source[f'TTL-{n:02}']['name'],'unlettered' if n<=13 else 'front',
        'refine' if n in [14,15] else 'create','verified in play')
    ev = 'front front front front valid front options quit_focus opening replace options mixer bindings credits quit_focus recovered'.split()[n-1]
    note = {7:'No input delay. A seating flash is retained under inset panels, but not on the immediate jump to play.',
        9:'Direct when empty. Existing modal only for replacement.',15:'No existing quit confirmation. Quit remains immediate.',16:'Also see protected.png.'}.get(n,'')
    add('MNU',n,'livery' if n in (1,2,7) else menu if n in (8,9,10,11,12,14,15) else 'ui/journal.gd' if n==13 else sky,
        menu,source[f'MNU-{n:02}']['name'],ev,'adapt' if n in (9,15) else 'refine',
        'needs correction' if n==7 else 'verified in play','in progress' if n==7 else 'campaign',note)
    if n<11:
        asset = 'yoke' if n in [4,5] else 'livery' if n in [3,6] else 'ring'
        add('IDL',n,asset,sky,'24 s wall watch · '+source[f'IDL-{n:02}']['name'],'first_frame' if n==1 else 'title.avi',
            review='verified in play' if n in (1,3,4,5,7,8) else 'human review')
    ev = {15:'doors/after/01_cell',16:'doors/after/16_east_open'}.get(n,'unlettered')
    part = 'watch_bay' if n in (4,5,6,7,9,11,12) else 'workcourt' if n==10 else 'ring'
    note = {3:'The rail is local to the near posts.',4:'Stair and signal cage at the right post.',
        5:'Four authored widths in the projecting gallery.',6:'Steps beside the gate lead into shadow.',
        7:'Lit basket and additional high beacon.',9:'Spear against the lamp recess.',
        11:'Shores support the repaired slot behind the carriers.',12:'Zigzag seam and pale repair through the old blocks.',
        16:'Reuses a cropped elevated plate. The Nave itself retains its district perspective.'}.get(n,'')
    rough = n in [3,16]
    add('WAL',n,part,street if n in (10,15,16) else sky,source[f'WAL-{n:02}']['name'],ev,'adapt' if rough else 'create',
        'needs correction' if rough else 'human review','in progress' if rough else 'campaign',note)
    i = [0,0,0,0,1,1,2,14,3,4,4,5,5,-1,-1,0][n-1]
    ev = 'doors/after/16_east_open' if n not in [14,15] else 'unlettered'
    add('VEY',n,'workcourt' if i>=0 else 'ring',street if i>=0 else sky,'Intake shaft, stair and Ropewalk · '+source[f'VEY-{n:02}']['name'],ev,
        'create','human review' if n not in (4,9,13,14) else 'needs correction','in progress' if n in (4,9,13,14) else 'campaign',
        'Window occlusion varies by camera. Inspect the source sheet for cut-off details.' if i>=0 else 'Elevated title plate.',str(i) if i>=0 else None)
    i = [12,12,8,-1,15,15,-1,-1,15,-1,-1,-1,-1,-1,-1,-1][n-1]
    ev = office if n<4 else 'doors/after/16_east_open' if i==15 else 'title.avi'
    add('LAB',n,'workcourt' if i>=0 else 'yoke',street if i>=0 else sky,('Receiving Office' if n<4 else 'Construction court' if i==15 else 'High walk')+' · '+source[f'LAB-{n:02}']['name'],
        ev,'create','human review' if n not in (7,9,10) else 'needs correction','in progress' if n in (7,9,10) else 'campaign',
        'The living carrier is Senn. The close hand, pad and wrist contrast share one timber. Small identity details need an art read.' if i<0 else 'Shared workcourt detail.',str(i) if i>=0 else 'carry_and_regrip')
    i = [10,9,-1,17,9,-1,-2,19,11,11,7,7,6,16,13,-2][n-1]
    ev = office if n in (1,2,4,5) else 'doors/after/07_reverse' if n in (8,9,10,15) else 'title.avi'
    add('ROY',n,'workcourt' if i>=0 else 'yoke' if i==-2 else sky,street if ev!='title.avi' else sky,
        ('Office' if ev==office else 'Count Room' if ev!='title.avi' else 'Watch')+' · '+source[f'ROY-{n:02}']['name'],ev,
        'create','human review' if n not in (8,) else 'needs correction','in progress' if n in (8,) else 'campaign',
        'Courier approaches the guard, then the sealed envelope changes hands. Review the silhouette at 18 seconds.' if n==16 else '',str(i) if i>=0 else None)
    name = 'west_large west long_pad west transfer evidence notes_pad drawer_pull lantern bindings bindings three_replies surveyed surveyed surveyed surveyed'.split()[n-1]
    tool = [dialogue]*5+['ui/journal.gd',dialogue,'scripts/intake/voices.gd','scripts/intake/voices.gd','ui/veyr_input.gd','ui/veyr_input.gd','scripts/count/speech.gd']+[map_script]*4
    add('DIA',n,'signet' if n in [2,5,15] else tool[n-1],tool[n-1],source[f'DIA-{n:02}']['name'],name,
        'refine' if n in [2,3,5,6,7,10,11,15,16] else 'retain','human review','in progress' if n in [4,7,11] else 'campaign',
        {4:'Keeps Mara named on first contact to preserve the established script.',7:'Instant text has no separate reveal state.',11:'Tested actual defaults. Extremely long custom combinations remain untested.'}.get(n,''))
    ev = 'front title.avi replace valid options armed_pack robe_pack armed_pack armed_pack character_page rose_page west_count mark_count aim respawn victory_count'.split()[n-1]
    tool = sky if n<5 else menu if n==5 or n>11 else 'ui/journal.gd'
    add('HUD',n,tool,tool,source[f'HUD-{n:02}']['name'],ev,'refine' if n<=6 or n==15 else 'retain',
        'verified in play' if n in (1,3,4,5) else 'human review','in progress' if n==2 else 'campaign')

banks = {
 'IDL': ['score.court','wind wood gear stone rope bell chain','ui.note','ui.note metal','leaf','bell lock'],
 'DSN': ['metal lock','chain','shutter wood','lock','chain gate lock','ring metal','gate','door'],
 'SND': ['bell','lock','gear chain','shutter','rope ring','metal lock','-','-','wood','canvas gear','leather ring bell','ring','chain gear crash','wood rope','gate chain lock','lock'],
 'MIX': ['dirt','iron mail plate','cloth','gravel','wood flesh','drink','agony','crash land','mace','blade_rock pierce','-','wood score.pell','flight','lock crash guardian_pain','rope','score.pell']
}
catalog = read(ROOT/'scripts/audio/catalog.json')
sounds = []
for group,events in banks.items():
    for n,events in enumerate(events,11 if group=='IDL' else 1):
        k = f'{group}-{n:02}'
        miss = events=='-'
        name = source[k]['name']
        loc = {'IDL':'Title and opening','DSN':'Prison hardware','SND':'Ninth Intake','MIX':'Prison combat'}[group]
        where = {'IDL':'title.avi','DSN':'full.avi','SND':'full.avi','MIX':'full.avi'}[group]
        who = {'IDL':'scripts/audio/orchestra.gd','DSN':cell,'SND':cell,'MIX':'scripts/audio/foley.gd'}[group]
        if group=='SND' and n>=14: who = 'scripts/count/places.gd'
        if group=='DSN' and 4<=n<8: who = route
        if group=='MIX' and n>=9: who = 'scripts/count/count_mix.gd'
        if group=='SND' and n in (15,16) or group=='MIX' and n==10: where = 'wash.avi'
        if group=='DSN' and n in (6,8) or group=='SND' and n in (8,): where = 'return.avi'
        if group=='MIX' and n in (4,6,7,8): where = 'hero/ropewalk_mix.avi'
        if miss: where = 'queue.json'
        paths = [p for e in events.split() if e in catalog for p in catalog[e]['files']]
        status = 'blocked' if miss else 'in progress' if k in ('IDL-11','IDL-12','MIX-16') else 'campaign'
        comment = 'Caption only. Voice access and cast pending.' if miss else 'Local substitution or retained event. No new take approved.'
        add(group,n,'tools/audio/veyr.json' if miss else events,who,loc+' · '+name,where,'adapt','unseen' if miss else 'human review',status,comment,', '.join(paths) or 'ui/preferences.gd' if not miss else 'Pending')
        sounds.append(dict(id=k,condition=name,scene=who,local=events,files=paths,evidence=where,status=status,credits=0))
for k in ['LAB-02','ROY-08','ROY-16']:
    table[k]['source'] += ' + '+art+'watch_bay.aseprite'
    table[k]['export'] += ' + assets/environment/veyr/watch_bay.png'
# Time ranges read or inspected during this pass. Subjective sign-off is separate.
seen = """WAL-01 WAL-02 WAL-06 WAL-13 WAL-14 WAL-15 LAB-04 LAB-11 LAB-12 LAB-13 LAB-16
ROY-01 ROY-03 ROY-06 ROY-09 ROY-10 DIA-01 DIA-02 DIA-05 DIA-06 DIA-10 DIA-12 DIA-13 DIA-14
DIA-15 DIA-16 HUD-06 HUD-07 HUD-08 HUD-09 HUD-10 HUD-11 HUD-12 HUD-13 HUD-14 HUD-15 HUD-16
MIX-06 MIX-07 MIX-08 MIX-12 MIX-13 MIX-14 SND-04 SND-05 SND-09 SND-11 SND-15 SND-16""".split()
for k in seen:
    if table[k]['integration']=='campaign': table[k]['review']='verified in play'
table['HUD-07']['evidence']='armed_pack.png'
table['SND-09']['evidence']='return.avi'
table['SND-16']['evidence']='wash.avi'
table['DIA-06']['evidence']='notes_pad.png'
table['DIA-10']['evidence']='long_pad.png'
table['DIA-11']['evidence']='remapped.png'
table['DIA-02']['evidence']='west_large.png'
table['DIA-03']['evidence']='quiet_pad.png'
table['HUD-13']['notes']='See bare, empty, two and three PNGs for isolated charge probes.'
for k in ['WAL-03','VEY-04','VEY-09','VEY-13','VEY-14','LAB-07','LAB-09','LAB-10','ROY-08']:
    table[k]['source'] += ' + '+art+'coping.aseprite'
    table[k]['export'] += ' + assets/environment/veyr/coping.png'
    table[k].update(integration='campaign',review='human review')
    if k.startswith('VEY'): table[k].update(evidence='court_view.png',notes='The small parts cross between the Intake, east opening and Ropewalk. Inspect the native layer separately for occlusion.')
table['WAL-03'].update(notes='Additional rail behind the labor line on the high walk.',evidence='front.png')
table['LAB-02']['evidence']='press_board.png'
table['LAB-09']['evidence']='front.png'
table['LAB-07']['notes']='Living porter doubles as the mason on this shift. The binding moves with the regrip.'
table['LAB-10']['notes']='Pinned patch in the slate shoulder, timing locked to the delayed chest movement.'
table['ROY-08'].update(evidence='double_wax.png',notes='The same pair of impressions is visible under the shutter above the city.')
table['DIA-04'].update(integration='campaign',review='verified in play',evidence='west_large.png',notes='The speaker in the next cell is named after the first instructions or release, using existing remembered flags.')
table['DIA-07'].update(integration='campaign',review='human review',notes='Immediate line display with mapped Next and Skip actions. When the full legend is too wide, recall stays available from the journal.')
for key in ['MNU-07','HUD-02']:
    table[key].update(integration='campaign',review='human review',evidence='pressed.png',notes='One brief inset in the transition to a panel. New Game and Continue keep their immediate input path.')
table['DIA-11'].update(integration='campaign',review='verified in play',evidence='long_key.png',notes='F10 and keypad multiply tested as runtime bindings. Long lists select a single primary key on the action strip.')
table['WAL-16'].update(source=art+'ring.aseprite',export='assets/environment/veyr/ring.png',integration='campaign',review='human review',evidence='nave_clerestory.png',scene='scripts/veyr/stones.gd · nave',notes='High western lancet reveals the receding return, using a cropped segment shared with the neighboring skyline.')
dump(D/'front.json',list(table.values()))
for key in ['doors','motion','cast']:
    file = D/(key+'.json')
    if not file.exists(): continue
    items = read(file)
    for entry in items:
        k = entry['id']
        assert k not in table and k in source, k
        table[k] = entry
for k,entry in table.items():
    for field in ('source','export','scene','condition','decision','integration','review','evidence','notes'):
        if field in entry:
            source[k][field] = entry[field]
dump(D/'targets.json',rows)
dump(R/'register.json',rows)
dump(R/'sound_log.json',sounds)
print('Registered', len(table), 'of',len(rows))
for field in ['decision','integration','review']:
    print(field,Counter(t[field] for t in rows))
print('Pending evidence',Counter(t['evidence'] for t in rows if t['evidence'] and not (R/t['evidence'].split('#')[0]).exists()).most_common(20))
