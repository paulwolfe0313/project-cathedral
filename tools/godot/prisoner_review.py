"""Split local Godot MJPEG/PCM without re-encoding and index actual frame markers."""
from pathlib import Path
import json, re, struct, wave, array, math

ROOT = Path(__file__).resolve().parents[2] / 'reviews/held_sea/4d5'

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
    log = (ROOT / (name+'.log')).read_text(encoding='utf8')
    assert 'checks, 0 failed' in log and 'ERROR:' not in log
    markers = {'start':0}
    for label, frame in re.findall(r'NINTH (\w+) draw (\d+) tick',log):
        markers.setdefault(label,int(frame))
    s = array.array('h',pcm)
    peak = max(abs(min(s)),max(s))
    rails = s.count(32767)+s.count(-32768)
    if name!='spacing': assert peak>0
    print(name,seq,fps,len(pcm)/hz/4,'seconds',hz,'Hz peak',peak,'rail samples',rails)
    for label in ('question','returning','punch','knockout','pickup','service_key','baton'):
        if name!='final' or label not in markers: continue
        a = max(0,round((markers[label]/fps-.55)*hz))*4
        chunk = pcm[a:a+hz*4*4]
        samples = array.array('h',chunk)
        rms = math.sqrt(sum(x*x for x in samples)/len(samples))
        print(label,'RMS %.1f dBFS'%(20*math.log10(max(1,rms)/32768)))
        with wave.open(str(ROOT/'audio'/(label+'.wav')),'wb') as part:
            part.setparams((2,2,hz,0,'NONE',''))
            part.writeframes(chunk)
    result = dict(marks=markers,frames=seq,fps=fps,peak=peak,rails=rails)
    proof.write_text(json.dumps(result),encoding='utf8')
    return result


def build():
    data = {name:unpack(name) for name in ['final','retry','spacing']}
    html = r"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>XLVII · The Last Prisoner</title>
