# The Held Sea · World and sound review

> **4D.3** · The [Second Count](SECOND_COUNT.md) adds an upper and lower approach inside the prison. A duplicate entry and a different print establish the discrepancy. Keep Edrin's death, the identity below and the last reply open. No travel below the freight shaft yet. New recordings are pending under the [audio plan](AUDIO_PIPELINE.md).

> **4D.2** · [The Ninth Intake](PRISON_OPENING.md) precedes the eight-room district for new characters. The bridge opens a service door just west of the Nave font. Existing v1 characters keep their district route. The following records the earlier world pass.

This pass replaces the old runtime scenery in the eight Pilgrimage rooms. The old vaults and the prototype remain available as a fallback. The original combat state machines, actor scale, terrain shapes, room exits, ladder dimensions, gates, tide rules and v1 personal save paths still drive play. The new V grip is optional.

## Local review

Open `reviews/held_sea/index.html` on the authorized workstation. Drag the comparison divider, select a location and use the five video tabs. The listening room can switch takes, sequence a filter, compare the Wanderer’s voices or seek to both boss sections. The accompanying `audio_inventory.csv` contains every event, title, bus, model, file path, requested duration, take, loop intent and SHA-256. These files and the media are excluded from Git. [Audio production and recovery](AUDIO_PIPELINE.md) explains how to restore them.

In the following commands, keep `-- --trial` as the last arguments for disposable play. Window focus controls which review instance can be heard.

```powershell
$exe = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
& $exe --path . -- --trial
& $exe --path . --scene res://scenes/tests/audio_studio.tscn -- --trial
& $exe --path . --scene res://scenes/tests/environment_studio.tscn -- --trial
```

| Environment Studio | Action |
|---|---|
| 1–8 or Page Up/Down | Visit Nave, Market, Loft, Cell, Sump, Court, Kiln and Weir in that order |
| A/D, Space | Walk and jump through the real terrain |
| Z, G, H | Cycle nine weather profiles, reverse wind, toggle tide |
| C then [ or ] | Select and change rain, wind, fog, water speed, illumination or particle density |
| B, P, L | Compare effects, parallax or reduced lightning |
| M, O | Mute music or isolate the ambience bus |
| Tab, Esc | Hide the overlay or close the studio |

In Wax Market, walk west from the default preview position. Cross the open strip and step beneath the next low canopy. Roof filtering and quieter rain follow the same shelter boundaries as the drops. In Countercourt, hold V by the hanging grip at x 711, pump with A/D and release V or jump. There is safe ground beneath it. In gameplay open Settings and use Q or a shoulder button for additional mix and quality controls.

## Art and simulation

The [Aseprite Lua workshop](../tools/aseprite/world/held_sea.lua) authored original editable pixel art. Each composition uses separate paint layers. The retained masters, including the individual environment facades, live under `art_source/environment`. Use the [world re-export script](../tools/export_world.ps1) to publish edits. It calls the original guarded exporter and imports using the Godot console. The Lua workshop refuses existing master paths and is for new source construction only. The mill and water atlases are sampled by region and time. Atlas cells are not separate Aseprite timeline frames.

| Region | Landmarks and behavior |
|---|---|
| Hollow Nave | A sixteen-part glass rose, aisle arches, winged saints, banners, broken benches, incense, torch and candlelight frame the font. |
| Wax Market | Guild houses, three types of stall, wares, hanging signs, cart wheels, wet stone and open strips between roofs. Weather changes gradually. |
| Rope Loft | Bronze bells, ropes, cogs, shafts and scaffold braces. The existing animated torch scene is mounted on six timber posts. |
| Saintless Cell | Inscriptions, roots, old irons, fragments, fractured stone figures and isolated drops. |
| Sump Stairs | Stepped aqueduct, grilles, pipe mouths, underwater lights, falling streams and tide-linked reflections. Water depth changes presentation only. |
| Countercourt | Old orchard, shifting canopy, plants, fountains, moss, wildlife and the optional swing. |
| Kiln Chapel | Votive crucibles, animated hot air, wax, execution blades, moving metal and brighter phase-two light and ash. |
| Mirror Weir | Submerged arches, bare limbs, reflection, spectral movement, ripples and the existing drainable strip. The Antler’s charges and phase change disturb the water. |

