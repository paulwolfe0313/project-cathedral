# Veyr · city enemy studies

The threshold, Release Court, work gates, kennel lane and restricted ascent here are proposals. The existing Hollow Nave exit stays in the campaign. The roster has six families with four members each. The separate living sling mender beside the Mortar Bearer is scenery and has no enemy entry.

## Private review

Open [the local viewer](../reviews/held_sea/4d4/cast/index.html) or [the keyed lineup](../reviews/held_sea/4d4/cast/lineup.png). The viewer uses local images and stereo files without network access. Select a subject by name and press Play. The six buttons at the top start with the rat, pike, archer, dog, bearer and clerk. The gallery includes all 24 proposed responses, a frame scrubber, actor sheet, master and mix links. The lineup shows the native silhouette at rest or in readiness and a 2× crop with a one-based cel number.

From the 2D project root, start directly with the Granary Rat.

```powershell
$bin = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe"
& "$bin\Godot_v4.8-stable_win64.exe" --path . res://scenes/tests/veyr_cast.tscn -- --trial --intake --study=17
```

The scene creates the existing SoldierArt model, SoundStage and its own presentation clock. It never loads a campaign session, player controller, encounter, inventory, save slot or settings writer. The 56 px figure enacts a fixed response. Jump, roll and contact spacing here are demonstration poses with no protection or collision logic.

| Controls | Result |
|---|---|
| Left / Right, Up / Down, 1–6 | Change member, change family or open a family |
| Space, N, Shift+N | Pause or step through the original Aseprite cels |
| W, R, T | Loop work only, replay from start or change speed between 1× and ¼× |
| C, F, B, G | Toggle reference, facing, neutral ground or silhouette |
| Z, V, M, Escape | Toggle a 2× view, captions, audio or exit |

The review film uses 30 fps gameplay-scale GL output. Its 120 frames per study are displayed against the original PCM clock. The first two chapters meet between frame 119 and frame 120. The last eight output frames close the audio session and are excluded. Audio starts on entry to a marked cel, while stepping is silent. With the quarter-speed option the sounds keep their pitch. The final recovery hold stops any long cues before the next take. For the original pacing use the normal-speed replay.

## Art and reuse

The [roster](../scripts/veyr_cast/roster.json) owns location, design, movement, visual cue, response and one-based cue markers. The [72 register rows](veyr/cast.json) use separate design, performance and mix evidence. Twenty-four actor masters in [the cast folder](../art_source/characters/enemies/veyr_cast/) supply 768 cels. Each has one work loop, one alert passage and one complete attack divided into four sections. This gives 24 distinct attack studies. A separate eight-cel mender loop brings animated cels to 776. The remaining master, courts.aseprite, holds eight static backgrounds. The project has 26 new masters in this set.

| Aseprite cels | Elapsed time | Tag | Action |
|---|---|---|---|
| 1–8 | 0–1.6 s | work | Task or animal behavior |
| 9–12 | 1.6–2 s | alert | Direction and recognition |
| 13–19 | 2–2.8 s | prepare | Gather, grip or pull |
| 20–21 | 2.8–2.934 s | commit | Release or drive |
| 22–25 | 2.934–3.2 s | strike | Crossing, impact or miss |
| 26–32 | 3.2–4 s | recover | Land or release the load |

The full performance cuts back to its opening mark after recovery. The W loop isolates continuous work. The archer’s aim and the falling rat are authored in the same 336 × 176 coordinate system as their landing surface. The hidden Pivots layer uses pale green for the foot datum, cream for working hand or muzzle root, coral for active tip, muted green for off-hand or tail, red for hip and steel for shoulder. These are studio guides. The near and far humanoid limbs use the shared Watch joints. Separate layers isolate the face, implement, livery, grip and effects. The silhouettes and poses use authored pixel patterns, timed offsets, limb bends, lever angles and successive material strokes. The workshop interpolates selected points between poses, draws tapered native-grid contours, builds the layers and tests each saved source. There is no rotated whole-body texture or active hitbox in this study.

