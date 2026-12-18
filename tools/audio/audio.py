"""Development-only SFX runs. Windows, Python 3.11+, standard library only."""
import argparse
import ctypes as ct
import hashlib
import http.client
import io
import json
import math
import msvcrt
import os
import re
import ssl
import sys
import uuid
import wave
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
LIB = ROOT / "assets" / "audio"
PROFILE = Path(os.environ["LOCALAPPDATA"]) / "ProjectCathedral"
KEY = PROFILE / "Credentials" / "elevenlabs.dpapi"
PRIVATE = PROFILE / "Audio"
STORE = PRIVATE / "raw"
LOG = PRIVATE / "phase_5a1.jsonl"
HOST = "api.elevenlabs.io"
# This release's live grant is independent of user-editable preview limits.
SCOPE = {"sword_light_swing_01": 1, "sword_impact_plate_01": 1.5,
         "arrow_impact_stone_01": 1.5, "hollow_nave_ambience_01": 6}
PHASE = "phase_5a1"
FORMATS = ("mp3_44100_192", "mp3_44100_128", "wav_48000", "wav_44100", "wav_24000")
MODELS = ("eleven_text_to_sound_v3", "eleven_text_to_sound_v2")
FOLDERS = """player/footsteps player/movement player/combat player/healing player/injury
weapons/swords weapons/daggers weapons/greatswords weapons/bows weapons/maces weapons/shields
impacts/metal impacts/stone impacts/wood impacts/flesh impacts/water enemies bosses
environment/weather environment/water environment/fire environment/vegetation environment/architecture
ambience interface music""".split()


class Stop(Exception):
    """Only safe, non-sensitive, application-defined descriptions go here."""