[Region](../scripts/world/region.gd) positions two distant planes from the same camera transform used by the world. The facade, stone and scaffold atlas, interactive props, near silhouettes and atmosphere have separate draw orders. Wind deforms only selected texture regions in a nearest-sampled [shader](../scripts/world/breath.gdshader). Screen-space [water](../scripts/world/tide.gdshader) uses a bounded reflection and surface displacement. The rain pool is capped at 158 drops, transient waves at 18, falling debris at five and wildlife at four per room. The original terrain sweep and damage logic remain authoritative. The shared mixer follows the room. Off-camera regional lights are culled. Two connected destinations can be warmed by [Approach](../scripts/world/approach.gd) with one outstanding resource request.

## Original score

| No. | Internal title | Use | Requested |
|---:|---|---|---:|
| 01 | The Sea Above | Title | 2m 00s |
| 02 | Sanctuary of the Forgotten | Hollow Nave | 2m 00s |
| 03 | The Last Merchant | Wax Market | 2m 00s |
| 04 | Among the Broken Bells | Rope Loft | 2m 00s |
| 05 | The Unremembered | Saintless Cell | 1m 32s |
| 06 | Beneath the Faithful | Sump Stairs | 2m 00s |
| 07 | The Silent Procession | Countercourt | 2m 00s |
| 08 | The Burning Sacrament | Kiln Chapel | 1m 36s |
| 09 | What Sleeps Below | Mirror Weir | 2m 00s |
| 10 | The Executioner's Liturgy | Pell | 3m 18s |
| 11 | A Crown Beneath the Water | Antler Below | 3m 18s |
| 12 | Ashen Rest | Font | 0m 06s |
| 13 | The Hidden Aperture | Secret | 0m 06s |
| 14 | Gold in the Flood | Relic | 0m 06s |
| 15 | The Rose Opens | Passive | 0m 06s |
| 16 | Another Vigil | Level | 0m 06s |
| 17 | An Unanswered Bell | Death | 0m 09s |
| 18 | Threshold of Judgment | Alternate boss intro | 0m 06s |
| 19 | The Broken Seal | Victory | 0m 12s |
| 20 | Beyond the Arch | New region | 0m 06s |
| 21 | The Sea Remembers | Completion | 0m 18s |

## Measurements

Windows, Intel integrated graphics, Godot 4.8 Stable, OpenGL Compatibility, 640 × 360. [Profile](../tools/godot/held_sea_profile.gd) cycles populated rooms, triggers attacks and forces storm weather in the market. Each visit includes 13 warm-up frames and 192 measured frames. Enter measures the synchronous room change. First includes the first completed render from entry. Max is the slowest warm frame. Static peak is cumulative and textures use the highest sample in the visit. The second Market visit jumps directly from the Weir to measure an unprepared destination. Wall time varies with OS scheduling and other activity.

### Uncapped, VSync disabled

| Location | FPS | Enter ms | First ms | Median ms | p95 ms | Max ms | Static peak MiB | Textures MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Hollow Nave | 150.75 | 0.94 | 9.11 | 6.36 | 8.24 | 12.50 | 138.21 | 128.05 |
| Wax Market · storm | 125.76 | 2.87 | 22.24 | 7.64 | 10.90 | 16.25 | 141.61 | 133.09 |
| Rope Loft | 109.62 | 3.59 | 23.41 | 9.08 | 10.49 | 13.10 | 141.99 | 133.09 |
| Saintless Cell | 87.85 | 12.26 | 36.44 | 10.93 | 16.21 | 19.34 | 142.18 | 129.37 |
| Sump Stairs | 92.79 | 35.01 | 77.53 | 9.82 | 17.06 | 25.02 | 143.78 | 127.75 |
| Countercourt | 116.84 | 18.89 | 41.90 | 8.60 | 10.02 | 11.45 | 148.27 | 130.31 |
| Kiln Chapel | 149.64 | 12.32 | 35.31 | 6.65 | 7.62 | 9.54 | 150.80 | 127.71 |
| Mirror Weir | 132.32 | 12.21 | 30.61 | 7.59 | 8.56 | 10.70 | 150.86 | 120.96 |
| Market · direct jump | 120.75 | 24.79 | 49.15 | 8.20 | 9.84 | 14.46 | 150.86 | 133.22 |