| Material | Reuse |
|---|---|
| [people.lua](../tools/aseprite/veyr_cast/people.lua) | Watch boots, gloves, shoulder and knee construction. New faces, worker tags, sling, tools, tongs, bows, cart, arrow paths and guard equipment |
| [beasts.lua](../tools/aseprite/veyr_cast/beasts.lua) | Separate animal tracks for feet, reach, head, tail, extension and gather. Hand-authored muzzles, ears, leads, paws, sacks and crossing details |
| [ghosts.lua](../tools/aseprite/veyr_cast/ghosts.lua) | Displaced cuffs and face, caught hem, empty coat, cracked bell and a light-bound guard |
| [courts.lua](../tools/aseprite/veyr_cast/courts.lua) | Veyr ring, workcourt, carving and traces fragments, with local vaults, platforms, railings, floor, light and framing |
| [study.gd](../scripts/veyr_cast/study.gd) | Vesper UI, catalog playback, existing rig, staged response, source timing and single-study loading |

### Editing

Edit the saved sources. The Aseprite Lua [proof generator](../tools/aseprite/veyr_cast/build.lua) refuses to overwrite a source. Generate experiments in a fresh folder under the private review, then inspect manually. Never run it over edited sources. Export from saved masters with the normal project command. Use 8 columns for actors and the mender, 4 for courts.

```powershell
& .\tools\export_art.ps1 -Asset characters/enemies/veyr_cast/pikeman -Columns 8 -ExportOnly
$godot = "$bin\Godot_v4.8-stable_win64_console.exe"
$dest = Join-Path (Get-Location) 'reviews\held_sea\4d4\cast'
& $godot --headless --path . --import --log-file "$dest\import.log"
& .\tools\aseprite\veyr_cast\readback.ps1
& $godot --headless --path . --script res://tests/veyr_cast.gd --log-file "$dest\check.log" -- --trial --intake
```

For a private recapture after a revision, the following commands replace this cast gallery’s current evidence and register. Revisit hand-authored register notes before publishing a refreshed gallery locally.

```powershell
& $godot --path . --disable-vsync --fixed-fps 30 --resolution 640x360 --script res://tests/veyr_cast.gd --log-file "$dest\stills.log" -- --trial --intake
& $godot --path . --disable-vsync --fixed-fps 30 --resolution 640x360 --write-movie "$dest\cast.avi" --script res://tests/veyr_cast.gd --log-file "$dest\cast.log" -- --trial --intake --cast-film
& "$env:LOCALAPPDATA\Programs\Python\Python314\python.exe" -B .\tools\aseprite\veyr_cast\gallery.py
```

## Checks and judgment

* All 26 masters reopened in Aseprite. The generator checked layer names, hidden guide cels and tag ranges. Staged readback matched all 52 published PNG and JSON files by SHA-256. Lossless import and disabled mipmaps were checked. The GL test checked all 768 actor frames for a clear outer border.
* The final headless script passed 896 checks and the GL still script passed 1,827. The final 96-second recording passed 896 checks including exact voice counts. No errors or warnings appeared in these logs. The existing studio control checks use synthetic key events.
* The 115 PNGs include native, hold, strike and grayscale views for everyone, extra silhouette, close and UI views for six priority designs and the lineup. After review the upper gallery gained extra headroom at 2×, the lurcher moved off an obstructed launch and the right-hand crops moved to show the noses and rafter grip. The tiny rat and dark mastiff remain the toughest low-contrast reads. The clerk’s pen and cuffs are easier to pick out than the spectral face. The low ink line needs a visual check on the intended display.
* All 24 stereo excerpts contain signal with no samples at the 16-bit rails. They use 77 marked events drawn from 37 existing local IDs. [Measurements](../reviews/held_sea/4d4/cast/signals.json) include the exact cues. An early recording carried hall reverb between subjects. The final dry render has digital silence in all 24 lead-ins through 90 ms before the first marker. First crossings of −43 dBFS range from 27 ms before to 223 ms after the trigger. The clerk, brood mother and mastiff build above that threshold last. These crossings vary with the source envelope and movie frame sampling. Lantern Echo is the quietest at −46.34 dBFS RMS, Crown Halberdier the loudest at −29.45. These are adapted auditions. The pen scratch, muzzle sniffs, collar, chain and cloth need dedicated listening against the requested designs. The gallery offers individual WAV files. The future IDs run from grd_03 to dog_12 in the roster. A dedicated catalog entry, once reviewed and available locally, replaces its cue stack at the first marker. No remote generation is required for playback.
