# Weigh Yard · Rusk, the Weighmaster

Implemented for 4D.3 in the original 2D game. The [director](../scripts/count/second.gd) owns introduction, control handoff, score, durable facts and reward. The [actor](../scripts/count/rusk.gd) owns the committed moves, posture and single projectile. [Weighing](../scripts/count/weighing.gd) contains the selector and timings. [Scales](../scripts/count/scales.gd) maintains both beds and a single fall channel. [Presentation](../scripts/count/rusk_art.gd) draws the saved art from those same positions. The [shared footing rules](../scripts/demo/footing.gd) reserve the passage without changing collision layers.

## Try the fight

From the project root in PowerShell, start in the disposable arena.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
& $godot --path . -- --trial --intake --count=yard --seed=47
```

Use `--count=retry` in place of `--count=yard` for the short entry. Add `--reinforce` for the isolated whistle experiment or `--classic-sip` for comparison. F7 shows the current choice, warning and recovery ticks, aim lock, cooldowns, most recent rejections, gap after body separation, clearance, bed and pin state. An explicitly forced drill can have an empty rejection list.

Roll toward the opening cast, step back onto the raised west tooth and let the endpoint stop tracking. Roll away. Stay outside the shadow until impact. Come in for a cudgel swing or drink first. At close quarters wait for a clear strip beneath his boots before rolling into him. The other route is to meet him near center, draw drives onto stone, punish and reset the distance.

## Art register

| Family | Editable source | Export and use |
|---|---|---|
| New living officer | [rusk.aseprite](../art_source/characters/enemies/count/rusk.aseprite) | [Full sheet](../assets/characters/enemies/count/rusk.png), [tags](../assets/characters/enemies/count/rusk.json), [packed page](../assets/characters/enemies/count/rusk.page.png), [markers](../assets/characters/enemies/count/rusk.points.json) in the yard introduction, fight, fall and return |
| New machinery and effects | [scales.aseprite](../art_source/environment/count/scales.aseprite) | [Sheet](../assets/environment/count/scales.png) and [metadata](../assets/environment/count/scales.json) for both beds, teeth, chains, drum, weight, cast, aim, glint, shadow, chips, hook and dust |
| Retained guard | [Watchman](../art_source/characters/enemies/watch_trial/watchman.aseprite) | [Relief](../scripts/count/relief.gd) reuses the existing patrol animation and its contacts. No second painted officer or second loot source |

Aseprite 1.3.18.7-x64. The [actor source recipe](../tools/aseprite/count/rusk.lua) contains original pixel clusters for the face, eye, glove, boot, shoulder cap, ledger, sash, cleats, embossed scale, belt and scrollwork. The four attack tracks use individually keyed hip, shoulder, elbow, hand, shield lip, angle, cloth, heel and ankle positions. The script draws the tapered sleeves, boots, pleats, worn edges and fittings in those poses on the native grid. Other actions combine hand-set holds, keys and interpolated offsets. The [mechanism recipe](../tools/aseprite/count/scales.lua) assembles the teeth, drum, links, bevels, highlights and debris. Both use the existing [swatches](../tools/aseprite/hero/palette.lua). The working flange reuses the bolted sill strip across the width of the bed. Its front lip passes over the shield while the weight body stays behind Rusk's head.

The 224 × 176 officer has a foot pivot at (108,136), about 84 visible pixels in guard against Lot 47's 56. Fourteen visible groups and ten hidden single-pixel guides carry 265 frames across 22 tags. There are 253 distinct composites. Each 83 ms source cel is retimed by its action segment on the physics clock. The [survey](../tools/aseprite/count/survey_rusk.lua) reads Heart, Crown, Hilt, Tip, Knuckle, Hook, Front sole, Rear sole, Tooth and Chalk from the reopened master. A red Tip activates melee only in authored strike rows. Gameplay loads a 2048 × 978 packed page, roughly 7.64 MiB RGBA, and the 1024 × 384 mechanism sheet. Its 32 cels, 11 tags and five layers use the bottom center of a 128 × 96 cell. Both runtime PNG imports are lossless, mipmaps off, with nearest filtering on the painter.

Run the following for a check without publishing.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_rusk.ps1 -Verify
```