### 60 FPS cap, VSync disabled

| Location | FPS | Enter ms | First ms | Median ms | p95 ms | Max ms | Static peak MiB | Textures MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Hollow Nave | 60.13 | 1.29 | 17.99 | 16.57 | 18.29 | 24.96 | 138.21 | 128.05 |
| Wax Market · storm | 60.10 | 3.81 | 32.94 | 16.61 | 18.85 | 21.68 | 142.04 | 133.09 |
| Rope Loft | 60.26 | 3.73 | 37.34 | 16.60 | 18.24 | 20.82 | 142.24 | 133.09 |
| Saintless Cell | 60.09 | 12.37 | 36.86 | 16.61 | 19.51 | 21.38 | 142.53 | 129.37 |
| Sump Stairs | 60.18 | 22.28 | 44.95 | 16.66 | 18.68 | 23.82 | 144.29 | 127.75 |
| Countercourt | 59.38 | 13.80 | 33.03 | 16.69 | 19.64 | 22.84 | 148.94 | 130.31 |
| Kiln Chapel | 60.17 | 21.14 | 63.52 | 16.58 | 20.02 | 21.91 | 151.55 | 127.71 |
| Mirror Weir | 55.24 | 13.17 | 32.24 | 18.17 | 22.83 | 29.74 | 151.84 | 120.96 |
| Market · direct jump | 60.32 | 47.61 | 99.43 | 16.49 | 19.74 | 23.20 | 151.84 | 133.22 |

Phase 4A reported 14.75 ms for the first Market frame and 5.80 ms warm median. The storm run measured 22.24 and 7.64 ms respectively. Peak static memory rose from 130.16 to 151.84 MiB and peak texture memory from 130.69 to 133.22 MiB. The prior worst capped frame was 24.29 ms. This run reached 29.74 ms in Mirror Weir and 55.24 FPS there. A cap is a target. It does not guarantee each frame arrives in 16.67 ms.


### Isolated 60 FPS repeat

After recording ended, a second capped run measured the same loop without concurrent review windows. All eight warm means were close to 60 FPS. Mirror Weir recovered to 60.17 FPS. The worst warm frame was 25.66 ms at Sump Stairs. Cold loads and individual slow frames are still noticeable. These are short measurements on this computer, with no claim of a locked frame rate. The three times from constructing Pilgrimage through its first completed draw were 296.16, 415.80 and 290.50 ms, excluding engine startup.

| Location | FPS | Enter ms | First ms | Median ms | p95 ms | Max ms | Static peak MiB | Textures MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Hollow Nave | 60.08 | 1.00 | 18.60 | 16.66 | 17.73 | 23.39 | 138.21 | 128.05 |
| Wax Market · storm | 60.13 | 3.03 | 30.73 | 16.64 | 17.82 | 22.76 | 142.04 | 133.09 |
| Rope Loft | 60.11 | 2.93 | 25.34 | 16.66 | 17.78 | 19.41 | 142.23 | 133.09 |
| Saintless Cell | 60.10 | 10.24 | 30.49 | 16.59 | 18.97 | 20.46 | 142.53 | 129.37 |
| Sump Stairs | 60.12 | 18.21 | 36.69 | 16.63 | 18.59 | 25.66 | 144.29 | 127.75 |
| Countercourt | 60.11 | 12.87 | 29.79 | 16.66 | 18.14 | 20.87 | 148.94 | 130.31 |
| Kiln Chapel | 60.09 | 12.28 | 33.57 | 16.62 | 19.54 | 22.18 | 151.58 | 127.71 |
| Mirror Weir | 60.17 | 13.06 | 31.81 | 16.61 | 17.98 | 19.63 | 151.84 | 120.96 |
| Market · direct jump | 60.13 | 21.46 | 42.11 | 16.63 | 17.76 | 23.86 | 151.84 | 133.22 |

