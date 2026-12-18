"""Build an offline listening room using only already imported local media."""
from pathlib import Path
import csv
import hashlib
import json
import shutil

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
DEST=ROOT/"reviews"/"held_sea"
REVIEW=ROOT/".godot"/"audio-review"
ROOMS="nave market loft cell sump court kiln weir".split()
DEST.mkdir(exist_ok=True,parents=True)
(DEST/".gdignore").touch()
for capture in ["audio_studio","boss_studio","environment_studio","sound_settings"]+[prefix+r for prefix in ["before_","after_"] for r in ROOMS]:
    name=capture+".png"
    shutil.copyfile(REVIEW/name,DEST/name)
for reel in ["passage","combat","roster","pell","antler"]:
    data=(DEST/(reel+".mp4")).read_bytes()
    assert b"avc1" in data and b"mp4a" in data
catalog=json.loads((ROOT/"scripts/audio/catalog.json").read_text(encoding="utf-8"))
test=json.loads((HERE/"audio_manifest.json").read_text(encoding="utf-8"))
for i,r in enumerate(test["sounds"]):
    catalog[r["event"]]={"title":r["description"],"bus":["Weapons","Impacts","Impacts","Ambience"][i],
        "seconds":r["duration_seconds"],"loop":r["loop"],"files":[r["category"]+"/"+r["id"]+".mp3"]}
listening=[]
total=0
with (DEST/"audio_inventory.csv").open("w",encoding="utf-8-sig",newline="") as out:
    writer=csv.writer(out)
    writer.writerow(["Event","Title","Bus","Take","Seconds requested","Loop","Model","Project path","SHA256"])
    for key,item in catalog.items():
        room=key.split(".")[-1]
        room={"pell":"kiln","antler":"weir"}.get(room,room)
        if room not in ROOMS: room="market" if item["bus"] in ["Weapons","Enemies","Weather"] else "nave"
        listening.append(dict(key=key,title=item["title"],bus=item["bus"],files=item["files"],duration=item["seconds"],room=room))
        for n,path in enumerate(item["files"],1):
            file=ROOT/"assets/audio"/path
            assert file.exists() and Path(str(file)+".import").exists()
            writer.writerow([key,item["title"],item["bus"],n,item["seconds"],item["loop"],
                "music_v2_5" if item["bus"]=="Music" else "eleven_text_to_sound_v3",file.relative_to(ROOT).as_posix(),hashlib.sha256(file.read_bytes()).hexdigest()])
            total+=1
assert total==334
template=(HERE/"listening_room.html").read_text(encoding="utf-8")
(DEST/"index.html").write_text(template.replace("INVENTORY",json.dumps(listening,ensure_ascii=False).replace("</","<\\/")),encoding="utf-8")
print("Private gallery",len(ROOMS),"rooms,",len(listening),"events,",total,"recordings, 5 MP4s")
