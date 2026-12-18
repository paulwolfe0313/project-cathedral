# The Ninth Intake | Phase 4D.2

> Historical opening and comparison results. For the three-step drawer, folded stair, new routes, Rusk, record, new trial disk path and current commands use [The Second Count](SECOND_COUNT.md). Preserve the 4D.2 gallery and lab.

The title still enters [Pilgrimage](../scenes/demo/pilgrimage.tscn). New Game opens in Veyr, Year 19 after the Homecoming. Version 4 is the production choice. Continue uses the character's bound anchor. The [four-way comparison](COMBAT_REVIEW_4D1.md) remains a separate laboratory. All paths below are for the 2D checkout.

## Play without touching a personal character

Run in PowerShell. The first command after setup opens a disposable campaign.

```powershell
Set-Location C:\GameDev\project-cathedral
$godot = 'C:\Users\PaulWolfe\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe'
& $godot --path . -- --trial --intake
```

- **No saves** appears in the title bar. F6 on [Ninth Intake](../scenes/tests/ninth_intake.tscn) is another disposable entrance. K reduces combat effects and F7 shows contact, protection, body footprints, exit and obstruction. Use the comparison scene's keys 1–4 to compare builds. The old bare `-- --trial` invocation keeps its district baseline for existing fixtures.
- **Test Continue** with `& $godot --path . -- --trial --intake --intake-slot`. This writes only the test character under `reviews/held_sea/4d2/lab/character.json`. Take the keys, quit to desktop, launch that same command and Continue. The open door should persist at Lot 47's cell. Repeat after leaving a mark. Look for the lit hand at the washhouse. Kill the watchman, quit before taking his pass and check that the pass remains in the gallery. Repeat after seating the bridge. Close each instance before the next launch.
- **Normal campaign** uses F5 or `& $godot --path .`. This accesses the real save. Select Continue for an old character. Choosing New Game on an occupied character opens a confirmation with Cancel selected. Explicit replacement starts a new character in the same slot. Use either trial above to preserve personal progress during playtesting.

## A walk through the opening

1. Let the count run for about 21 seconds. Watch a single light cross the cracked XLVII arch. Count the paired turns, the withdrawn hands and the release of water. Reach right to Edrin with E / Y. His ring stays. Take the keys, head left and decide whether to free Mara. Enter / A advances speech, X / D-pad left skips, G / D-pad right recalls. Read the lintel. Hold S / down at the west service stair.
2. Try the trough, pick up the Warden’s Cudgel and Amber Vial to the right, then try a short hit, a heavy hit and a roll at the post and cloth. Put a palm on the Witness Font once. The next use asks before resting. Go past the shutter. Listen behind the pier. Take a hit and retreat to drink with F / LT. Try dying once.
3. Face the officer. When the elbow draws in, let him step, then roll toward him with Ctrl / B. Turn and tap light. When the boot plants, wait through the delay and punish the miss with a held heavy. Or retreat and step back in during recovery. The watchman awards 38 brass once. Collect the pass separately. Read the desk for a clue to seven more brass beyond the lowest wash step.
4. Go all the way right. Hold W / up to climb. Unlock the gate to the left. Stand under XLVII and look back. Work the chain, wait for the deck to seat and cross both ways. Watch for the answering dust. Mara can still be freed. On the east side open the locker and take the service passage. The blade goes into inventory. The equipped cudgel stays in hand.
5. In Hollow Nave the return door is immediately left of the golden font. Rest at a district font with the vial for a third draught. Check M for the new connection, Tab for gear. The [district guide](PLAYTEST.md) covers eight rooms, both old fonts and both bosses. Saintless Cell is a different location. The Weigh Yard and Bell Cistern are closed.

The handprint, Edrin's ring, prisoners' labor below Odran's relief and Lot 47's history carry the approved opening. The desk, gang wages, wash drain and Mara's family recollection are local staging for this build. The knocks have no stated source. The opening gives no new explanation of the Held Sea, Homecoming, suspended stone or Severin's hands.

## State and recovery