def require(ok, reason):
    if not ok:
        raise Stop(reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def utc():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def encode(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, allow_nan=False,
                      separators=(",", ":")).encode("utf-8")


def private_path_check():
    require(not PRIVATE.resolve().is_relative_to(ROOT) and not KEY.resolve().is_relative_to(ROOT),
            "Private paths must be outside the checkout.")


def publish(path, data, replace=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name("." + uuid.uuid4().hex + ".part")
    try:
        with tmp.open("xb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        if replace:
            os.replace(tmp, path)
        else:
            # On Windows renaming onto an existing file fails closed.
            tmp.rename(path)
    finally:
        tmp.unlink(missing_ok=True)


@contextmanager
def exclusive():
    PRIVATE.mkdir(parents=True, exist_ok=True)
    with (PRIVATE / "generation.lock").open("a+b") as lock:
        lock.seek(0)
        try:
            msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        except OSError:
            raise Stop("Another generation or restore is active.") from None
        try:
            yield
        finally:
            lock.seek(0)
            msvcrt.locking(lock.fileno(), msvcrt.LK_UNLCK, 1)


def record(entry):
    with LOG.open("ab") as out:
        out.write(encode({"utc": utc(), **entry}) + b"\n")
        out.flush()
        os.fsync(out.fileno())


def history():
    return [json.loads(line) for line in LOG.read_bytes().splitlines()] if LOG.exists() else []


def active_reservations(events):
    # A manually authorized correction may release a single identified HTTP 400.
    # Keep both attempts in the ledger. Never release uncertain or billed attempts.
    pending = []
    for i, entry in enumerate(events):
        if entry["state"] == "reserved":
            pending.append(entry)
        elif entry["state"] == "correction_authorized":
            matches = [r for r in pending if r["id"] == entry["id"] and
                       r["utc"] == entry["original_utc"] and r["fingerprint"] == entry["fingerprint"]]
            require(len(matches) == 1, "Ambiguous correction.")
            original = events.index(matches[0])
            result, failure = events[original+1:original+3]
            require(result["state"] == "response" and result["http_status"] == 400 and
                    result["character_cost"] is None and failure["state"] == "failed" and
                    result["fingerprint"] == failure["fingerprint"] == entry["fingerprint"] and
                    any(e["state"] == "published" for e in events[original+3:i]) and
                    not any(e["state"] == "correction_authorized" and e["id"] == entry["id"]
                            for e in events[:i]), "Invalid correction record.")
            pending.remove(matches[0])
    return pending


def requests(spec):
    jobs = []
    for row in spec["sounds"]:
        name = row["id"]
        require(re.fullmatch(r"[a-z][a-z0-9_]*_01", name), "Use a lowercase ID ending in _01.")
        category = row["category"]
        require(re.fullmatch(r"[a-z0-9_]+(?:/[a-z0-9_]+)*", category), "Unsafe category.")
        require((LIB / category).resolve().is_relative_to(LIB.resolve()), "Unsafe path.")
        count = row.get("variations", 1)
        require(type(count) is int and 1 <= count <= 99, "Invalid variation count.")
        fmt = row.get("output_format", spec["output_format"])
        model = row.get("model_id", spec["model_id"])
        duration = float(row["duration_seconds"])
        influence = float(row.get("prompt_influence", spec["prompt_influence"]))
        require(fmt in FORMATS and model in MODELS, "Unsupported model or output.")
        require(.5 <= duration <= 30 and 0 <= influence <= 1, "Duration or influence out of range.")
        require(isinstance(row["loop"], bool) and not (row["loop"] and fmt.startswith("wav")),
                "Loop requests require an MP3 delivery format.")
        require(isinstance(row["prompt"], str) and row["prompt"].strip(), "Empty prompt.")
        payload = {"text": row["prompt"], "duration_seconds": duration, "model_id": model,
                   "prompt_influence": influence, "loop": row["loop"]}
        for i in range(1, count + 1):
            job = {"id": name[:-2] + f"{i:02}", "event": row["event"], "description": row["description"],
                   "variation": i, "category": category, "output_format": fmt,
                   "estimated_credits": math.ceil(duration * max(40, float(spec["credits_per_second"]))),
                   "request": payload}
            job["fingerprint"] = sha(encode([payload, fmt, i]))
            jobs.append(job)
    require(len(jobs) == len({x["id"] for x in jobs}), "Duplicate ID.")
    require(len(jobs) == len({x["fingerprint"] for x in jobs}), "Duplicate request.")
    return jobs


def target(job):
    result = LIB / job["category"] / (job["id"] + "." + job["output_format"][:3])
    require(result.resolve().is_relative_to((ROOT / "assets").resolve()) and
            result.resolve().is_relative_to(LIB.resolve()), "Unsafe runtime location.")
    return result


def source(job):
    return STORE / job["fingerprint"] / target(job).name


def inspect_mp3(data, sample_rate=44100):
    # MPEG-1 Layer III at 44.1 or 48 kHz. Check complete frame lengths, including padding.
    offset = 0
    if data.startswith(b"ID3"):
        require(len(data) >= 10 and max(data[6:10]) < 128, "Malformed ID3.")
        offset = 10 + sum(b << (7 * (3-i)) for i, b in enumerate(data[6:10]))
        if data[5] & 16:
            offset += 10
    rates = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0]
    frames, bitrates, channels = 0, [], 0
    while offset < len(data):
        h = data[offset:offset+4]
        if (len(data)-offset == 128 and h.startswith(b"TAG")) or (h == bytes(4) and not any(data[offset:])):
            break
        require(len(h) == 4 and h[0] == 255 and h[1] & 254 == 250 and h[2] & 12 == (4 if sample_rate == 48000 else 0),
                "Expected the requested sample rate and MPEG-1 Layer III frames.")
        kbps = rates[h[2] >> 4]
        require(kbps > 0, "Invalid MPEG bitrate.")
        channels = 1 if h[3] >> 6 == 3 else 2
        offset += (144000 * kbps) // sample_rate + ((h[2] >> 1) & 1)
        require(offset <= len(data), "Truncated MPEG frame.")
        frames += 1
        bitrates.append(kbps)
    require(frames > 1, "Empty audio.")
    return frames * 1152 / sample_rate, sample_rate, channels, round(sum(bitrates)/frames)


def is_music(job):
    return job["request"]["model_id"] == "music_v2_5"


def duration_of(job):
    return job["seconds"] if is_music(job) else job["request"]["duration_seconds"]


def inspect_audio(job, data):
    require(500 < len(data) < 16000000, "Invalid audio byte count.")
    fmt = job["output_format"]
    if fmt.startswith("mp3"):
        duration, rate, channels, kbps = inspect_mp3(data, int(fmt.split("_")[1]))
    else:
        with wave.open(io.BytesIO(data), "rb") as stream:
            rate, channels = stream.getframerate(), stream.getnchannels()
            samples = stream.getnframes()
            require(stream.getsampwidth() in [2, 3, 4] and channels in [1, 2], "Unsupported WAV.")
            require(len(stream.readframes(samples)) == samples*channels*stream.getsampwidth(), "Truncated WAV.")
            duration, kbps = samples/rate, None
    require(rate == int(fmt.split("_")[1]), "Unexpected sample rate.")
    require(abs(duration-duration_of(job)) <= (.55 if is_music(job) else .16), "Unexpected audio duration.")
    return {"seconds": round(duration, 4), "hz": rate, "channels": channels,
            "mean_kbps": kbps, "bytes": len(data), "sha256": sha(data)}


class Blob(ct.Structure):
    _fields_ = [("size", ct.c_uint32), ("data", ct.c_void_p)]


@contextmanager
def credential():
    # PowerShell 5.1 ConvertFrom-SecureString uses a hex DPAPI blob on Windows.
    # Only this HTTPS client decodes it, immediately before constructing the header.
    require(KEY.is_file() and not KEY.is_symlink(), "Run setup_elevenlabs.ps1 first.")
    encrypted = bytes.fromhex(KEY.read_text(encoding="ascii"))
    buf = ct.create_string_buffer(encrypted)
    incoming = Blob(len(encrypted), ct.addressof(buf))
    plain = Blob()
    crypt = ct.WinDLL("crypt32", use_last_error=True)
    require(crypt.CryptUnprotectData(ct.byref(incoming), None, None, None, None, 1, ct.byref(plain)),
            "Windows could not decrypt the credential for this account.")
    key = bytearray()
    try:
        require(24 <= plain.size <= 1024 and plain.size % 2 == 0, "Check the saved credential.")
        chars = (ct.c_uint16 * (plain.size // 2)).from_address(plain.data)
        for code in chars:
            require(32 < code < 127, "The saved credential has invalid characters. Re-enter it locally.")
            key.append(code)
        require(re.fullmatch(rb"(?:sk_[a-zA-Z0-9_-]{29,508}|[a-fA-F0-9]{32})", key),
                "Saved value is not a complete standard key. Use the private dialog.")
        yield key
    finally:
        key[:] = bytes(len(key))
        ct.memset(plain.data, 0, plain.size)
        ct.windll.kernel32.LocalFree(ct.c_void_p(plain.data))


def reason(response):
    # Map untrusted provider messages to fixed local labels. No raw body or header values leave here.
    try:
        data = json.loads(response.read(32768)).get("detail", {})
        lower = str(data).lower()
    except Exception:
        return "No recognised provider detail."
    hints = {"output_format": "output format", "output format": "output format",
             "bitrate": "bitrate", "mp3": "MP3 format", "sample rate": "sample rate",
             "duration": "duration", "minimum": "minimum", "maximum": "maximum",
             "prompt_influence": "prompt influence", "prompt": "prompt",
             "too long": "too long", "too short": "too short", "characters": "length",
             "loop": "loop", "model": "model compatibility", "v3": "SFX v3",
             "safety": "safety filter", "moderation": "moderation",
             "api key": "key", "api_key": "key", "quota": "quota", "credits": "credits",
             "free": "free tier", "paid": "plan", "plan": "plan", "tier": "plan",
             "permission": "permissions", "subscription": "subscription",
             "unauthorized": "authorization", "unsupported": "unsupported parameter",
             "disabled": "disabled", "restricted": "restricted", "not allowed": "not allowed",
             "unusual": "activity check", "verification": "verification", "busy": "capacity",
             "invalid": "invalid input", "content-type": "content type"}
    tags = list(dict.fromkeys(value for token, value in hints.items() if token in lower))
    return "Provider categories: " + (", ".join(tags) if tags else "unclassified")


def fetch(job):
    # Exactly one POST. The credential never enters an argument, environment variable or log.
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    ctx.load_default_certs()
    conn = http.client.HTTPSConnection(HOST, timeout=480 if is_music(job) else 120, context=ctx)
    conn.set_debuglevel(0)
    base = {"id": job["id"], "fingerprint": job["fingerprint"], "phase": PHASE}
    reserved = False
    try:
        conn.connect()
        with credential() as key:
            body = encode(job["request"])
            record({**base, "state": "reserved", "duration_seconds": duration_of(job),
                    "estimated_credits": job["estimated_credits"]})
            reserved = True
            route = "/v1/music" if is_music(job) else "/v1/sound-generation"
            if job["output_format"] != "mp3_44100_128":
                route += "?output_format=" + job["output_format"]
            conn.request("POST", route, body,
                         {"xi-api-key": key, "Content-Type": "application/json", "User-Agent": "ProjectCathedral-Audio/1.0", "Accept": "*/*"})
        response = conn.getresponse()
        cost = response.getheader("character-cost", "")
        cost = float(cost) if re.fullmatch(r"[0-9]{1,9}(\.[0-9]{1,6})?", cost) else None
        record({**base, "state": "response", "http_status": response.status, "character_cost": cost})
        if response.status != 200:
            error = {401: "Check the saved key and Sound Effects permission.",
                     403: "Check the key scope and plan.", 422: "Check the model and parameters.",
                     429: "Rate limited. Do not retry automatically."}.get(response.status, "Check the provider dashboard.")
            delay = response.getheader("Retry-After", "")
            if response.status == 429 and re.fullmatch(r"[0-9]{1,5}", delay):
                error += f" Retry-After {delay} s."
            raise Stop(f"HTTP {response.status}. {error} {reason(response)}. Reservation retained.")
        data = response.read(16000000)
        require(data[:3] in (b"ID3", b"RIF") or data[:1] == b"\xff", "Unexpected response type.")
        raw = source(job)
        publish(raw, data)
        details = {**job, "generated_at": utc(), "character_cost": cost, "sha256": sha(data)}
        publish(raw.with_suffix(".json"), encode(details))
        record({**base, "state": "downloaded", "sha256": details["sha256"]})
        return cost
    except Exception as exc:
        record({**base, "state": "failed" if reserved else "failed_before_send"})
        if isinstance(exc, Stop):
            raise
        if reserved:
            raise Stop("Incomplete operation. Check private history and billing. Never retry blindly.") from None
        raise Stop("Connection or credential unavailable before dispatch. No request sent.") from None
    finally:
        conn.close()

def check_raw(job):
    raw = source(job)
    data = raw.read_bytes()
    details = json.loads(raw.with_suffix(".json").read_bytes())
    require(all(details.get(k) == v for k, v in job.items()), "Source metadata mismatch.")
    info = inspect_audio(job, data)
    require(details["sha256"] == info["sha256"], "Source checksum mismatch.")
    return data, details, info


def run(args):
    private_path_check()
    spec = json.loads((HERE / "audio_manifest.json").read_text(encoding="utf-8-sig"))
    jobs = requests(spec)
    if args.id:
        jobs = [job for job in jobs if job["id"] == args.id]
    require(jobs, "No matching sound.")
    if args.init:
        for folder in FOLDERS:
            (LIB / folder).mkdir(parents=True, exist_ok=True)
        print("Audio directories ready.")
        return
    if args.validate:
        for job in jobs:
            data, details, info = check_raw(job)
            require(target(job).read_bytes() == data, "Runtime audio does not match the private master.")
            print("VALID", job["id"], info["seconds"], "sec", info["hz"], "Hz", info["channels"],
                  "channel(s)", info["mean_kbps"], "kbps", "character-cost", details["character_cost"],
                  "sha256", info["sha256"])
        return
    if args.replace_sha256:
        require(len(jobs) == 1 and re.fullmatch("[a-f0-9]{64}", args.replace_sha256.lower()),
                "Replacing requires a single ID and the previous runtime SHA-256.")
    events = history()
    past = active_reservations(events)
    attempts = sum(e["state"] == "reserved" for e in events)
    pending, publication = [], []
    for job in jobs:
        dest, raw = target(job), source(job)
        mode = "generate"
        require(not dest.is_symlink(), "Refusing a linked destination.")
        if raw.is_file():
            data, _, _ = check_raw(job)
            mode = "restore"
            if dest.is_file() and dest.read_bytes() == data:
                mode = "cached"
        if mode != "cached":
            if dest.exists():
                require(args.replace_sha256 and args.id and sha(dest.read_bytes()) == args.replace_sha256.lower(),
                        "Existing audio protected. Select one ID and supply its exact prior checksum to replace.")
            publication.append(job)
        if mode == "generate":
            require(not raw.with_suffix(".json").exists(), "Missing private source. Restore from backup.")
            pending.append(job)
        print(mode.upper(), job["id"], job["request"]["duration_seconds"], "sec",
              job["output_format"], "loop" if job["request"]["loop"] else "one-shot")
    seconds = sum(j["request"]["duration_seconds"] for j in pending)
    credits = sum(j["estimated_credits"] for j in pending)
    print(f"Plan: {len(pending)} new request(s), {seconds:g} s, {credits} estimated credits. "
          f"{attempts} prior attempts, {len(past)} counted against the four-sound grant.", flush=True)
    require(len(pending) <= min(args.limit, spec["max_requests"]) and
            seconds <= min(args.seconds, spec["max_seconds"]) and
            credits <= min(args.budget, spec["max_credits"]), "Batch budget exceeded.")
    if not args.execute and not args.restore:
        print("Dry run. No requests, writes or credential access.")
        return
    require(not args.restore or not pending, "Offline restore needs all selected raw sources.")
    if pending:
        require(spec["phase"] == PHASE and len(past)+len(pending) <= 4 and
                seconds+sum(e["duration_seconds"] for e in past) <= 10 and
                credits+sum(e["estimated_credits"] for e in past) <= 400,
                "Phase grant exhausted. Check private history.")
        for job in pending:
            require(job["variation"] == 1 and SCOPE.get(job["id"]) == job["request"]["duration_seconds"],
                    "Outside the four-sound grant.")
            require(all(e["id"] != job["id"] and e["fingerprint"] != job["fingerprint"] for e in past),
                    "Existing attempt recorded. Manual reconciliation required.")
    made, restored, costs = 0, 0, []
    try:
        for job in publication:
            fresh = job in pending
            if fresh:
                print("Sending", job["id"], flush=True)
                costs.append(fetch(job))
                made += 1
            data, details, info = check_raw(job)
            dest = target(job)
            replace = dest.is_file()
            if replace:
                require(args.replace_sha256 and sha(dest.read_bytes()) == args.replace_sha256.lower(),
                        "Runtime asset changed since planning. Private source retained.")
                backup = PRIVATE / "replaced" / sha(dest.read_bytes()) / dest.name
                if not backup.exists():
                    publish(backup, dest.read_bytes())
            publish(dest, data, replace)
            if "measured" not in details:
                details["measured"] = info
                publish(source(job).with_suffix(".json"), encode(details), True)
            if not fresh:
                restored += 1
            record({"id": job["id"], "phase": PHASE, "state": "published", "sha256": info["sha256"]})
            print("OK", dest.relative_to(ROOT), info["seconds"], "s", info["mean_kbps"],
                  "kbps", "character-cost", details["character_cost"], flush=True)
    except Exception:
        print("Batch halted at", job["id"], "1 failed operation. Remaining requests skipped.")
        raise
    finally:
        print("Generated", made, "restored", restored, "cached", len(jobs)-len(publication),
              "reported character-cost", sum(costs) if costs and None not in costs else "unavailable")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--id")
    parser.add_argument("--replace-sha256")
    parser.add_argument("--limit", type=int, default=4)
    parser.add_argument("--seconds", type=float, default=10)
    parser.add_argument("--budget", type=int, default=400)
    mode = parser.add_mutually_exclusive_group()
    for option in ("--init", "--execute", "--restore", "--validate", "--dry-run"):
        mode.add_argument(option, action="store_true")
    args = parser.parse_args()
    try:
        private_path_check()
        if args.execute or args.restore:
            with exclusive():
                run(args)
        else:
            run(args)
    except Stop as exc:
        print("STOP", exc)
        return 1
    except Exception:
        print("STOP Local file, data or permission error. Check the manifest and private history.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
