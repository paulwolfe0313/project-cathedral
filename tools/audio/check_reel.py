"""Measure PCM in original Godot AVI, retain unmodified MJPEG frames for visual review."""
import array
import math
from pathlib import Path
import re
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT/".godot"/"audio-review"
for name in sys.argv[1:]:
    assert re.fullmatch("[a-z_0-9]+",name)
    images = 0
    samples = array.array("h")
    with (CACHE/(name+".avi")).open("rb") as f:
        header = f.read(375)
        assert b"vidsMJPG" in header and b"auds" in header
        assert struct.pack("<HHI",1,2,48000) in header
        f.seek(header.index(b"movi")+4)
        while True:
            mark = f.read(4)
            if mark not in (b"00db",b"01wb"): break
            count = int.from_bytes(f.read(4),"little")
            block = f.read(count)
            if count % 2: f.read(1)
            if mark==b"00db":
                if images in (15,87,142,228,300,385,482,534,681,907):
                    (CACHE/f"{name}_{images}.jpg").write_bytes(block)
                images += 1
            else: samples.frombytes(block)
    assert images>25 and abs(images*3200-len(samples))<=3200
    peak = max(max(samples),-min(samples))
    clipped = sum(v==32767 or v==-32768 for v in samples)
    rms = math.sqrt(sum(v*v for v in samples)/len(samples))
    assert peak>500 and rms>30
    db = lambda v: round(20*math.log10(v/32768),2)
    print(name, images, "frames", round(images/30,2), "s, stereo PCM", len(samples)//2,
          "frames, peak", db(peak), "dBFS RMS",db(rms),"dBFS, full scale",clipped)
    encoded = ROOT/"reviews"/"held_sea"/(name+".mp4")
    if encoded.is_file():
        data = encoded.read_bytes()
        assert b"avc1" in data and b"mp4a" in data
        print("H.264 + AAC",len(data),"bytes")
