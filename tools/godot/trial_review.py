"""Package fresh GL capture sequences. Uses the standard library, offline.
Original 640 x 360 PNG pixels pass through to the stand-alone APNG reels.
"""
from collections import defaultdict
import binascii
import csv
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2] / 'reviews/held_sea/4d1/proof'
SETS = {
    "guardian": ("Guardian", "Sprint, brake, let the mace commit, dodge on tick 95, turn and punish once. Follow the armored shoulder, then the camera-relative distance to the weapon."),
    "mistake": ("Late roll", "The same opening with the roll delayed to 112. Compare the first loss of health with the first frame of the mace strike."),
    "roll": ("Neutral roll", "Press once at tick 9. Each short mark is 8 px. The camera follows the player. Read the numbers on the floor for actual displacement."),
    "brake": ("Footwork", "Walk, stop, sprint, reverse and brake. Measure foot movement against a fixed 8 px ruler, not the moving camera."),
    "critical": ("Posture and critical", "Heavy release into a vulnerable Halberdier, then the explicit critical command. Watch the opening marker and health."),
    "vial": ("Vial", "Drink from 42 HP. Only one charge should disappear, as health rises to 88."),
    "interruption": ("Interrupted sip", "The Guardian lands during the lift. This drink should consume no charge."),
    "guide": ("F7 overlay", "The actual F7 geometry display. Compare the swept blade, head and torso with the first loss of enemy HP."),
    "thrust": ("Three cuts", "Cross, return, thrust. Follow-up inputs enter during the previous action. Effects off."),
    "judgement": ("Judgement", "Two lights, then an overhead. Compare anticipation and impact."),
    "rake": ("Rake", "Immediate heavy continuation after the first light."),
    "reprise": ("Reprise", "Buffered light follow-up after the heavier opening."),
    "sundering": ("Sundering", "Repeated heavies. Watch the lead leg absorb the second commitment."),
    "heavy_miss": ("Heavy miss", "Target clear of steel. No damage or contact feedback should appear."),
    "charged": ("Charged strike", "Hold power until tick 40. Check the overhead and long recovery."),
    "running_cut": ("Running cut", "First light from a running start."),
    "pierce": ("Pierce", "Running heavy advance and follow-through."),
    "counter": ("Roll counter", "A buffered light after a roll. Watch the lower edge of the follow-through."),
    "rise": ("Rise", "Up plus light. Follow the blade above the player's head."),
    "air_cut": ("Air cut", "Neutral aerial light against the taller Guardian."),
    "plunge": ("Plunge", "Jump into an airborne heavy. Check the commitment on landing."),
    "bare": ("Bare hands", "Compare the unarmed attack with the distance to the enemy chest."),
    "knife": ("Tally Knife", "Opening light from 35 px. Compare travel and recovery with the greatsword."),
    "great": ("Sluice Greatsword", "Opening light from 35 px. Watch for the weighted first step."),
    "shears": ("Wick Shears", "Opening light from 35 px. Compare the front silhouette of the shear blades."),
    "tine": ("Mirror Tine", "Opening light from 35 px. Compare the weapon tip against the greatsword."),
    "jump": ("Jump", "Isolated campaign run. Jump, apex, descent and landing in the Nave."),
    "ladder": ("Climb and drop", "Climb onto the upper Nave platform and drop through it."),
    "grip": ("Grip", "Pump and jump off the Court grip above the lift."),
    "bell": ("Bell", "Use the existing bell in the populated Nave. Inspect the player after the prompt."),
    "death": ("Death and return", "Enter the Market with one health. Let the live patrol kill the player and watch the return to the bound font."),
    "looks": ("Fitting samples", "Six stills per facing for each of eight outfits. This is a sample sheet from play, not a timed animation."),
}
COMPACT = {"guardian", "mistake", "roll", "brake"}
LABELS = ["A · Original", "B · Poses", "C · 400 ms", "C · 367 ms"]
REELS = ["guardian", "roll", "brake"]
# Keep source PNG stream bytes intact. Only the display interval changes.
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", binascii.crc32(kind+data))