Each cell below gives the resident enemy count at the end, maximum within 320 px, maximum engaged, frames over 16.67 ms out of 192, and final static memory in MiB. Engagement counts the fixed list of combat states in the profiler. At the cap, small changes in sleep and scheduling also count toward that threshold.

| Location | Uncapped | Capped | Isolated repeat |
|---|---|---|---|
| Hollow Nave | 3 / 2 / 1 / 0 / 136.73 | 3 / 2 / 1 / 85 / 136.96 | 3 / 2 / 1 / 92 / 136.96 |
| Wax Market · storm | 6 / 2 / 1 / 0 / 137.98 | 6 / 2 / 1 / 89 / 138.33 | 6 / 2 / 1 / 89 / 138.33 |
| Rope Loft | 3 / 2 / 1 / 0 / 137.96 | 3 / 2 / 1 / 88 / 138.42 | 3 / 2 / 1 / 95 / 138.46 |
| Saintless Cell | 2 / 2 / 1 / 6 / 134.72 | 2 / 2 / 1 / 88 / 135.16 | 2 / 2 / 1 / 83 / 135.16 |
| Sump Stairs | 8 / 4 / 3 / 10 / 139.79 | 8 / 4 / 3 / 94 / 140.50 | 8 / 4 / 3 / 90 / 140.50 |
| Countercourt | 4 / 2 / 2 / 0 / 139.57 | 4 / 2 / 2 / 97 / 140.46 | 4 / 2 / 2 / 95 / 140.46 |
| Kiln Chapel | 1 / 1 / 0 / 0 / 138.92 | 1 / 1 / 1 / 93 / 139.83 | 1 / 1 / 1 / 92 / 139.90 |
| Mirror Weir | 1 / 1 / 1 / 0 / 139.11 | 1 / 1 / 1 / 125 / 140.35 | 1 / 1 / 1 / 91 / 140.38 |
| Market · direct jump | 6 / 3 / 2 / 0 / 141.10 | 5 / 3 / 2 / 88 / 142.48 | 5 / 3 / 2 / 91 / 142.58 |
### Final build on Intel Graphics

This fourth run includes the corrected hit routing and mixer teardown. First draw took 288.02 ms. After warm-up the lowest room average was 60.07 FPS, the worst single frame took 22.83 ms and the final direct jump to the Market took 40.69 ms to first draw. The maximum static and texture figures were 152.00 and 133.22 MiB.

| Location | FPS | Enter ms | First ms | Median ms | p95 ms | Max ms | Static peak MiB | Textures MiB | Actors / near / engaged | Frames > 16.67 ms | Static used MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|
| Hollow Nave | 60.08 | 0.97 | 18.29 | 16.66 | 17.88 | 22.74 | 138.25 | 128.05 | 3 / 2 / 1 | 90 | 137.00 |
| Wax Market · storm | 60.10 | 2.64 | 27.98 | 16.63 | 17.63 | 19.35 | 142.08 | 133.09 | 6 / 2 / 1 | 87 | 138.37 |
| Rope Loft | 60.08 | 2.53 | 23.33 | 16.62 | 17.70 | 19.07 | 142.27 | 133.09 | 3 / 2 / 1 | 88 | 138.56 |
| Saintless Cell | 60.07 | 9.29 | 27.50 | 16.65 | 19.01 | 20.85 | 142.63 | 129.37 | 2 / 2 / 1 | 89 | 135.41 |
| Sump Stairs | 60.08 | 17.74 | 35.92 | 16.65 | 18.48 | 22.83 | 144.57 | 127.75 | 8 / 4 / 3 | 91 | 140.66 |
| Countercourt | 60.08 | 13.95 | 31.38 | 16.60 | 17.51 | 19.46 | 149.10 | 130.31 | 4 / 2 / 2 | 85 | 140.69 |
| Kiln Chapel | 60.07 | 10.34 | 29.61 | 16.61 | 19.23 | 20.62 | 151.75 | 127.71 | 1 / 1 / 1 | 84 | 140.06 |
| Mirror Weir | 60.07 | 10.52 | 26.95 | 16.63 | 17.96 | 19.36 | 152.00 | 120.96 | 1 / 1 / 1 | 91 | 140.55 |
| Market · direct jump | 60.09 | 20.15 | 40.69 | 16.64 | 17.58 | 20.42 | 152.00 | 133.22 | 5 / 3 / 2 | 86 | 142.74 |

