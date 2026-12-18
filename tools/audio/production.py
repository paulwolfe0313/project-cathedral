"""Private, serialized production generation. Preview by default. Never called by Godot."""
import argparse
import json
import math
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audio as a

a.LOG = a.PRIVATE / "held_sea.jsonl"
a.PHASE = "held_sea"
SPEC = a.HERE / "production.json"
CAP = 50000


def jobs(manifest):
    rows = []
    assert_limit = a.require
    assert_limit(manifest["sfx_model"]=="eleven_text_to_sound_v3" and manifest["music_model"]=="music_v2_5",
                 "Check production model prices before changing models.")
    for item in manifest["effects"] + manifest["music"]:
        music = "title" in item
        duration = item["duration"]
        event = item["key"]
        assert_limit(re.fullmatch("[a-z][a-z_]*(?:[.][a-z_]+)?",event), "Invalid event.")
        if music:
            group = "merchant" if event=="score.market" else "score"
            category = "music"
            title = item["title"]
            name = re.sub("[^a-z]+","_",title.lower().replace("'","")).strip("_")
            fmt = manifest["music_format"]
            assert_limit(3<=duration<=300 and fmt=="mp3_48000_192", "Invalid score duration or format.")
            body = {"model_id":manifest["music_model"]}
            if "sections" in item:
                assert_limit(sum(item["sections"])==duration, "Section lengths do not match.")
                chunks = []
                for seconds, style in zip(item["sections"], ["Short ominous opening fanfare and toll. Lead directly into the pulse.",
                        "Sustained first battle, loopable harmonic cadence back to D, no conclusion.", item["finale"]+" Cadence back to D for a continuous battle."]):
                    chunks.append({"text":"[Instrumental]", "duration_ms":seconds*1000,
                        "positive_styles":["dark fantasy","symphonic","instrumental","D minor",
                        "orchestral","wordless choir",manifest["signature"],item["direction"],style],
                        "negative_styles":["lyrics","spoken words","pop vocals","electronic drums"]})
                body["composition_plan"] = {"chunks":chunks}
            else:
                ending = "Return to the opening key and texture for continuous playback." if duration>30 else "One short complete musical cue with a clean ending."
                body.update(prompt=" ".join([manifest["signature"],item["direction"],ending]),
                            music_length_ms=duration*1000,force_instrumental=True)
        else:
            title = event.replace("_"," ").capitalize()
            group = item["group"]
            category = item["category"]
            name = event
            fmt = manifest["format"]
            assert_limit(.5<=duration<=30 and fmt=="mp3_44100_192", "Invalid sound duration or format.")
            prefix = manifest["hero"] if item["bus"]=="Player vocals" else ""
            prompt = " ".join([prefix,item["source"]+".",
                "Seamless stable natural atmosphere without sudden events." if item["loop"] else
                "Single clean isolated game sound, immediate onset, close detail, natural weight, short tail, no background or reverb.",
                "No speech, no music."]).strip()
            body = {"model_id":manifest["sfx_model"],"duration_seconds":duration,"text":prompt,
                    "prompt_influence":.33,"loop":item["loop"]}
        assert_limit(re.fullmatch("[a-z_/]+",category) and 1<=item.get("variations",1)<=8,"Invalid category or count.")
        rate = max(18,manifest["music_reserve_per_second"]) if music else max(40,manifest["sfx_reserve_per_second"])
        for i in range(1,item.get("variations",1)+1):
            job = {"event":event, "group":group, "id":f"{name}_{i:02}", "description":title,
                "category":category, "variation":i, "output_format":fmt,"seconds":duration,
                "request":body, "estimated_credits":math.ceil(duration*rate),
                "fingerprint":a.sha(a.encode([body,fmt,i]))}
            rows.append(job)
    assert_limit(len(set(r["id"] for r in rows))==len(set(r["fingerprint"] for r in rows))==len(rows),"Duplicate request or name.")
    return rows


def reserved(log):
    # Use full upper estimates even for errors and missing receipts. Never spend apparent savings twice.
    starts = [r for r in log if r["state"]=="reserved"]
    receipts = [r for r in log if r["state"]=="response"]
    total = sum(max(r["estimated_credits"],sum(c["character_cost"] or 0 for c in receipts if c["fingerprint"]==r["fingerprint"])) for r in starts)
    return total, sum(c["character_cost"] or 0 for c in receipts),len(starts)


