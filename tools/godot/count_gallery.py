"""Split local Godot MJPEG/PCM without re-encoding and index actual frame markers."""
from pathlib import Path
import json, re, struct, wave, array, math

ROOT = Path(__file__).resolve().parents[2] / 'reviews/held_sea/4d3'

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
    log = (ROOT / (key + '.log')).read_text(encoding='utf8')
    assert 'checks, 0 failed' in log and 'ERROR:' not in log
    markers = {key:int(frame) for key,frame in re.findall(r'NINTH (\w+) draw (\d+) tick',log)}
    markers['begin'] = 0
    if name=='hero/ropewalk_mix':
        markers.update(jump=73, edge=183, cry=204, brace=220, bait=260, sip=323, top=647, fatal=690)
    if name=='rusk/yard':
        markers.update(ledger=49, rehearsal=139, free=499, blocked=641, drink=671, under=811, phase=914, pin=1180, victory=1412)
    s = array.array('h',pcm)
    peak = max(abs(min(s)),max(s))
    print(name,seq,fps,len(pcm)/hz/4,'seconds',hz,'Hz peak',peak,'rail samples',s.count(32767)+s.count(-32768))
    assert peak>0
    for label in 'drawer_pull mark_count check rubbing test_weight scene_voice2 control retry_pin worker sluice cage three_replies cry bait top drink under pin'.split():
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

if __name__=='__main__':
    data = {k:unpack(k) for k in ['full','return','wash','hit','hero/ropewalk_mix','rusk/yard','rusk/stone','rusk/drills'] if (ROOT/(k+'.avi')).exists()}
    for key, film in data.items():
        assert film['frames']>0
        folder = ROOT/'clips'/key
        assert (folder/'mix.wav').exists()
        assert all((folder/('%05d.jpg'%i)).exists() for i in range(film['frames']))
    cues = {}
    for key in ['drawer_pull','mark_count','control','under','pin','worker','sluice','three_replies','cry','top']:
        path = key+'_excerpt.wav'
        assert (ROOT/path).exists()
        cues['Mix · '+key.replace('_',' ')] = path
    catalog = json.loads((ROOT.parents[2]/'scripts/audio/catalog.json').read_text(encoding='utf8'))
    for key in ['shutter','rope','ring','lock','chain','crash','wet','agony','land','flight','wood','leaf','blade_rock','guardian_pain']:
        path = '../../../assets/audio/'+catalog[key]['files'][0]
        assert (ROOT/path).is_file(), path
        cues['Source · '+key.replace('_',' ')] = path
    markup = Path(__file__).with_suffix('.template').read_text(encoding='utf8')
    chapters = json.loads(markup.split('const chapters=')[1].split(';\nconst $=')[0])
    for name,mark,_,_ in chapters:
        item = data[name]
        frame = item['marks'][mark] if isinstance(mark,str) else mark
        assert 0<=frame<item['frames']
    stills = json.loads(markup.split('const photos=')[1].split(';\nfor(const [key,title]')[0])
    for key in stills:
        assert (ROOT/(key+'.png')).exists(), key
    markup = markup.replace('/*FILMS*/',json.dumps(data)).replace('/*CUES*/',json.dumps(cues))
    (ROOT/'index.html').write_text(markup,encoding='utf8')
    print(len(data),'films,',len(chapters),'chapters,',len(stills),'stills,',len(cues),'audio samples verified')