## Validation and reproduction

All 499 prior headless checks, 38 integration checks and 47 world and audio checks passed. The added cases cover 334 decodes, missing resources, contact materials, invulnerability, an arrow consumed on one sweep, planted feet, the 700 ms Amber Vial event and cancellation, roof transitions, the storm accessibility option, changing tide, bounded ripples, the grip, settings, both boss scores, repeated room changes and eight studio visits. The 56 graphical checks include mouse and layout at 1280 × 720, 1920 × 1080 and desktop fullscreen. Seven real-time mixer checks sampled stereo movement, distance, mute, both loop boundaries, the phase switch and the ambient wrap. The layout capture used the existing suite with its output redirected to a private folder. All save and preference paths were isolated. Input was simulated.

Use the Windows console from the checkout. The headless suites require the authorized audio archive restored locally. The game may also be tested without it. The audio mixer test needs real time with the Dummy audio driver. Run each graphical profile separately from other previews.

```powershell
$console = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
$review = Join-Path (Get-Location) '.godot\audio-review'
New-Item -Path $review -ItemType Directory -Force | Out-Null
& $console --path . --headless --import
$suites = 'integration torch_art district duel progress journey culvert weir precision amber watch motion hero_studio commitment cadence lanes vesper audio soundscape' -split ' '
foreach ($name in $suites) {
  & $console --path . --headless --fixed-fps 60 --script "res://tests/$name.gd" -- --trial
  if ($LASTEXITCODE) { throw "Review $name before continuing" }
}
& $console --path . --audio-driver Dummy --max-fps 60 --script res://tests/mix_output.gd -- --trial
& $console --path . --disable-vsync --max-fps 60 --script res://tools/godot/held_sea_profile.gd -- --trial
& $console --path . --disable-vsync --fixed-fps 60 --script res://tools/godot/held_sea_capture.gd -- --trial
```

The original before captures and four studio screenshots remain in `.godot/audio-review` as local inputs to the gallery builder and in `reviews/held_sea` as published copies. Retain those copies when clearing caches. The current scene produces only the new art. The pre-overhaul backup provides the original scene. To refresh the films and gallery on this machine, with the original captures in the input folder, use the following commands.

```powershell
$py = "$env:LOCALAPPDATA\Programs\Python\Python314\python.exe"
foreach ($name in 'passage','combat','roster','pell','antler') {
  & $console --path . --disable-vsync --fixed-fps 30 --write-movie "$review\$name.avi" --script res://tools/godot/held_sea_reels.gd -- --trial $name
  if ($LASTEXITCODE) { throw "Review $name before encoding" }
  powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\transcode_review.ps1 -Name $name
}
& $py -I -B .\tools\audio\check_reel.py passage combat roster pell antler
& $py -I -B .\tools\audio\gallery.py
```

## Listening and viewing notes

[Movie Maker fixture](../tools/godot/held_sea_reels.gd) uses the game, actual animation and physics, simulated actions, staged encounter positions and controlled damage. The trial encounters deliberately cross half health at about nine seconds. The game selects its own music. Source capture is 640 × 360 MJPEG with 48 kHz stereo PCM at 30 frames per second. The Windows [Media Foundation encoder](../tools/transcode_review.ps1) produced H.264 with AAC. The [signal check](../tools/audio/check_reel.py) measured the source mix before AAC encoding. Every video frame has exactly 1,600 corresponding stereo sample pairs. Zero source samples reached full scale. Peak and RMS below are in dBFS. This measures sample amplitude, distinct from true peak or perceived loudness.