The [publisher](../tools/export_rusk.ps1) without `-Verify` calls [export_art.ps1](../tools/export_art.ps1) on the saved masters. Reimport after publication. Keep generators separate. They reject existing destinations. In this pass the staged re-export matched both visible PNGs, both JSON files, packed page and marker file byte for byte. Both source hashes stayed fixed. The initial offline mechanism draft exposed an off-canvas pulley tooth. The generator now fits the full turning wheel. Native inspection also led to a clearer head silhouette on collapse, the foreground weight sill and a separate contact point for the planted struggle.

## Combat timing

All timings below are 60 Hz physics ticks. A complete miss can be safer to punish than a hit. Durations below exclude subsequent neutral pacing. Contact can resolve only on a visible opponent region with a clear path through the level.

| Action | Horizontal band, maximum rise | Warning, lock | Commitment | Recovery miss / hit | Cooldown | Damage before defense |
|---|---|---|---|---|---:|---:|
| Check | 0–73, 62 | 29, 14 | 13 with up to 16.8 px of foot drive | 39 / 26 | 101 | 15 |
| Drive | 76–357, 65 | 49, 19 | 30, capped at 17 px per tick, fixed destination | 76 / 62 | 151 | 26 |
| Hoist | 0–71, 80 | 47, 19 | 16 lift, 51 suspended, 14 lower. Baton contact 11–38 while suspended | 54 / 42 | 194 | 19 |
| Brass | 144–620, 92 | 19, 8 | 12 casting ticks plus independent straight flight at 792 px/s | 57 / 52 selected at end of cast, waits for flight | 174 | 17 |
| Relief trial | 36–425, 42 | 82, interruptible until the hoist | Lift clear of the lane, open the gate if still visible | Wait for the officer and lower | Once | None from caller |

The opener is the same projectile with a longer tell. At a stationary start control precedes the warning by 18 ticks (300 ms), lock occurs at 34 (567 ms), release at 54 (900 ms), contact at 81 (1,350 ms) and the quiet recovery ends at 147 (2,450 ms). The 1,050 ms from tell to impact is 150 ms longer than the proposed upper end. This protects a running approach, which reduced measured contact to tick 64. A stationary player lost 17 HP. A roll requested at 68 avoided it with ordinary protection and Skipping Stone. A held sprint plus roll at 61 also cleared. Input at 86 was late. In the forced empty-stamina drill the warning waited until tick 74, the first legal dodge. Opening readiness is the only special stamina check. It cannot unlock a free action.

Rusk starts at 319 HP with 8.6 posture. Hits before a release can break a commitment. An active swing, recovery, rise or descent defers a break. He never needs to reach the second phase to die. After any promised opening, 55% HP or less brings one 78-tick brake pull and arms the east bed. The roll costs 24 stamina with 0.27 s of normal protection under the starting build. The slide requires a clear supported exit, the same 102.58 px budget and the raised window through suspended tick 33. Crossing reserves both flanks during the two-tick tuck. Motion stays within low ticks 3–18. The 23 px body, visible rig and world sweep stay active. Both directions cleared, as did the tight corner, the outer start and final window. Worst sampled vertical margin during overlap was 18.1 px. A one-frame directional tap before the roll added about 0.41 px to some whole-drill displacements. Early, late and obstructed cases remained on the approach side.

Beds span 72 px around 146 and 494 on the continuous floor at 300. One live downstroke within four pixels of the floor can latch. A second click at 6 ticks, chain drop at 24 and impact at 54 give 900 ms of warning. The swept 40 px body and 72 px lower sill together deal at most one 22-point hit. No resting damage. The 121-tick pin is followed by 45 ticks pulling free. The bed needs 365 ticks to rearm. A staged drink 19 ticks into pin transacted at 61 and finished at 97, with 24 ticks left. The short cudgel hit both exposed sides. A neutral heavy landed 48 ticks into the 76-tick miss. A retreating check counter hit at 35 of 39. A heavy started out of reach missed and retained recovery.

