"""Validate the 4D.4 recording list without network access or a ledger write."""
from pathlib import Path
import json
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import production as p

root = Path(__file__).resolve().parents[2]
def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))

base = read(p.SPEC)
original = p.jobs(base)
earlier = p.jobs({**base, **read(Path(__file__).with_name('second_count.json'))})
spec = read(Path(__file__).with_name('veyr.json'))
rows = p.jobs({**base, **spec})
runtime = read(root/'scripts/audio/catalog.json')
old = {e['fingerprint'] for e in original}
rolled = {e['fingerprint'] for e in earlier}
out = []
for r in rows:
    assert r['fingerprint'] not in old and r['event'] not in runtime
    assert not (root/'assets/audio'/r['category']/(r['id']+'.mp3')).exists()
    out.append(dict(id=r['id'], event=r['event'], seconds=r['seconds'],
                    fingerprint=r['fingerprint'], estimated=r['estimated_credits'],
                    used=0, status='offline', carried_from_4d3=r['fingerprint'] in rolled))
for i, (actor, limit, line) in enumerate(spec['voice']):
    assert line in (root/('scripts/intake/voices.gd' if actor=='Mara' else 'scripts/count/records.gd')).read_text(encoding='utf8')
    out.append(dict(id=f'{actor.lower()}_{i:02}', event='speech', seconds=limit,
                    caption=line, estimated=None, used=0, status='offline · casting and price pending'))
report = dict(phase='4D.4', permission='Eligible prepaid allowance only. No overage or purchase.',
              attempts=0, spend=0, available=None, reason='Protected credential, raw archive and ledgers absent.',
              estimates_excluding_voices=sum(t['estimated_credits'] for t in rows), jobs=out)
print('Pending', len(rows), 'audio jobs plus', len(spec['voice']), 'voice lines. Estimate excluding voices', report['estimates_excluding_voices'])
print('4D.3 overlapping requests carried once', sum(t['fingerprint'] in rolled for t in rows))
print('No requests. Used 0.')
(root/'reviews/held_sea/4d4/queue.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