[Session](../scripts/demo/session.gd) resolves the edition and save path before child initialization. [Chronicle](../scripts/demo/chronicle.gd) uses `user://cathedral_pilgrimage_v1.json` at `%APPDATA%\Godot\app_userdata\ProjectCathedral\` on this Windows setup. The filename stays stable across schemas. The primary is verified through a temporary file, a previous good primary rotates to `.bak` and the committed file is read back. A supported valid backup can recover a damaged or missing primary. Unsupported future data in either generation blocks writing. Unreadable occupied slots are protected. A failed write leaves play in memory and shows a warning. A disposable trial reports session progress.

- District characters continue as v1 at `nave` or `court`, retaining the blade requirement, build, discoveries, flags, survey, pins and three drinks. There is no migration on load. Explicit replacement archives the valid v1 character byte for byte, including a sole surviving backup, in `.v1` before rotation. Distinct earlier archives are kept with numbered suffixes.
- New characters use v2 with `intake.lot`, initially empty slots and a safe `lot47` anchor. A mark binds `witness`. Further rests can rebind any accessible font. A rest restores health, stamina and the owned capacity, resets ordinary foes under the district rules and opens character progression. The officer stays dead. Zero charges become two on pickup, then three once at a district font. Missed gear remains available.
- [Intake](../scripts/intake/intake.gd) persists completed transactions independently of binding. Keys, Mara, shutter, wash drain, discoveries, vial, cudgel, wages, defeat, pass, gate, deck and locker survive according to their own flags. City tide is independent of the drain. The passage follows the seated deck. Continue reconstructs a safe pose, completes a freed Mara's trip and places an unclaimed pass on the clear gallery floor. Neither a half-open gate nor a partial crossing is restored.

## Combat and art

[Edition selection](../scripts/player/trial_mode.gd) resolves production to zero-based index 3. The two C labels in review are ambiguous without their durations. At 60 Hz the promoted roll measured 22 movement ticks, 102.58 px unobstructed, 24 stamina and 17 protected ticks. Control returns on tick 23. Skipping Stone costs 17 with 14 protected ticks. The attack buffer is 140 ms. Neutral braking, short reach, roll contacts, all 15 forms and the Amber Vial transaction on tick 42 of 78 remain in the move set.

[Footing](../scripts/demo/footing.gd) separates locomotion from weapon sweeps. Contact alone is harmless. A roll can pass one eligible foe with a supported landing, and no extra immunity. A live hit or blocked landing can deny the crossing. Planted heavies hold ground until broken. See the [opponent rules, F7 and two victories](WATCHMAN.md), [Lot 47 poses, wood inputs and equipment](LOT_47.md) and [environment construction](INTAKE_ART.md). The staged check allowed a 22-damage counter and the overhead a 36-damage heavy. A mistimed roll at the gate took 15 damage on tick 18.

Ten new layered masters cover three player reels, the cudgel icon, officer and five environmental or character sheets. The 13 prior revised masters remain available. Lua builds original masks, animation tracks, joint links, repeated pixel clusters, shading and registration. Materials, silhouettes, offsets and key poses were authored for these actors. Some motion is shared, including the prior rig and Mara's reflected travel cycle. Lighting uses painted masks. Do further art edits in the masters and use their saved-source exporters. The production rig loads only the three Intake pages and the revised opponent set. The review directory is optional.

## Sound and listening notes

The [music director](../scripts/audio/orchestra.gd) crosses between existing cell, drain and deep beds by floor and gallery position. The drain has more reflected sound. The score fades out after the fight. The upper locks, wet steps, key withdrawal, shutter, swallow, warning, impact, drop, return and winch follow events. A distant cue is quieter and bounded on the stereo stage. The count, double lock, pressure, light and knocks also have visual cues. [Foley](../scripts/audio/foley.gd) and the Intake cue table reuse the private library. Pitched drops, ring and bell stand in for the basin, wood for knocks and tally, mace and Sentinel recordings for the officer, gear and a low crash for the weight. No new recordings or service calls.

I listened to stereo excerpts from the rendered run. The lock clicks have a sharp edge, the mark has a clear high water note and the fight is much louder than the retreating chain. The answering knocks sit low. No samples hit either PCM rail. Check the separation of far iron and nearby feet in headphones. On laptop speakers at a comfortable level, listen for the lower answering pair and the start of the overhead after a close hit. Hardware playback, personal volume preferences and controller feel still need human review.

## Verification and capture

**1,641 passing checks, zero final failures, zero skipped assertions** in the counted configurations. The 4D.1 reference was 1,200. These totals count comparable suite invocations, including individual route and save scenarios. The same replay at another speed, capture passes and duplicate reruns do not inflate the count. The 1440p display case was outside this 1080p screen. No physical Xbox controller was present.

| Suite | Passed | Scope |
|---|---:|---|
| 19 existing headless suites | 585 | Prototype through audio, including an additional v1 rejection assertion |
| GL layouts, audio mixer, comparison | 86 | 56 + 7 + 23 |
| Clock, trial edges, poses, Watch and four comparison fights | 530 | 28 + 50 + 25 + 183 + 4 × 61 |
| [Route](../tests/intake_route.gd) | 109 | 29 full, 25 leave Mara, 27 rescue late, 26 skip font, 2 staged gate |
| [Rules](../tests/intake_rules.gd) | 41 | F6, actions, lab visits, prompts, water and optional rewards |
| [Disk slots](../tests/intake_slots.gd) | 84 | Six process launches, including missing and broken primary, archive rotation and rejected writes |
| [Lot 47](../tests/lot_47.gd), [art](../tests/intake_art.gd), [footing](../tests/footing.gd) | 206 | 81 + 25 + 100 including two GL guide checks |

Use the Godot console sibling of the executable above with `--headless --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/intake_route.gd -- --trial --intake`. Append one of `--alone`, `--late`, `--skip` or `--blocked` for alternatives. For slots substitute `intake_slots.gd` and append `--batch=NUMBER --step=N` with a fresh numeric batch and steps 0 through 5 in order, each in its own process. Never point the fixture at personal data.

The normal route uses simulated inputs from title through the district and back. The 30/60/120 fixed render runs have the same input and state trace prefixes `a77720ac` and `155fdc0f`. The muted effects-off run matched. The final GL movie recorded 520 audio events. Staged tests place actors to isolate crossings, boss phases, save boundaries and failures. Both bosses fell in their own arenas. These are separate encounters. During development the officer's tag ranges and timing fixture failed, then passed after repair and re-export. The earlier native Watch crash did not recur. Machine completion times of roughly one to two minutes include scripted waits and skip most reading. The 10–15 minute exploration target needs a first-time player.

The ignored [review room](../reviews/held_sea/4d2/index.html) contains 640 × 360 stills and three Godot Movie Maker recordings at 30 FPS with 48 kHz stereo. Normal and late use continuous traversal. The closed-gate clip is staged. The normal film briefly hides actors and HUD for a structure check. The [gallery builder](../tools/godot/intake_gallery.py) extracts the MJPEG frames and PCM tracks locally. The player can drop display frames on slow storage. Use the original AVI or step frame by frame. Auxiliary folders include development probes and earlier alignment studies. Use the top-level gallery for the final route.

### Laptop measurements

[Profiler](../tools/godot/intake_profile.gd), Intel Graphics GL Compatibility, VSync disabled, 60 FPS cap, dummy audio, trial saves, real-time samples. Values are average FPS / first frame in ms. Title includes scene construction, atlas warmup and first draw after engine startup. The remaining rows measure staged gameplay in that process. Short samples can exceed the cap by a fraction. Movie timing is excluded.

| Window | 640 × 360 | 1280 × 720 |
|---|---:|---:|
| Title, 45 frames | 41.9 / 365.51 | 36.8 / 511.91 |
| New Game | 59.8 / 23.74 | 59.6 / 36.61 |
| First roll | 58.8 / 26.18 | 61.0 / 25.05 |
| Mark | 60.4 / 14.21 | 60.1 / 12.81 |
| Fight | 59.8 / 17.68 | 59.9 / 16.78 |
| Death and return | 60.1 / 21.44 | 58.5 / 27.44 |
| Nave, first / second visit | 58.8 / 28.84 · 59.7 / 25.12 | 40.5 / 35.95 · 46.9 / 32.51 |
| Intake, first / second return | 60.5 / 19.36 · 59.7 / 16.85 | 60.2 / 23.15 · 52.4 / 28.83 |

Static memory peaked at 154.6 MiB in both runs. Reported texture memory was about 135 MiB in prison and 155 MiB in the Nave. These counters overlap with driver allocations and should be read separately. Combat p95 intervals were 28.06 / 27.97 ms. The 2× Nave fell below the earlier 47.5–59.7 FPS range. The 109 ms earlier room draw and the cold title measurement cover different work. No sampled gameplay frame exceeded 38 ms. Startup and 2× district pacing remain the next performance investigations.

## Proposed next wing · paper only

From the east landing choose the upper Weigh Yard or the lower Bell Cistern. Both routes eventually meet at a freight lift. These paths, enemies and story beats are proposals. None is active in the opening.

- **Weigh Yard.** A gate guard props his shield against the capstan as he winds it. He blocks the lane, then commits to a forward shove. Bait it and take his back while he turns.
- **Bell Cistern.** A naturally returned worker rakes a drain between threats. His hands slide apart before he hooks back. Step inside the pull or let him pass and resume his work.
- **Freight lift.** The tally clerk keeps scratching after the ledger closes. An unseen force raises his wrist first. Ignore the false twitch and read the torso for the release. This foreshadows Severin without revealing him.