A locked aim never steers. Reject wrong distance, rise, facing, cover, phase, cooldown, repeat, other live threat, missing runway, unsafe corner or hidden gate before scoring with the seeded generator. Recent pressure, retreat and two-back repetition change the weights. After repeated short-range exchanges he can give ground for up to 39 ticks. A wall-bound player can still produce an alternating throw and hoist until they move. Initial testing exposed pacing at a dead distance near the wall. The corrected approach closes after a throw and backs away after a lift. In the fixed pressure replay, seed 3 chose drive at 19 (3.40 against throw 1.60), then hoist at 178 (2.80 against check 2.58). Drive and throw were out of band and whistle unavailable. Seed 4 chose check second. See the private policies.json for all 15 samples and rejections.

An observed bottle rising on drink tick 15 can bias an ordinary throw at 23. No input, queued action or vial inventory query. The choice can decline even in range, with a 600-tick cooldown after committing. Seed 3 yielded a fresh cancel at 35, cast at 42 and clean evade with both charges. Seed 4 let the drink finish. The initial behind-the-back drill caught a delayed reaction on a later bottle frame. Only the transition to the first visible cel can now qualify. Hidden, occluded, already committed, cooling and behind cases passed. A later ordinary attack remains legal.

Keep the optional call in the trial. One hit can cut the whistle. Otherwise the officer enters from the visible right gate while Rusk yields above the lane. This tests a second combatant without simultaneous attacks or a reward. It extends an already instructional duel and needs human pacing feedback before campaign use.

## Evidence and reruns

Read the local [film chapters](../reviews/held_sea/4d3/rusk/chapters.md). Review output is private and Git-ignored. Filmed victories used [simulated actions](../tests/rusk_driver.gd), no immunity, forced damage, phase change or safety override. Drills intentionally stage health, positions, moves, skills, obstacles and phase separately. A prior passive-run harness tried to read an actor after the death reload. It now records at death before cleanup. An earlier trial missed the plate by 1.4 px, confirming the edge check. The winning input returns to its center before lock.

| Run | Observed |
|---|---|
| [Yard](../reviews/held_sea/4d3/rusk/yard.avi) using [Rusk test](../tests/rusk.gd) | 6/6. Full introduction, 2 pins, first drop hit followed by a complete drink. 100 HP and 1 draught left |
| [Stone](../reviews/held_sea/4d3/rusk/stone.avi) | 5/5. Retry, drives drawn onto stone, no pins, 100 HP and both draughts left |
| [Drills](../tests/rusk_drills.gd) and [film](../reviews/held_sea/4d3/rusk/drills.avi) | 67/67 at 30 and 60 fixed render FPS, plus 20/20 matched samples at 120. Same contact at 81, 16 low ticks and 19.2 px corner clearance. The 60 pass preceded the final flange extension. The final 30 and 120 checks include that edge |
| [Rules](../tests/rusk_rules.gd) | 50/50 headless at 60. Fixed inputs for five behaviors across seeds 3, 4 and 47, six weapons, visible terrain obstruction, spent and rejected plates, break, death cleanup and counter timing |
| Passive defeat | Stationary and inward-roll-only scenarios both ended in death under ordinary rules, at 1,204 and 915 encounter ticks on the corner correction build |

```powershell
$console = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $console --headless --path . --fixed-fps 60 --script res://tests/rusk_drills.gd -- --trial --intake --count=retry
& $console --headless --path . --fixed-fps 60 --script res://tests/rusk_rules.gd -- --trial --intake --count=retry
& $console --headless --path . --fixed-fps 30 --script res://tests/rusk.gd -- --trial --intake --count=yard --heal --take=rehearsal
& $console --headless --path . --fixed-fps 30 --script res://tests/rusk.gd -- --trial --intake --count=retry --stone --take=bare_stone
```

Fixed-rate replay verifies simulation cadence. It does not measure sustained display speed. The inputs were synthesized. Physical controller feel, human reaction time and speaker balance remain playtest questions. At 1×, check the grip near the visor in yard_warning_throw.png, the low contrast of the glove against the near sill during yard_sip.png and the short turn in yard_turn.png. The clearer side-on full_drink.png isolates the vial. Listen to the second click against the music in the same latch sequence.