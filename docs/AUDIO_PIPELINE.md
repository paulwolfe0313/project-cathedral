# Recording and playback for Project Cathedral

## 4D.5 · The Last Prisoner

[Offline plan](../tools/audio/prisoner.json) · [Cue inventory](../reviews/held_sea/4d5/audio/sound_log.json) · [Listening notes](LAST_PRISONER_PROOF.md)

Run `python -I -B tools/audio/plan_prisoner.py` for the local comparison only. The queue has 31 new effects and six carried forward, estimated at 953 credits together, plus six unpriced spoken lines. The owner authorized necessary 4D.5 work. No provider calls were made. The protected credential and archive were missing. Reconcile private receipts before submitting anything. Use original or approved voices only. The campaign already plays existing local cues with captions.

## 4D.4 · Veyr

User authorization covers available allowance and prepaid credits for 4D.4 only, with no separate purchase, subscription change or overage. No provider activity occurred in this run. The protected credential, raw archive and both private ledgers were absent. The balance is unknown. Do not infer it from any earlier phase. Keep the established safety checks. Resume at IDL-11 after reconciling the private receipts and in-flight jobs against real account access.

The [offline planner](../tools/audio/plan_veyr.py) uses the [Veyr recording brief](../tools/audio/veyr.json) with the existing job and duplicate checks. The [queue](../reviews/held_sea/4d4/queue.json) estimates 9,320 credits for 59 jobs excluding 17 unpriced speech lines. Fourteen earlier requests are included once. No takes were generated or approved. The live title and Yard use local substitutions. Mara and Rusk remain captioned. Review the [sound log](../reviews/held_sea/4d4/sound_log.json), [listening reel](../reviews/held_sea/4d4/listen.wav), [cast timing](../reviews/held_sea/4d4/cast/signals.json) and [production handoff](veyr/HANDOFF.md). Keep generation out of the game.

## The Second Count · 4D.3 archive

The 4D.3 allowance is capped at 4,376 credits across effects, score and speech. No requests, reservations, imported takes or charges in this phase. An offline readiness check found no usable protected credential or complete private archive and ledgers. No TLS generation check was made. The historical budgets below are closed. Do not spend against them.

Run the [offline calculation](../tools/audio/plan_count.py) against [second_count.json](../tools/audio/second_count.json). Twenty effects across twelve IDs reserve 1,060 credits. One 162 s two-phase original piece reserves 2,916. Eight caption lines have a separate 400-credit maximum pending licensed original voices, actual pricing, service access and a speech adapter. These are ceilings. Actual account balance and provider usage remain unknown. Restore the private archive, both ledgers, protected setup and access before enabling any generation. Do not share keys in chat or inspect an unrelated project.

The [cue table](../scripts/count/count_mix.gd) names every substitute, pitch and gain. [Score routing](../scripts/audio/orchestra.gd) uses the local Pell composition until a new track exists. See [the handoff](SECOND_COUNT.md) for cue priorities. Audition each new source alone, then through its real bus and in the game with music, damage, voice priorities, room beds and ducking together. Include captions, quiet modes, a disconnected device, physical headphones and laptop speakers in the listening pass. Keep raw files and receipts private. Rehearse join points, draw the player’s attention to the first cast, and retain silence after the machinery stops.

