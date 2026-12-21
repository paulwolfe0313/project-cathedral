"""Split Godot's original stereo/MJPEG and publish a private file:// cast viewer."""
import array
import json
import math
from pathlib import Path
import re
import struct
import wave

REPO = Path(__file__).resolve().parents[3]
BASE = REPO / 'reviews/held_sea/4d4/cast'
ASSETS = REPO / 'assets/characters/enemies/veyr_cast'
ROWS = json.loads((REPO / 'scripts/veyr_cast/roster.json').read_text(encoding='utf-8'))


def split():
    log = (BASE/'cast.log').read_text(encoding='utf-8')
    assert 'checks, 0 failed' in log and 'ERROR:' not in log
    chapter = {name: int(frame) for name, frame in re.findall(r'CAST (\w+) draw (\d+)', log)}
    heard = {name: json.loads(cues) for name, cues in re.findall(r'VOICES (\w+) (\[.*\])', log)}
    assert len(chapter) == len(heard) == len(ROWS) == 24
    # The first deferred call has no previous present. Subsequent chapter
    # markers are logged from frame_post_draw, before the counter advances.
    offset = 1 if list(chapter.values())[:2] == [0,119] else 0
    for i, (name, value) in enumerate(chapter.items()):
        assert value + (offset if i else 0) == i*120
        chapter[name] = i*120
    # Stream chunks in order to avoid holding an entire gallery in memory.
    frames = 0
    pcm = bytearray()
    with (BASE/'cast.avi').open('rb') as src:
        head = src.read(65536)
        assert head[:4] == b'RIFF' and head[8:12] == b'AVI '
        codec, channels, hz, _, _, bits = struct.unpack_from('<HHIIHH', head, head.index(b'strf', head.index(b'auds')) + 8)
        fps = round(1_000_000 / struct.unpack_from('<I', head, head.index(b'avih') + 8)[0])
        assert (codec, channels, bits, fps) == (1, 2, 16, 30)
        src.seek(head.index(b'movi') + 4)
        while block := src.read(8):
            code, size = struct.unpack('<4sI', block)
            if code == b'idx1':
                break
            raw = src.read(size)
            if size & 1:
                src.read(1)
            if code in (b'00db', b'00dc'):
                assert raw[:2] == b'\xff\xd8'
                if frames in chapter.values():
                    folder = BASE / next(k for k,v in chapter.items() if v == frames)
                    folder.mkdir(exist_ok=True)
                    last = frames
                if frames >= min(chapter.values()) and frames - last < 120:
                    (folder / ('%03d.jpg' % (frames-last))).write_bytes(raw)
                frames += 1
            elif code == b'01wb':
                pcm.extend(raw)
            else:
                raise ValueError(code)
    assert abs(len(pcm) / (hz*4) - frames/fps) < .1
    report = {}
    for entry in ROWS:
        name = entry['stem']
        start = round(chapter[name]*hz/fps)*4
        clip = pcm[start:start+4*hz*4]
        with wave.open(str(BASE/name/'mix.wav'), 'wb') as wav:
            wav.setparams((2,2,hz,0,'NONE',''))
            wav.writeframes(clip)
        samples = array.array('h', clip)
        db = 20*math.log10(max(1, math.sqrt(sum(x*x for x in samples)/len(samples)))/32768)
        peak = max(abs(min(samples)), max(samples))
        assert all((BASE/name/('%03d.jpg' % i)).exists() for i in range(120))
        assert peak > 0 and len(clip) == hz*16
        info = dict(start=chapter[name], rms_dbfs=round(db,2), peak=peak,
                    rails=samples.count(32767)+samples.count(-32768), events=heard[name])
        report[name] = info
        entry['heard'] = heard[name]
        durations = json.loads((ASSETS/(name+'.json')).read_text(encoding='utf-8'))['frames']
        entry['starts'] = [sum(r['duration'] for r in durations[:j]) for j in range(32)]
        first = entry['starts'][entry['cues'][0][0]-1]
        intro = samples[:int(hz*2*(first-90)/1000)]
        info['lead_peak'] = max(abs(min(intro)), max(intro))
        info['first_mark_ms'] = first
        info['first_above_minus_43_dbfs_ms'] = next((round(i*500/hz) for i,v in enumerate(samples) if abs(v)>232), None)
        print(name, info)
    (BASE/'signals.json').write_text(json.dumps(report,indent=2),encoding='utf-8')


def register():
    reg = []
    for i,r in enumerate(ROWS):
        for k in range(3):
            ident = r['id'][:4]+('%02d' % (int(r['id'][4:])+k))
            key = r['stem']
            fresh = r['heard']==[r['audio_id']]
            source = 'art_source/characters/enemies/veyr_cast/'+key+'.aseprite'
            out = 'assets/characters/enemies/veyr_cast/'+key+'.png'
            when = f'--trial --intake --study={i+1} | {r["site"]}'
            if k == 1:
                out += ' | prepare, commit, strike, recover'
                when += ' • frames 13–32'
            if k == 2:
                source = ', '.join(r['heard'])
                out = 'scripts/audio/catalog.json'
                when += ' • frame '+', '.join(str(x[0]) for x in (r['cues'][:1] if fresh else r['cues']))
            evidence = [key+'.png',key+'_strike.png',key+'/mix.wav'][k]
            note = [r['profile'],r['action'],'Original take' if fresh else 'Adapted local sounds. Dedicated '+r['audio_id']+' outstanding.'][k]
            reg.append(dict(id=ident,source=source,export=out,scene='scenes/tests/veyr_cast.tscn',
                           condition=when,decision='adapt' if k==2 and not fresh else 'create',
                           integration='studio',review='human review',evidence='cast/'+evidence,notes=note))
    target = REPO/'docs/veyr/cast.json'
    target.parent.mkdir(exist_ok=True)
    target.write_text(json.dumps(reg,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')


if __name__ == '__main__':
    split()
    register()
    folder = Path(__file__).parent
    viewer = (folder/'viewer.html').read_text(encoding='utf-8')
    (BASE/'index.html').write_text(viewer.replace('/*ENTRIES*/[]',json.dumps(ROWS,ensure_ascii=False)),encoding='utf-8')
