"""Offline only. Reuse production validation and estimates. No credential or writer."""
import json
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import production as p
base = json.loads(p.SPEC.read_text(encoding="utf-8-sig"))
plan = json.loads(Path(__file__).with_name("second_count.json").read_text(encoding="utf-8"))
original = p.jobs(base)
rows = p.jobs({**base, **plan})
assert not {r['fingerprint'] for r in rows}.intersection(r['fingerprint'] for r in original)
assert not {r['event'] for r in rows}.intersection(r['event'] for r in original)
for row in rows:
    print(row["id"], row["seconds"], row["estimated_credits"])
print("Effects", sum(r["estimated_credits"] for r in rows if r["group"]=="count"))
print("Music", sum(r["estimated_credits"] for r in rows if r["group"]=="score"))
print("Speech (pending casting, TTS permission and pricing)", len(plan["voice"]),
      sum(len(line) for _, _, line in plan["voice"]), "characters")
print("No provider call. Archives, ledgers and runtime files unchanged.")