| File in private gallery | What to look and listen for | Frames | Seconds | Peak | RMS |
|---|---|---:|---:|---:|---:|
| passage.mp4 | Open storm, canopy, wet stone, wood, grass, dirt, jump, shallow and deep splashes, tide bell | 553 | 18.43 | −11.38 | −33.04 |
| combat.mp4 | Blade crossing into contact, armored hits, injury, vial, death and return | 263 | 8.77 | −10.21 | −34.79 |
| roster.mp4 | Eight opponents. The fixture checks that all eight warning, injury and death groups fire | 1,046 | 34.87 | −16.21 | −37.74 |
| pell.mp4 | Shears, wax, phase change, chapel light, victory | 621 | 20.70 | −13.62 | −29.33 |
| antler.mp4 | Root and water attacks, phase change, second score section, victory | 621 | 20.70 | −12.78 | −30.05 |

Before and after images are paired at the same scene coordinates. The gallery tests exercised the comparison, track filtering, sequence of all 334 recordings, 26 Wanderer vocal takes and the 102-second phase jump with a simulated DOM. Individual browser policies and speaker routing can differ. Use the gallery’s **Compare Wanderer voices** to hear all 26 in succession. Pause the audio control to hold a take, or end the sequence with its button. The studio processes these sources through the game mixer.

The encoded audio and video track lengths differed by 0.68 ms in Passage, 3.35 ms in Combat, 15.35 ms in Roster and 16.65 ms in both boss files. All were within one video frame. The 26 vocal takes were also auditioned together as mono previews. Their pitch and tone vary, especially across exertion, labored breathing and relief. Recheck character consistency at normal game gain. Samples of combat, shelter and both boss transitions contained audible environmental and action layers. A final mix review on the intended playback system remains open.

## Completion checklist and next pass

| Stage | Delivered | Remaining review |
|---|---|---|
| 1 · Recovery and access | External recovery snapshot, protected credential, cost ledger, cache, validated local masters | Retain a private backup. Reconcile actual music billing in the provider dashboard if needed. No further requests under this pass. |
| 2 · Market | Regional art, weather cycle, roof mask, runoff, storms, shelter acoustics, material steps, music and combat | Check visibility during attacks at both ends of each awning. |
| 3 · Other rooms | Seven additional environments, stages, programmable weather, live lighting, water, foliage, small wildlife, optional swing | Add more unique sculptures, gargoyles, broken approaches and individual prop animations. Some architectural and plant shapes repeat. Water, occlusion, vegetation and light use bounded 2D approximations and authored spans. |
| 4 · Hero and interactions | 15 form mappings, armor and weapon layers, material impacts, healing, inventory, movement and world cues | Listen to layered hits and the vocal sequence. Lesser interactions share material recordings. Some physical details, including parts of the healing sequence, are combined in one take. |
| 5 · Adversaries | Individual idle, warning, pain and death variations for ten opponents, state and weapon layers, two boss reactions | Several states reuse a voice family or gear sound. The mix intentionally suppresses some simultaneous calls. Audition in groups and assess how clearly the attacks telegraph. |
| 6 · Score | 11 extended pieces, ten short cues, region memory, two connected phase scores and separate alternate intro cue | The regular boss encounters use their own introductions. Check tonal joins, rhythm, wordlessness and exact motif by ear. Playback tests prove cue selection and repeat boundaries only. |
| 7 · Integration | Local review tools, presets, 647 checks, captures and performance runs | Reduce first-frame hitches before seeking visual or audio sign-off. Test on physical Xbox hardware, a 1440p display and in a packaged build. No independent commercial or listening approval is implied. |

For the next editing session, start with the existing local masters and studio scenes. A full restore is unnecessary while the private library is available. To improve a slow visit, reproduce its entry and compare the synchronous and first-frame columns before changing the prefetch limit. To revise a prop, open its layer, save and use the world exporter. The score and all effects can be reviewed offline.