def package(paths, location):
    handles = [(x, (location/f'{x}.png').open('wb')) for x in ["normal", "quarter"]]
    sequence = 0
    for i, path in enumerate(paths):
        stream = path.read_bytes()
        assert stream[:8] == b"\x89PNG\r\n\x1a\n"
        if i == 0:
            info = stream[16:29]
            assert struct.unpack(">II", info[:8]) == (640,360)
            for _, f in handles:
                f.write(stream[:33] + chunk(b'acTL', struct.pack('>II', len(paths), 0)))
        assert stream[16:29] == info
        for speed, f in handles:
            duration = 1 if speed == 'normal' else 4
            f.write(chunk(b'fcTL', struct.pack('>IIIIIHHBB', sequence,640,360,0,0,duration,60,0,0)))
        sequence += 1
        pos = 8
        ids = []
        while pos < len(stream):
            length = int.from_bytes(stream[pos:pos+4], 'big')
            if stream[pos+4:pos+8] == b'IDAT':
                ids.append(stream[pos+8:pos+8+length])
            pos += 12 + length
        assert ids
        payload = b''.join(ids)
        if i:
            block = chunk(b'fdAT',struct.pack('>I',sequence)+payload)
            sequence += 1
        else:
            block = chunk(b'IDAT',payload)
        for _, f in handles:
            f.write(block)
    for _, f in handles:
        f.write(chunk(b'IEND',b''))
        f.close()

def load():
    data = {}
    lengths = {}
    contacts = []
    fields = 'buttons clip cel x hp stamina protection form active enemy_state enemy_hp freeze flasks vx support front_foot rear_foot'.split()
    for variant in range(4):
        folder = ROOT/str(variant)
        summary = defaultdict(list)
        with (folder/'ticks.csv').open() as f:
            for row in csv.DictReader(f):
                if row['trial'] in SETS:
                    summary[row['trial']].append([row[col] for col in fields])
        with (folder/'contact.csv').open() as f:
            contacts.append(list(csv.DictReader(f)))
        traces = set()
        for hz in (30, 60, 120):
            log = (ROOT/f'r{variant}_{hz}.log').read_text(encoding='utf-8')
            if '61 checks, 0 failed' not in log or 'ERROR:' in log:
                raise ValueError(f'Unverified trial {variant} at {hz} Hz')
            proof = next(row for row in log.splitlines() if row.startswith('PROOF '))
            traces.add(proof.split(' frames ')[0])
        if len(traces) != 1:
            raise ValueError(f'Different input or gameplay traces in trial {variant}')
        for ident in SETS:
            if variant in (1,2) and ident not in COMPACT: continue
            directory = folder/ident
            frames = sorted(x for x in directory.glob('*.png') if x.stem.isdigit())
            assert len(frames)>0 and len(frames)==lengths.setdefault(ident,len(frames)), (ident,variant)
            assert all(p.name==f"{i:03}.png" for i,p in enumerate(frames))
            if ident in summary: assert len(frames)==len(summary[ident]), ident
            if ident in REELS:
                package(frames,directory)
        data[variant] = summary
    bundle = dict(labels=LABELS,sets=SETS,counts=lengths,frames=data,contacts=contacts,compact=sorted(COMPACT),reels=REELS)
    html = Path(__file__).with_suffix('.template').read_text(encoding='utf-8')
    (ROOT/'index.html').write_text(html.replace('/* TRIAL_DATA */null',json.dumps(bundle,separators=(',',':'))),encoding='utf-8')
    print(f"{len(lengths)} comparisons, {2*(sum(lengths.values())+sum(lengths[x] for x in COMPACT))} frames.")

if __name__ == '__main__':
    load()