<style>
*{box-sizing:border-box}body{max-width:1380px;margin:auto;padding:30px 24px 100px;background:#101319;color:#e5dfd3;font:16px/1.5 system-ui,sans-serif}
header{border-bottom:1px solid #7a5b39;margin-bottom:18px;padding:0 0 21px}
header small,h2{letter-spacing:2px;color:#d3aa74;text-transform:uppercase}h1{font:normal clamp(34px,6vw,60px)/1.2 Georgia;margin:8px 0}
h2{font-size:15px;margin-top:44px;border-top:1px solid #50432e;padding-top:19px}p{max-width:82ch;color:#b7c0c5}a{color:#ffcd8f;text-underline-offset:4px}
button,select{background:#1c2532;border:1px solid #465261;color:#eee5d6;padding:8px 12px;cursor:pointer;font:inherit;border-radius:3px}
button:hover,button.on{background:#373125;border-color:#e7b97f;color:#ffcf8c}button:focus-visible,a:focus-visible{outline:2px solid #ffc690}
#screen{display:block;margin:auto;width:1280px;max-width:100%;aspect-ratio:16/9;background:black}
#screen.small{width:640px}img{image-rendering:pixelated;max-width:100%;height:auto}
#screen.gray,.grey .pair img{filter:grayscale(1)}.controls,nav,#marks{display:flex;align-items:center;flex-wrap:wrap;gap:.45em;margin:15px 0}
#marks button{font-size:14px;padding:4px 9px}input{width:100%;accent-color:#f0bd75}output{font-variant-numeric:tabular-nums;margin-left:auto}
.pair{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(460px,100%),1fr));gap:18px}figure{margin:0 0 14px;background:#141a21}
figure img{display:block;margin:auto}figcaption{color:#ced2d4;font-size:14px;padding:10px}footer{color:#9dabb2;font-size:14px}
</style>
<header><small>Project Cathedral &nbsp; / &nbsp; The Ninth Intake &nbsp; / &nbsp; 4D.5</small>
<h1>The Last Prisoner</h1>
<a href="#takes">Campaign</a> &nbsp; · &nbsp; <a href="#pairs">Refinement</a> &nbsp; · &nbsp; <a href="impact/index.html">Contact lab</a> &nbsp; · &nbsp; <a href="#plates">Aseprite</a> &nbsp; · &nbsp; <a href="#sound">Sound</a> &nbsp; · &nbsp; <a href="checks.json">Checks</a> &nbsp; · &nbsp; <a href="changed_files.txt">Changes</a></header>
<nav id="takes"><button data-id="final">New Game to XLVII</button><button data-id="retry">Loss and heavy retry</button><button data-id="spacing">Timing drills</button></nav>
<p id="story"></p>
<img alt="Captured Godot frame" id="screen" class="small" src="title.png">
<audio preload="auto" id="soundtrack"></audio>
<input id="seek" type="range" min="0" value="0" step="1" aria-label="Frame">
<div class="controls"><button id="play">Play</button><button id="previous">−1</button><button id="next">+1</button>
<button id="zoom">Enlarge 2×</button><button id="mono">Grayscale</button><button id="mute">Mute</button>
<select aria-label="Playback speed" id="speed"><option value="1">1× speed</option><option value="0.5">Half speed</option><option value="0.25">Quarter speed</option></select><output id="readout"></output></div>
<div id="marks"></div>
<a id="avi">Original AVI</a> &nbsp; <a id="pcm">Stereo PCM</a> &nbsp; <a id="events">Run log</a>
<p>The sound clock drives the local player. Slow storage can skip displayed frames. Step a frame at a time or open the AVI for continuity. All three takes use scripted input in Godot at 60 physics ticks per second and 30 captured frames per second.</p>
<h2 id="pairs">Before &nbsp; / &nbsp; After</h2><p>First staging on the left, revised campaign on the right. Look for the beak against dark masonry, the clearance between shoulders and the flash on the tunic.</p>
<div class="pair">@PAIRS@</div>
<h2>Impact at the wicket</h2><p>Staged, identical spacing. Press light on tick 12 to interrupt at 18. A late attempt still takes 18 damage. The guard releases on 21 and threatens on 27 through 33. <a href="impact/index.html">Inspect the silhouettes, misses and later foes</a>.</p>
<div class="pair">@HITS@</div>
<h2 id="plates">The players &nbsp; / &nbsp; editable costumes and motion</h2>
<p>Open each plate for full resolution. The stitched hero comparison places the prior Count rig above the revised prisoner at the same point in each action.</p>
<div class="pair">@ART@</div><h2>Passage and evidence</h2>
<div class="pair">@ROUTE@</div>
<h2 id="sound">The keys return</h2><p>The six spoken lines are captioned. Voices are pending. These are four-second excerpts of the local mix, captured with the image. <a href="audio/sound_log.json">Cue sources</a> · <a href="audio/queue.json">Offline queue</a></p>
@SOUND@<footer>Private 2D review &nbsp; · &nbsp; Veyr, Year 19 after the Homecoming</footer>
<script>
const takes=@DATA@, el=id=>document.getElementById(id), pic=el("screen"), a=el("soundtrack"), seek=el("seek");
let key="",clip,frame=0;
function show(at){
 frame=Math.max(0,Math.min(clip.frames-1,at)); seek.value=frame;
 pic.src="clips/"+key+"/"+String(frame).padStart(5,"0")+".jpg";
 el("readout").textContent=(frame/clip.fps).toFixed(2)+" s  /  "+(clip.frames/clip.fps).toFixed(1)+" s    ·    "+(frame+1)+" of "+clip.frames;
}
function jump(at){a.pause();show(at);a.currentTime=frame/clip.fps}
function draw(){if(!a.paused){let n=Math.floor(a.currentTime*clip.fps+.0001);if(n!==frame)show(n);requestAnimationFrame(draw)}}
function load(id){
 a.pause();key=id;clip=takes[id];a.src="clips/"+id+"/mix.wav";a.playbackRate=Number(el("speed").value);
 el("story").textContent={
 final:"Uncut campaign from the title. Five punches, a single search, the transfer slip, Mara, a strike on the post, the Royal Watchman, the bridge, Receiving Office, Ropewalk and the walk back to the open wicket.",
 retry:"Fresh character. Skip the walk, wait through a genuine defeat and return without the introduction. Release a heavy as the first attack.",
 spacing:"Isolated trials on the live landing with staged positions. Muted after the skip. Compare interrupts, an interrupted charge, the through-roll and three windups. The last two exchanges show geometry."}[id];
 seek.max=clip.frames-1;show(0);
 el("marks").replaceChildren();
 for(let [label,n] of Object.entries(clip.marks)){
   if(id==="spacing"&&!/(start|elbow|land|bounds_hit)$/.test(label))continue;
   let b=document.createElement("button");b.textContent=label.replaceAll("_"," ");b.onclick=()=>jump(n);el("marks").append(b)
 }
 el("avi").href=id+".avi";el("pcm").href=a.src;el("events").href=id+".log";
 document.querySelectorAll("[data-id]").forEach(b=>b.classList.toggle("on",b.dataset.id===id))
}
document.querySelectorAll("[data-id]").forEach(b=>b.onclick=()=>load(b.dataset.id));
a.onplay=()=>{el("play").textContent="Pause";draw()};a.onpause=()=>el("play").textContent="Play";
el("play").onclick=()=>{if(!a.paused)return a.pause();if(frame===clip.frames-1)jump(0);a.play()};
seek.oninput=()=>jump(Number(seek.value));el("previous").onclick=()=>jump(frame-1);el("next").onclick=()=>jump(frame+1);
el("zoom").onclick=()=>el("zoom").textContent=pic.classList.toggle("small")?"Enlarge 2×":"Native 1×";
el("mono").onclick=()=>{el("mono").classList.toggle("on");pic.classList.toggle("gray");document.body.classList.toggle("grey")};
el("mute").onclick=()=>{a.muted=!a.muted;el("mute").textContent=a.muted?"Unmute":"Mute"};
el("speed").onchange=()=>a.playbackRate=Number(el("speed").value);
load("final");
</script></html>"""
    def panel(name):
        location = ROOT/(name+'.png')
        assert location.is_file(),location
        label = name.rsplit('/',1)[-1].replace('_',' ').capitalize()
        return f'<figure><a href="{name}.png"><img loading="lazy" src="{name}.png" alt="{label}"></a><figcaption>{label}</figcaption></figure>'
    groups = {
        'PAIRS':'first_order order first_ready ready first_punch punch',
        'HITS':'drill_early_land drill_regions_land drill_late_hit drill_bounds_hit drill_roll_release drill_roll_land',
        'ART':'hero/paired hero/contacts hero/fists hero/wood cast/readback/mask_key cast/readback/guard_key cast/readback/mask_proof cast/readback/guard_proof cast/right_markers cast/left_markers',
        'ROUTE':'key bolt hinge command flow/large flow/recall pickup hook keys pack evidence discrepancy service_key service_hinge service mara baton seal duel bridge office shortcut home',
    }
    for key, names in groups.items():
        html = html.replace('@'+key+'@',''.join(panel(n) for n in names.split()))
    audio = ''.join(f'<figure><figcaption>{p.stem.replace("_"," ").capitalize()}</figcaption><audio controls preload="none" src="audio/{p.name}"></audio></figure>' for p in sorted((ROOT/'audio').glob('*.wav')))
    (ROOT/'index.html').write_text(html.replace('@DATA@',json.dumps(data)).replace('@SOUND@',audio),encoding='utf8')

if __name__=='__main__':
    build()
