"""4D.5 offline cue inventory. No network, credentials, provider calls or ledger writes."""
import json
import re
from pathlib import Path
import sys

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parents[1]
OUT = ROOT / "reviews/held_sea/4d5/audio"
sys.path.insert(0, str(TOOLS))
import production as prod


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def save(name, obj):
    (OUT/name).write_text(json.dumps(obj, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")


def script(name):
    return (ROOT/("scripts/"+name+".gd")).read_text(encoding="utf-8-sig")


def main():
    spec = read(TOOLS/"prisoner.json")
    assert spec["phase"]=="4D.5" and spec["mode"]=="offline" and not spec["music"]
    base = read(prod.SPEC)
    runtime = read(ROOT/"scripts/audio/catalog.json")
    available = prod.a.requests(read(TOOLS/"audio_manifest.json")) + prod.jobs(base)
    count = read(TOOLS/"second_count.json")
    earlier = read(TOOLS/"veyr.json")
    carry = [row for row in earlier["effects"] if row["key"] in spec["carry"]]
    assert {i["key"] for i in carry} == set(spec["carry"])
    previous = {}
    for phase, material in (("4D.3",count),("4D.4",earlier)):
        for row in prod.jobs({**base,**material}):
            previous.setdefault(row["fingerprint"],[]).append(phase)
    jobs = prod.jobs({**base,**spec,"effects":spec["effects"]+carry})
    old_hash = {row["fingerprint"] for row in available}
    old_id = {row["id"] for row in available}
    takes = {}
    used = set()
    cues = []
    driver = script("last/collection")
    officer = script("last/turnkey")
    captions = script("intake/voices")
    tags = {}
    for k in ("Start","End"):
        tags[k] = json.loads(re.search(r"const "+k+r"\s*:=\s*(\[[0-9, ]+\])",driver)[1])

    # Only retain candidate ID and request fingerprint for matching. No private
    # receipts or request payloads enter the public spec or review output.
    matched_id, matched_hash = set(), set()
    ledgers = 0
    incomplete = False
    for name in ("phase_5a1.jsonl","held_sea.jsonl"):
        path = prod.a.PRIVATE / name
        if not path.is_file():
            continue
        ledgers += 1
        for line in path.read_bytes().splitlines():
            try:
                rec = json.loads(line)
                matched_id.add(rec.get("id"))
                matched_hash.add(rec.get("fingerprint"))
            except (ValueError, AttributeError, TypeError):
                incomplete = True
    for job in jobs:
        fp = job["fingerprint"]
        assert job["id"] not in old_id and fp not in old_hash, "Existing take. Revisit the cue map."
        assert bool(fp in previous)==bool(job["event"] in spec["carry"]), "Unplanned prior request."
        takes.setdefault(job["event"],[]).append(job["id"])

    # A catalog entry can choose among variants. List every candidate and its
    # actual runtime location. A trigger map is distinct from a playback trace.
    def cue(key, src, trigger, local="", future="", **extra):
        files = []
        for event in local.split():
            row = runtime[event]
            for file in row["files"]:
                location = prod.a.LIB/file
                assert location.is_file() and location.stat().st_size>0, event
                files.append(dict(event=event,bus=row["bus"],path=location.relative_to(ROOT).as_posix()))
                used.add(event)
        ids = [tid for event in future.split() for tid in takes[event]]
        cues.append(dict(id=key,trigger=trigger,script="scripts/"+src+".gd",
                         local=local.split(),files=files,requested=ids,**extra))

    cue("quiet","audio/orchestra","Upper prison before the service gate opens. Title releases on collection entry. No combat music.","cell")
    cue("passage","audio/orchestra","After service unlock until the later Watchman falls.","score.cell")
    intro = {
        1: ("Distant hoist","distant_winch"),
        12: ("Captive cuts off a whisper","caught_whisper"),
        30: ("Masked Man's heavy robe","velvet_train"),
        39: ("Guard's keys in motion","turnkey_ring"),
        20: ("Guard's boots on stone",""),
        621: ("Turn on one planted heel",""),
        725: ("Common beam takes weight","common_beam"),
        744: ("Beam reaches stop","ward_shake"),
        755: ("Insert selected key","brass_turn"),
        769: ("Individual lock releases",""),
        779: ("Wicket hinge opens","wicket_hinge"),
        796: ("Wicket settles","ward_shake"),
        888: ("First baton draw","wrap_tight"),
    }
    shots = re.findall(r'^\s*([\d,]+): sound\("([^"]+)",([\d.-]+),([\d.]+)',driver,re.M)
    assert len(shots)==len(intro)
    for ticklist, key, db, pitch in shots:
        ticks = [int(t) for t in ticklist.split(",")]
        label, proposed = intro[ticks[0]]
        cue("intro_"+str(ticks[0]),"last/collection",label,key,proposed,
            ticks=ticks,db=float(db),pitch=float(pitch))
    voice_jobs = []
    assert len(spec["voice"])==len(tags["Start"])==len(tags["End"])==6
    for i, role in enumerate(spec["voice"]):
        key = "collect"+str(i)
        actor, text = json.loads(re.search(r'"'+key+r'"\s*:\s*(\[.*?\])',captions)[1])
        assert (key,actor,text)==(role["id"],role["actor"],role["line"])
        start, end = tags["Start"][i], tags["End"][i]
        task = dict(id=key,event="speech",actor=actor,caption=text,
                    seconds_available=round((end-start)/60,3),direction=role["direction"],
                    estimated_credits=None,used=0,status="Offline · original casting, speech adapter and pricing pending")
        voice_jobs.append(task)
        cue(key,"intake/voices","Collection line "+str(i+1),caption=text,
            from_tick=start,to_tick_exclusive=end,actor=actor,playback="Caption only")
        cues[-1]["requested"]=[key]

    moves = [
        ("elbow","Close check preparation","wrap_tight"),
        ("reach","Open glove reaches for Lot 47",""),
        ("turn","Guard pivots after a pass",""),
        ("rest","Key ring settles when the fall finishes","turnkey_ring"),
        ("fall","Shoulder contacts stone at fall tick 22","padded_fall"),
        ("drop","Baton settles at fall tick 29","ash_drop"),
        ("tap","Single ready tap at wait tick 52","ash_take"),
        ("step","Approach step every 17 pursuit ticks",""),
        ("release","Guard check release on release_age","baton_pass"),
    ]
    triggers = re.findall(r'director\.sound\("([^"]+)",([\d.-]+),([\d.]+)',officer)
    assert len(triggers)==len(moves)
    for (key,label,future),(event,db,pitch) in zip(moves,triggers):
        cue(key,"last/turnkey",label,event,future,db=float(db),pitch=float(pitch))

    def foley(key,trigger,local,future=""):
        cue(key,"audio/foley",trigger,local,future)
    foley_script = script("audio/foley")
    assert all(item in foley_script for item in ('game.sound.one("flight"', 'if foe.kind=="turnkey"', 'game.sound.one("land",at,-2', 'game.sound.one("cloth",at,-4,.78', 'if foe.hp<=0: game.sound.one("tired"'))
    assert 'sound("chain",-2,1.34' in driver
    foley("sole","Dry bare footfall","dirt","chalk_heel")
    foley("hem","Linen at foot markers","cloth")
    foley("breathing","Idle breath or fatigue","breath tired")
    foley("roll","Enter and exit the roll","roll gravel")
    foley("fist_air","Empty-hand wind at 16 percent of a swing","cloth","knuckle_air")
    foley("wood_air","Baton travel at 16 percent of a swing","cloth flight","baton_pass")
    foley("effort","Heavy or third swinging effort","effort power")
    foley("glove","Accepted fist on the guard's padding. Landing and cloth routed to Impacts.","land cloth","quilt_stop")
    foley("face","Fist on cheek uses the same land and cloth pair as padding. Visual accent differs.","land cloth","cheek_stop")
    foley("breath_lost","Only on knockout, low pitched tired breath through Player vocals.","tired","turnkey_winded")
    foley("wood_body","Accepted baton against unarmored body","stick flesh","ash_flesh")
    foley("pain","Player injury, stronger injury or defeat, once after damage","hurt agony fall")
    foley("ash_bars","Wood intercepted by metal","stick iron","ash_iron")
    foley("ash_floor","Wood intercepted by wood or stone","stick wood","ash_board")
    cue("post","intake/intake","Confirmed contact with the Linen Hall practice post","wood","ash_board")
    cue("pickup","last/collection","Search starts, handle first","wood","ash_take")
    cue("unhook","last/collection","Search crosses 32 percent","chain","hook_free")
    cue("reply","last/collection","Captive at fall tick 35","wood")
    cue("select","last/collection","Service interaction starts","metal","brass_turn")
    cue("service","last/collection","23 percent pin, 45 percent hinge and final stop","lock gate iron","wicket_hinge ward_shake")
    cue("fragment","last/collection","Drawer pull and folded slip. Drawer and paper map through count_mix.","wood shutter leaf","drawer")
    cue("strap","demo/session","Manually equip or remove baton","wood","ash_take")

    pending = []
    for job in jobs:
        code = job["id"]
        fp = job["fingerprint"]
        cues_for_job = [c["id"] for c in cues if code in c["requested"]]
        assert cues_for_job
        conflict = (code in matched_id or fp in matched_hash or prod.a.source(job).parent.exists() or
                    prod.a.target(job).exists() or job["event"] in runtime)
        price = job["estimated_credits"]
        pending.append(dict(id=code,event=job["event"],format=job["output_format"],seconds=job["seconds"],
                            estimate_if_needed=price,estimated_credits=0 if conflict else price,
                            fingerprint=fp,carried_from=previous.get(fp,[]),cues=cues_for_job,
                            status="Hold · reconcile prior activity" if conflict else "Offline · pending",
                            used=0))
    assert len({r["id"] for r in pending+voice_jobs})==len(pending)+len(voice_jobs)
    assert len({c["id"] for c in cues})==len(cues)
    totals = dict(
        phase="4D.5",mode="Offline only",permission=spec["permission"],
        reason="Protected credential and private source archive unavailable at preflight. No billable work attempted.",
        available=None,attempts=0,spend=0,reported_credits=None,
        credits_basis="Local reserve rates per take. Requires current account check before submitting.",
        sfx_reserve_per_second=max(40,base["sfx_reserve_per_second"]),
        effects_estimate_excluding_voices=sum(r["estimated_credits"] for r in pending),
        original_count=len(available),compared_prior_plans=len(previous),
        ledgers_found=ledgers,ledger_parse_error=incomplete,raw_archive_found=prod.a.STORE.is_dir(),
        new_effects=sum(not r["carried_from"] for r in pending),
        carried_once=sum(bool(r["carried_from"]) for r in pending),
        hold_count=sum(r["status"].startswith("Hold") for r in pending),
        speech_lines=len(voice_jobs),jobs=pending+voice_jobs)
    log = dict(
        phase="4D.5",source="Trigger inventory traced to current scripts and assets, independent of listening.",
        note="Intro markers use the normal 60 Hz caption clock. Skip and advance can bypass them. Variant, pitch, gain, bus cooldowns, user mix and ducking affect each take.",
        limitations="Fist hits layer landing and cloth. The late key settle still uses chainmail. Baton impacts still reuse arrow-on-board, plank, metal and cutting sounds. No new takes are in the catalog.",
        unique_events=len(used),unique_files=len({f["path"] for r in cues for f in r["files"]}),
        credits_used=0,items=cues)
    OUT.mkdir(parents=True,exist_ok=True)
    save("queue.json",totals)
    save("sound_log.json",log)
    print("Offline 4D.5.",len(pending),"effects incl.",totals["carried_once"],"carried once,",
          len(voice_jobs),"unpriced lines.",totals["effects_estimate_excluding_voices"],"estimated excluding voices.")
    print("Dedup",len(available),"catalog jobs and",len(previous),"older planned fingerprints.",
          ledgers,"ledgers found. Holds",totals["hold_count"])
    print(len(cues),"cue rows,",log["unique_events"],"local events,",log["unique_files"],"local candidate files.")
    print("No requests or charges.")


if __name__ == "__main__":
    main()
