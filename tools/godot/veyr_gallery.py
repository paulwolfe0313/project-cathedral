"""Split local Godot MJPEG/PCM without re-encoding and index actual frame markers."""
from pathlib import Path
import json, re, struct, wave, array, math

ROOT = Path(__file__).resolve().parents[2] / 'reviews/held_sea/4d4'

def unpack(name):
    original = ROOT / (name + '.avi')
    proof = ROOT / 'clips' / name / 'index.json'
    if proof.exists() and proof.stat().st_mtime>original.stat().st_mtime:
        return json.loads(proof.read_text(encoding='utf8'))
    raw = original.read_bytes()
    video = ROOT / 'clips' / name
    video.mkdir(parents=True, exist_ok=True)
    assert raw[:4]==b'RIFF' and raw[8:12]==b'AVI '
    idx = raw.index(b'strf',raw.index(b'auds'))+8
    codec, channels, hz, _, _, bits = struct.unpack_from('<HHIIHH',raw,idx)
    assert (codec,channels,bits)==(1,2,16)
    pos = raw.index(b'movi')+4
    seq = 0
    pcm = bytearray()
    while pos+8<=len(raw):
        code, n = struct.unpack_from('<4sI',raw,pos)
        pos += 8
        if code == b'idx1': break
        data = raw[pos:pos+n]
        if code in (b'00db',b'00dc'):
            assert data[:2]==b'\xff\xd8'
            (video / ('%05d.jpg'%seq)).write_bytes(data)
            seq += 1
        elif code == b'01wb':
            pcm.extend(data)
        else:
            raise ValueError(code)
        pos += n + (n % 2)
    fps = round(1_000_000/struct.unpack_from('<I',raw,raw.index(b'avih')+8)[0])
    assert abs(len(pcm)/(hz*4)-seq/fps)<.1
    with wave.open(str(video/'mix.wav'),'wb') as sound:
        sound.setparams((2,2,hz,0,'NONE',''))
        sound.writeframes(pcm)
    key = name + ('_movie' if name.startswith('hero/') else '') if '/' in name else 'film_' + name
    if name=='title': key = 'title'
    log = (ROOT / (key + '.log')).read_text(encoding='utf8')
    assert 'checks, 0 failed' in log and 'ERROR:' not in log
    markers = {key:int(frame) for key,frame in re.findall(r'(?:NINTH|VEY) (\w+) draw (\d+) tick',log)}
    markers.update({label:int(frame) for label,frame in re.findall(r'CHAPTER (\w+) frame=(\d+)',log)})
    markers['begin'] = 0
    if name=='hero/ropewalk_mix':
        markers.update(jump=73, edge=183, cry=204, brace=220, bait=260, sip=323, top=647, fatal=690)
    if name=='rusk/yard':
        markers.update(ledger=49, rehearsal=139, free=499, blocked=641, drink=671, under=811, phase=914, pin=1180, victory=1412)
    s = array.array('h',pcm)
    peak = max(abs(min(s)),max(s))
    print(name,seq,fps,len(pcm)/hz/4,'seconds',hz,'Hz peak',peak,'rail samples',s.count(32767)+s.count(-32768))
    assert peak>0
    for label in 'front drawer_pull mark_count check rubbing test_weight scene_voice2 control retry_pin worker sluice cage three_replies cry bait top drink under pin'.split():
        if label not in markers: continue
        a = round(max(0,(markers[label]/fps)-.5)*hz)*4
        chunk = pcm[a:a+hz*4*4]
        samples = array.array('h',chunk)
        rms = math.sqrt(sum(x*x for x in samples)/len(samples))
        print(label,'RMS %.1f dBFS'%(20*math.log10(max(1,rms)/32768)))
        with wave.open(str(ROOT/(label+'_excerpt.wav')),'wb') as part:
            part.setparams((2,2,hz,0,'NONE',''))
            part.writeframes(chunk)
    result = {'marks': markers, 'frames':seq,'fps':fps}
    proof.write_text(json.dumps(result),encoding='utf8')
    return result


def build():
    base = ROOT.parents[2]
    keys = ['title','full','return','wash','hit','hero/ropewalk_mix','rusk/yard','rusk/stone','rusk/drills']
    data = {}
    for k in keys:
        if not (ROOT/(k+'.avi')).exists(): continue
        log = ('title' if k=='title' else k+'_movie' if k.startswith('hero') else k if '/' in k else 'film_'+k)
        txt = (ROOT/(log+'.log')).read_text(encoding='utf8')
        if not 'checks, 0 failed' in txt or 'ERROR:' in txt: continue
        data[k] = unpack(k)
    excerpts = []
    with wave.open(str(ROOT/'listen.wav'),'wb') as reel:
        params = None
        for label in ['front','drawer_pull','mark_count','control','under','pin','worker','sluice','three_replies','cry','top','drink']:
            file = ROOT/(label+'_excerpt.wav')
            if not file.exists(): continue
            with wave.open(str(file),'rb') as part:
                if params is None:
                    params = part.getparams()
                    reel.setparams(params)
                assert part.getframerate()==params.framerate
                reel.writeframes(part.readframes(part.getnframes()))
            excerpts.append(label)
    # Only reference files on disk. All paths remain relative to this private gallery.
    images = sorted([p.relative_to(ROOT).as_posix()[:-4] for p in ROOT.glob('*.png')])
    stills = set(images)
    for folder in ['hero','rusk','motion','doors/after','doors/before','cast','baseline','wide','double','regression']:
        stills.update(p.relative_to(ROOT).as_posix()[:-4] for p in (ROOT/folder).glob('*.png'))
    from collections import Counter
    reg = json.loads((ROOT/'register.json').read_text(encoding='utf8'))
    summary = {field:dict(Counter(r[field] for r in reg)) for field in ['integration','review']}
    for k,item in data.items():
        folder = ROOT/'clips'/k
        assert item['frames']>0
        assert all(0<=v<item['frames'] for v in item['marks'].values()),k
        assert (folder/'mix.wav').exists() and all((folder/('%05d.jpg'%i)).exists() for i in range(item['frames']))
    payload = {'clips':data,'photos':images,'stills':sorted(stills),'takes':excerpts,'reg':reg,'summary':summary}
    markup = Path(__file__).with_suffix('.template').read_text(encoding='utf8')
    markup = markup.replace('__BUNDLE__',json.dumps(payload,ensure_ascii=False).replace('</','<\\/'))
    (ROOT/'index.html').write_text(markup,encoding='utf8')
    print('Published',len(data),'replays',len(stills),'images',len(reg),'review entries',len(excerpts),'excerpts')

if __name__=='__main__':
    build()
