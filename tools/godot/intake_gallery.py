"""Split local Godot MJPEG/PCM without re-encoding and index actual frame markers."""
from pathlib import Path
import json, re, struct, wave, array, math

ROOT = Path(__file__).resolve().parents[2] / 'reviews/held_sea/4d2'

def unpack(name):
    original = ROOT / (name + '.avi')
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
    log = (ROOT / ('film_'+name+'.log')).read_text(encoding='utf8')
    assert 'checks, 0 failed' in log and 'ERROR:' not in log
    markers = {key:int(frame) for key,frame in re.findall(r'NINTH (\w+) draw (\d+) tick',log)}
    s = array.array('h',pcm)
    peak = max(abs(min(s)),max(s))
    print(name,seq,fps,len(pcm)/hz/4,'seconds',hz,'Hz peak',peak,'rail samples',s.count(32767)+s.count(-32768))
    assert peak>0
    for label in ['patrol','binding','death','duel','roll_through','chain','bridge','late_mara_stays','blocked']:
        if label not in markers: continue
        a = round(max(0,(markers[label]/fps)-.5)*hz)*4
        chunk = pcm[a:a+hz*4*4]
        samples = array.array('h',chunk)
        rms = math.sqrt(sum(x*x for x in samples)/len(samples))
        print(label,'RMS %.1f dBFS'%(20*math.log10(max(1,rms)/32768)))
        with wave.open(str(ROOT/(label+'_excerpt.wav')),'wb') as part:
            part.setparams((2,2,hz,0,'NONE',''))
            part.writeframes(chunk)
    return {'marks': markers, 'frames':seq,'fps':fps}

if __name__=='__main__':
    data = {k:unpack(k) for k in ['normal','late','blocked'] if (ROOT/(k+'.avi')).exists()}
    markup = Path(__file__).with_suffix('.template').read_text(encoding='utf8')
    (ROOT/'index.html').write_text(markup.replace('/*FILMS*/',json.dumps(data)),encoding='utf8')