def catalog(rows,manifest):
    data = {}
    effects = {e["key"]:e for e in manifest["effects"]}
    for row in rows:
        key = row["event"]
        effect = effects.get(key,{})
        bus = effect.get("bus","Music")
        record = data.setdefault(key,{"title": row["description"], "category":bus, "bus":bus, "files":[],
            "gain":effect.get("db",-14.0), "loop":effect.get("loop",row["seconds"]>30),
            "priority":5 if bus in ("Bosses","Player vocals") else 2 if bus in ("Player","Weapons","Impacts","Enemies","Enemy vocals") else 1,
            "seconds":row["seconds"]})
        record["files"].append(a.target(row).relative_to(a.LIB).as_posix())
    return data


def run(args):
    spec = json.loads(SPEC.read_text(encoding="utf-8-sig"))
    all_jobs = jobs(spec)
    log = a.history()
    used, reported, attempts = reserved(log)
    base = max(500,spec["integration_reserve"])
    cost = sum(r["estimated_credits"] for r in all_jobs)
    print(f"Manifest {len(all_jobs)} files, {cost} production reserve + {base} integration reserve.")
    print(f"History {attempts} attempts, {reported:g} reported, {used:g} reserved, failures {sum(r['state']=='failed' for r in log)}.")
    if args.catalog:
        dest = a.ROOT/"scripts"/"audio"/"catalog.json"
        content = json.dumps(catalog(all_jobs,spec),indent=2,ensure_ascii=False).encode()+b"\n"
        a.publish(dest,content,True)
        return
    selected = [r for r in all_jobs if (not args.group or r["group"]==args.group) and
                (not args.event or r["event"]==args.event)]
    selected.sort(key=lambda job: 0 if "composition_plan" in job["request"] else 1)
    a.require(selected,"Unknown selection.")
    pending = []
    cached = 0
    restore = []
    for job in selected:
        dest, raw = a.target(job), a.source(job)
        a.require(not dest.is_symlink(),"Linked destination.")
        if raw.exists():
            data, _, _ = a.check_raw(job)
            if dest.exists():
                a.require(dest.read_bytes()==data, "Existing file differs from master: "+job["id"])
                cached += 1
            else: restore.append(job)
        else:
            a.require(not dest.exists() and not raw.with_suffix(".json").exists(),"Restore private backup first.")
            pending.append(job)
    estimate = sum(j["estimated_credits"] for j in pending)
    print("Selected",len(selected),"cached",cached,"restore",len(restore),"new",len(pending),
          "maximum planned",estimate, "remaining before run",CAP-used-base,flush=True)
    if args.validate:
        a.require(not pending and not restore,"Audio missing.")
        print("All selected runtime audio exactly matches verified masters.")
        return
    if args.restore:
        a.require(not pending,"Missing masters. Offline restore only.")
    elif not args.execute:
        print("Read-only plan.")
        return
    cap = min(CAP,spec["credit_cap"])
    a.require(used+estimate+base<=cap and estimate<=args.budget and len(pending)<=args.limit,"Budget or count exceeded.")
    for job in pending:
        a.require(not any(e["state"]=="reserved" and (e["id"]==job["id"] or e["fingerprint"]==job["fingerprint"]) for e in log),
                  "Prior attempt. Reconcile manually: "+job["id"])
    for job in restore+pending:
        if job in pending:
            a.require(used+base+job["estimated_credits"]<=cap,"Stop before exceeding cap.")
            print("Sending",job["id"],flush=True)
            cost = a.fetch(job)
            used += max(cost or 0,job["estimated_credits"])
        data, details, metrics = a.check_raw(job)
        if "measured" not in details:
            details["measured"] = metrics
            a.publish(a.source(job).with_suffix(".json"),a.encode(details),True)
        a.publish(a.target(job),data)
        a.record({"state":"published","id":job["id"],"sha256":metrics["sha256"]})
        print("Verified",job["id"],metrics["seconds"],"s",metrics["mean_kbps"],"kbps","billed",details["character_cost"],flush=True)
        a.require((details["character_cost"] or 0)<=job["estimated_credits"],"Charge above reserve. Recheck plan.")
        if job in pending: time.sleep(.28)
    print("Complete", len(selected),"local assets.",reserved(a.history()))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--group")
    parser.add_argument("--event")
    parser.add_argument("--limit",type=int,default=0)
    parser.add_argument("--budget",type=int,default=0)
    mode = parser.add_mutually_exclusive_group()
    for name in ["execute","restore","validate","catalog"]:
        mode.add_argument("--"+name,action="store_true")
    args = parser.parse_args()
    try:
        a.private_path_check()
        if args.execute or args.restore:
            with a.exclusive(): run(args)
        else: run(args)
    except a.Stop as exc:
        print("STOP",exc)
        return 1
    except Exception:
        print("STOP Invalid production data or local file error. Consult private history.")
        return 1
    return 0


if __name__=="__main__":
    sys.exit(main())
