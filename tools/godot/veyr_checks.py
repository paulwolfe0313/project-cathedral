"""Tally completed runs, trace equivalence, readbacks and the actual frame-time series."""
from pathlib import Path
import re,json,hashlib,collections

base = Path(__file__).resolve().parents[2]
root = base/'reviews/held_sea/4d4'
def read(path):
    return path.read_text(encoding='utf-8-sig')

def report(path,rows):
    (root/path).write_text(json.dumps(rows,indent=2,ensure_ascii=False),encoding='utf8')

def tally(name):
    path = root/(name+'.log')
    log = read(path)
    matches = re.findall(r'(\d+) (?:checks|passed), (\d+) failed',log)
    if re.search(r'^FAIL |ERROR:|WARNING:',log,re.M): raise ValueError('Look at '+name)
    if not matches: raise ValueError('No result for '+name)
    ok,missed = map(int,matches[-1])
    assert not missed
    return ok

traces = [re.findall(r'^VERIFY (.+)$',read(root/f'trace_{hz}.log'),re.M)[0] for hz in (30,60,120)]
assert len(set(traces))==1
assert (root/'still.png').read_bytes()==(root/'still2.png').read_bytes()
groups = {
 'regressions':sorted('regression/'+p.stem for p in (root/'regression').glob('*.log')),
 'saves':[prefix+str(i) for prefix in ('slot_','count_slot_') for i in range(6)],
 'routes':['walk_60_'+route for route in ('normal','alone','skip','blocked','late')]+['run_fresh','trace_30','trace_60','trace_120'],
 'front':['title','title_double','title_wide','count_dialogue_gl','veyr_review_gl','review'],
 'movies':['film_full','film_wash','film_hit','film_return','rusk/yard','rusk/stone','rusk/drills','hero/ropewalk_mix_movie'],
 'doors':['doors/after','doors/turns','doors/shelf'],
 'motion':['motion/veyr_live_motion','motion/veyr_obstruction','motion/veyr_windows','motion/veyr_loader'],
 'cast':['cast/check','cast/stills','cast/cast']
}
by_group = {k:{name:tally(name) for name in names} for k,names in groups.items()}
result = {k:sum(r.values()) for k,r in by_group.items()}
print(result,'total',sum(result.values()), 'runs',sum(map(len,by_group.values())))
report('checks.json', dict(groups=by_group, totals=result, total=sum(result.values()), failed=0, equivalent=traces[0],reduced_motion_identical=True))
performance = {}
for version in ['baseline','current']:
    for res in ['640x360','1280x720']:
        folder = root/'baseline' if version=='baseline' else root
        latest = root/('final_'+res+'.log')
        log = latest if version=='current' and latest.exists() else folder/('performance_'+res+'.log')
        data = read(log)
        assert 'ERROR:' not in data and 'WARNING:' not in data
        series = {}
        for line in data.splitlines():
            if line.startswith('RUN '):
                words = line.split()
                series[words[1]] = {k:float(v) for k,v in zip(words[2::2],words[3::2])}
        peak = float(re.search(r'PEAK ([.\d]+)',data)[1])
        performance[version+' '+res] = dict(steps=series, peak=peak, log=log.relative_to(root).as_posix())
        print(version,res,peak,{key:[series[key][x] for x in ('fps','p95','max')] for key in ('new','fight','nave1','phase','retry2')})
report('frame_times.json',performance)

# Compare original Aseprite files independently of any change in HEAD.
before = json.loads(read(root/'preservation.json'))
assert before['unchanged']
all_arts = []
for name in sorted(before['added']):
    p = base/name
    export = str(name).replace('art_source/','assets/').replace('.aseprite','.json')
    meta = json.loads(read(base/export))
    png = (base/export).with_suffix('.png')
    params = read(Path(str(png)+'.import'))
    assert 'mipmaps/generate=false' in params and 'compress/mode=0' in params, name
    all_arts.append(dict(source=name,export=export,frames=len(meta['frames']),tags=[i['name'] for i in meta['meta'].get('frameTags',[])],sha256=hashlib.sha256(png.read_bytes()).hexdigest()))
print('Originals',before['existing'],'added',len(all_arts),'timeline frames',sum(x['frames'] for x in all_arts),'all tags',sum(len(x['tags']) for x in all_arts))
report('masters.json',all_arts)