> **4D.2** · The prison reuses the private catalog with three acoustic spaces, timed foley, distant lock checks and silence after the watchman. See [cue substitutions and listening checks](PRISON_OPENING.md#sound-and-listening-notes). Keep recordings and capture output local.

The playable game, Audio Studio and Environment Studio use locally imported Godot resources. The only development network client lives inside [tools/audio](../tools/audio), behind a `.gdignore`. Keep export presets restricted to resources. Do not publish the local listening room or distribute the individual recordings.

## Access and recovery

Run from the project root in Windows PowerShell 5.1. The dev tools use the installed Python 3.14 standard library and Godot 4.8 console. All the operations below can be run with the game closed.

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File .\tools\audio\setup_elevenlabs.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\test_elevenlabs.ps1 -CheckTLS
```

Paste the complete secret only into the masked local dialog. Cancel leaves the previous credential alone. Save protects the credential with current-user [Windows DPAPI](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.security/convertfrom-securestring?view=powershell-5.1) and restricts the folder ACL to that Windows account. DPAPI protects data at rest. A program already running as that same account can potentially decrypt it. The setup and verification tools check syntax, ACL and decryption. TLS verification sends no sound request. A successful generation verifies the corresponding API permission.

- The encrypted file is `%LOCALAPPDATA%\ProjectCathedral\Credentials\elevenlabs.dpapi`. Keep it off other machines, outside Git, outside exports and out of shell arguments.
- The private archive is `%LOCALAPPDATA%\ProjectCathedral\Audio`. Keep a secure, access-controlled backup including `raw`, both JSONL ledgers and any replaced masters. Each fingerprint folder pairs the original file with metadata, prompt or composition plan, model, format, generation date, duration, variation, SHA-256, estimated reserve and any provider-reported cost.
- To recover on another authorized workstation, transfer **only** that private Audio archive over an approved secure channel. Restore the same revision of the manifests. Put the archive in the matching per-user location. Run the following offline commands. Credential setup is needed only for new generation.

```powershell
$py = "$env:LOCALAPPDATA\Programs\Python\Python314\python.exe"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\generate_batch.ps1 -Initialize
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\generate_batch.ps1 -RestoreOnly -NoImport
& $py -I -B .\tools\audio\production.py --restore
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\generate_batch.ps1 -RestoreOnly
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\validate_audio.ps1
& $py -I -B .\tools\audio\production.py --validate
```

The last restore invokes a headless Godot import. No command above issues a billable POST. For a relocated Python or Godot executable, update the local command path or supply `-Godot` to the batch wrapper. On a clean checkout without private imports, missing cues resolve to silence. The original synthesized menu note and title fallback remain available.

### Original integration recordings

The first Audio Studio page opens these files relative to the checkout. They remain available in the private gallery alongside the new library.

| Key | Trigger | Runtime master |
|---|---|---|
| 1 | Sword enters its active cut | `assets/audio/weapons/swords/sword_light_swing_01.mp3` |
| 2 | Sword contacts plate | `assets/audio/impacts/metal/sword_impact_plate_01.mp3` |
| 3 | Projectile hits stone | `assets/audio/impacts/stone/arrow_impact_stone_01.mp3` |
| 4 | Hollow Nave air | `assets/audio/ambience/hollow_nave_ambience_01.mp3` |

## Planning new work

1. Edit the [production manifest](../tools/audio/production.json). Preserve existing IDs. Use a fresh stem for a proposed replacement and audition it before switching the public event mapping. Existing production files with different checksums are protected. The four original jobs retain a separately bounded [integration manifest](../tools/audio/audio_manifest.json).
2. Inspect the resulting plan. The program validates event names, duration, variation bounds, duplicate request fingerprints and matching existing files. It reserves the full batch before starting and requires explicit execution, count and budget arguments. Use one writer per private archive. Never erase a ledger to get around a reservation.
3. A newly authorized job uses `--event` or `--group` together with `--execute --limit N --budget C`. Do not change the ceiling or reuse this grant for a later pass. Review the plan against the current published prices, remaining key quota and account balance first. Paid generation for this pass has ended.
4. After new files are approved, rebuild [catalog.json](../scripts/audio/catalog.json) using `--catalog`. Reimport through Godot, validate, test and audition. Keep the catalog and manifests in source control. Local samples and import sidecars are ignored. For exports that select only referenced scenes, explicitly include the private runtime audio directory in the authorized game build and verify the exported package, since cue paths are dynamic.

```powershell
& $py -I -B .\tools\audio\production.py
& $py -I -B .\tools\audio\production.py --group wax
& $py -I -B .\tools\audio\production.py --event score.pell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\audio\generate_audio.ps1 -Id sword_light_swing_01 -DryRun
```

The original integration wrapper also accepts one explicit `-ReplaceSha256` when restoring or replacing a selected file. It preserves a private copy of the former runtime bytes. A replacement still needs available generation authority. A published job can be restored repeatedly without a generation request.

### Error handling

The HTTPS client validates the official certificate and sends a single POST per reservation. It never follows redirects, fetches unrelated account resources, or prints the secret, raw responses or headers. The local ledger records each reservation before dispatch. On 429, wait for any indicated interval and reconcile the attempt. For a timeout, disconnect, unexpected response or failed local publication, check the private history and provider billing before acting. If a master and metadata are present, use offline restore. A prior attempt without a master blocks an automatic retry. The two rejected integration attempts and explicitly authorized corrections remain in the ledger.

### December 17 cost record

| Group | Delivered | Reserved | Returned billing units |
|---|---:|---:|---:|
| Integration | 4 effects | 500 including two rejected attempts | 111 on four successful calls |
| Wax Market and common actions | 120 | 6,090 | 1,666 |
| Regional layers | 47 | 5,289 | 1,451 |
| Hero, gear, impacts and interactions | 85 | 2,930 | 811 |
| Remaining creatures and bosses | 57 | 3,644 | 997 |
| Music including Wax Market | 21 | 27,090 | Unavailable |
| Total | 334 | 45,543 | 5,036 reported for successful effects |

The provider did not return a billing figure on the music responses or the two rejected credential attempts. The total actual debit and remaining account balance are unknown. The remaining **planning allowance** is 4,457 credits against the 50,000 pass ceiling. No further generation is planned. Music totals 1,505 requested seconds. At the published approximate rate of 900 credits per minute that is about 22,575 credits, or about 27,611 with the reported effects. The budget holds a larger reserve of 18 credits per music second and 40 per effects second.

- [Sound Effects API](https://elevenlabs.io/docs/api-reference/text-to-sound-effects/convert) supports explicit 0.5–30 second durations, prompt influence and the loop flag. All effects used `eleven_text_to_sound_v3`, stereo MP3, 44.1 kHz and 192 kbps, verified against the Creator account. Provider loops were requested for ambient beds.
- [Music API](https://elevenlabs.io/docs/api-reference/music/compose) used `music_v2_5` and stereo 48 kHz MP3 at 192 kbps. Each boss uses three timed chunks in one request. Other pieces use an instrumental instruction with explicit duration. No recording, named artist or named soundtrack was provided.
- [Pricing](https://elevenlabs.io/pricing), [API pricing](https://elevenlabs.io/pricing/api) and [billing terminology](https://elevenlabs.io/docs/help-center/account/general/have-characters-changed) distinguish published estimates and plan-dependent rates. Only the returned `character-cost` value is recorded as reported. No subscription or quota changes are made.

## Game integration

[SoundStage](../scripts/audio/sound_stage.gd) creates the logical buses once, groups world sources through cathedral acoustics, filters sheltered weather and limits the master. It owns 18 shared effect slots with 2D and flat players, priority eviction, per-event gates and two ambient decks. The [library](../scripts/audio/library.gd) uses a separate random generator and excludes the previous take. The [foley controller](../scripts/audio/foley.gd) observes the actual planted legs, attacks, damage and enemy states. The vial controller dispatches activation on the original 14/26 consumption boundary. The projectile sweep determines the first real material or actor. No new hit test decides damage.

The [music director](../scripts/audio/orchestra.gd) keeps region bookmarks, ducks around warnings, changes priority for death and victory, and overlaps the ends of playback regions. Boss intros occupy 0–6 seconds. Phase I runs from 6 to 102 seconds, phase II from 102 to 198. Half-health logic in the original enemy controller selects the escalation. Playback overlaps are timed fades. A musical downbeat or waveform-perfect join still needs listening review. The common motif requested in the score is D4, A3, B-flat3, E4, F4. Its exact rendition and the consistency of synthesized voices require human review.

### Audio Studio

Open [audio_studio.tscn](../scenes/tests/audio_studio.tscn). Choose a category with Tab or Shift+Tab, a page with Page Up/Down, and a sound with 1–4. The first page contains the four original recordings. V cycles alternative takes. Space replays, S stops, L loops, minus and plus change gain, brackets change pitch, P changes positional mode, arrows move the source, R toggles cathedral reverb and F toggles filtering. B/N trim the selected bus. M mutes it, I isolates it and Home clears the mix adjustments. A fades in the Nave and X crossfades near and distant pitches of that bed. T previews the two phases when either boss track is selected. Clickable transport and adjustment controls mirror the main shortcuts. Esc closes the window.

Use Q or the shoulder buttons from Settings to open the extended mix and world options. The original master, music and effects controls remain. Independent trims, lightning reduction, shadows, reflections, density and lighting use the existing preference file in a normal session. Review sessions have no personal preference path. In multiwindow trial review, background game windows mute their own output.
