# Lot 47 and the drop below the Ropewalk · 4D.3

[Watch the uncut native take](../reviews/held_sea/4d3/hero/ropewalk_mix.avi) · [Frame and contact log](../reviews/held_sea/4d3/hero/ropewalk_mix_movie.log) · [Outfits](../reviews/held_sea/4d3/hero/count.png) · [Robe](../reviews/held_sea/4d3/hero/cloth_2x.png)

The movie uses the existing campaign controller in an isolated trial. After one placement on the upper platform, simulated inputs drive the whole take. The prisoner carries the cudgel and two vial charges. He jumps, drops through the one-way floor, walks off the shelf, cancels a drink, spends both charges, climbs the two ladders, walks off the upper level at full health and returns to the bound Witness Font. No healing override or scene cut occurs between those actions. The private review links here work in this checkout only.

| Frame at 30 FPS | Watch for |
| ---: | --- |
| 73 | Ordinary jump, 82.49 px high |
| 119 | Down and jump to the shelf, 126 px |
| 183 | Shelf edge. From here walk left for a risky drop |
| 204, 220 | Airborne voice, hard landing. The 476 px drop takes 81 HP |
| 260, 281 | Bottle raised, then rolled away. Two charges and 19 HP remain |
| 301, 351 | Two deliberate drinks restore 19 → 65 → 100 HP |
| 402 | Climb from the pit to the upper floor |
| 647, 668, 690 | Broken rail, cry, terminal hit. The 602 px drop takes all 100 HP |
| 750 | Returned to the Font with no lingering fall voice |

## Review in the game

From the project root in PowerShell, run one entry at a time. The console build works for both drills. Use the windowed build by dropping the `_console` suffix.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --path . -- --trial --intake --count=fall
& $godot --path . -- --trial --intake --count=safe
```

The first entry stands near the high edge at x217, y218. The second starts one shelf lower at x217, y344. **The lower entry survives a westward fall at full health but still takes serious damage.** For a harmless route, move right to x300 and use Down plus Jump through each shelf in turn. Alternatively take the ladder at x344 and continue down near x337. Approaching the broken rail reveals a falling object, then a delayed impact. Move west into clear air for the long fall. Test reduced motion and camera shake separately in Settings.

## Controller rules

[Keeper](../scripts/player/keeper.gd) still owns inputs, resources, damage and collision. [Motion actor](../scripts/player/soldier/motion_actor.gd) selects the matching poses. [Descent](../scripts/player/descent.gd) records the last foot support and the vertical speed immediately before the collision solver. The same physics tick resolves landing audio, injury and reaction. Version 4 still uses a 60 Hz clock, gravity 1,130 px/s², jump launch −441 px/s, terminal speed 640 px/s and an ordinary 16 × 54 px collider. The 56 px height ruler ignores wardrobe, posture and camera.

- Positive Y points down. Round the difference between landing and release Y to the nearest pixel. The start is the last supported position before flight or the release position on an unsupported spawn. A jump arc contributes no extra height. Riding or catching a support cancels the descent. A true placement clears the history. A continuous origin shift must call `fall.translate(offset_y)` instead of placing the actor.
- Subtract the contacted floor's Y velocity from the pre-solver downward speed. Below 285 px/s there is no hard landing. After an airborne hit, use the greater of final and peak descent speed relative to that floor for this gate. A blow cannot erase a long fall by briefly reversing velocity. Damage continues to grow with distance beyond terminal speed.
- Interpolate linearly between the five knots below. Round the result as a percentage of maximum HP, charging at least 1 HP in the damaging range and capping at maximum minus one before 560 px. At or beyond 560 px, charge maximum HP. Ignore armor and combat invulnerability. Emit the existing injury event once. A surviving hard impact braces for 0.30 s, increasing to 0.42 s from 35% maximum damage. Including hit stop, the measured locks were 21 and 29 ticks. Ordinary landings keep their movement response.
- A valid catch, paused map or reload cuts the voice. Pausing retains the physical history and suppresses a second cry on resume. The three floor probes at −7, 0 and +7 px require a clear path past the safe limit and at least 60 px still to fall. The first breath starts from 92.4 px of actual descent. The cry requires 140 px and the same support check. A small damaging fall need not produce a full cry. Fatal pits without a floor fade the current voice and use the existing pit death rule without an invented collision.
- The camera probes ahead of the feet every fifth tick. Long descents follow faster than ordinary jump arcs. Reduced motion or disabling shake suppresses the extra look down. The upper camera limit can restrict the visible look near the top of the room.
- An ordinary dodge still travels 102.58 px over 22 movement ticks at the base cost of 24 stamina. [Footing](../scripts/demo/footing.gd) selects the contextual slide only under the raised boss with a supported exit. Two ticks plant, the same travel occurs on ticks 3–18 with a 23 px collider, then four ticks recover on the far side. All visible equipment and body regions fit the low interval. The 17 protected ticks, 14 with Skipping Stone, remain a different clock from physical clearance. The actor samples each of the 22 slide cels on its movement tick. Integer millisecond durations total 366 ms in Aseprite and the game uses 22/60 seconds.
- An eligible fresh roll before the sip cancels exactly one lift. The existing roll pays the normal cost and grants the usual protection. An exhausted or held request leaves the drink running. At elapsed tick 42 of 78 the transaction precedes a competing dodge. A single charge, the heal and the swallow resolve together. The 26-cel bottle is a visible AI signal from cel six until the sip, only when actually drawn. The comparison switch `--classic-sip` is available in the disposable trial.
- The drawer takes 1.20 s. The right-facing grip moves from (27, −19) to (12, −19) relative to the planted origin. The free hand follows the lip and the raised foot braces. The room owns alignment and the three separate interaction results. Entering a story lock clears stale attacks and leaves idle breathing visible. Settlement requires stable support and no busy action.

### Thresholds measured in the live Ropewalk

The drill used the west shaft and a stone contact at y820. Each trip starts at the indicated distance above it with 100 HP and active invulnerability. The three values in each column are the tests one pixel below, at and one pixel above the knot. HP and event counts are measured outcomes. The [full log](../reviews/held_sea/4d3/hero/falls_60.log) records the subpixel elevations, surface, floor speed, voice and contact ticks, playback count, recovery and checkpoint.

| Knot and percentage | Tested px | HP after | Injury events | Closing px/s | Ticks from cry to contact |
| --- | --- | --- | --- | --- | --- |
| 3H · 0% | 167 / 168 / 169 | 100 / 100 / 99 | 0 / 0 / 1 | 621.5 | none |
| 4H · 10% | 223 / 224 / 225 | 90 / 90 / 90 | 1 / 1 / 1 | 640 | 8 / 8 / 8 |
| 6H · 38% | 335 / 336 / 337 | 62 / 62 / 62 | 1 / 1 / 1 | 640 | 18 / 19 / 19 |
| 8H · 75% | 447 / 448 / 449 | 25 / 25 / 25 | 1 / 1 / 1 | 640 | 29 / 29 / 29 |
| 10H · 100% | 559 / 560 / 561 | 1 / 0 / 0 | 1 / 1 / 1 | 640 | 39 / 40 / 40 |

At 476 px walking, running, rolling and jumping off the lip each took 81 HP. A strike before departure took 10 HP, followed by 81 from the landing. A separate blow during descent left 92 HP before the landing and 11 afterward. A 224 px landing at 1 HP killed once. Wall contact, opening the journal, weapon removal, a late roll and the muted reduced-effects run retained the expected consequence. The drill moved a falling actor and its release reference by the same 35 px to exercise a coordinate change. The rooms currently use discrete transitions, so this last check is synthetic.

### Route and support survey

[District data](../scripts/demo/district.gd) · [Prison data](../scripts/count/layout.gd) · [Moving supports](../scripts/count/places.gd) · [Collision construction](../scripts/demo/room.gd)

| Area | Observed elevations and support in px | Result |
| --- | --- | --- |
| Intake | y302 to 920 via 12 steps on each side, 51 or 52 per step | Both stair descents and crossing the seated y302 bridge passed without damage. Cell landings and the bridge are full solids. |
| Ropewalk | 218 → 344 → 466 → 592 → 714 → 820 | Safe drops of 126, 122, 126, 122 and 106. Moving horizontal deck and ladder descent safe. The open west shaft bypasses the shelves. |
| Cistern | 344 to 492, east maintenance treads at 368 through 464, ladders x245 and x990 | A 148 px tread landing was safe. A deliberate 224 px release at x1184 struck the wet floor for 10 HP. |
| Lift | 300 → 445 → 600 or 299 px of continuous deck travel | Riding down safe. Landing on a rising deck at y496.35 after 226 px, floor −161.8 px/s, relative 801.8 px/s, cost 11 HP. |
| Office, Yard and Count Room | Flat y300, 300 and 300 | No forced drop. Room entry uses fresh placement. |
| Hollow Nave | x453 ladder from 302 to 500 | Actual midair catch and full descent safe. Direct down-jump from the upper platform costs 5 HP. A 66 px step off the bench and a return through a one-way platform were safe. |
| Wax Market | Two ladders, spans 190 and 70 | Both safe. Direct west shortcut, 290 → 480, costs 4 HP. Gap x772–850 is a kill volume. |
| Rope Loft | Five ladders, spans 192, 128, 138, 264 and 190 | All safe. Dropping straight from the high west scaffold at x128 to y740 costs 76 HP. Return east via the descending scaffolds. Gap x340–423 is a kill volume. |
| Sump Stairs | Four ladders, spans 180, 123, 247 and 62 | All safe. A 368 px fall to the shallow water at y660 cost 49 HP. Gaps x450–536 and x1186–1269 are kill volumes. |
| Countercourt | Ladder 298 to 480 and optional x711 rope | Ladder and live grip/release above safe ground passed. District travel by lift is a room transition. |
| Saintless Cell, Mirror Weir and Kiln Chapel | 181 → 308, level y322 and level y314 | 127 px direct drop and both level jumps safe. No new damage exemption applies to water. |

No mandatory escape descent required a damaging drop. The tallest safe unsupported span on the designed prison route is the 155 px lower lift step. The drill also tested 168 px directly. Old district contacts were tested with enemies marked absent in memory to isolate geometry. All 13 district ladder spans were traversed. A real Wax Market pit death had no landing event and no lingering voice on return. The static gaps use kill volumes starting 45 px below floor height. There is no scripted disappearing floor in this layout.

## Asset register

Aseprite 1.3.18.7-x64 reopened each new layered master. [The creator](../tools/aseprite/hero/create_motion.lua) reads the matching 4D.2 source and refuses an existing output. [The Count pass](../tools/aseprite/hero/second_count.lua) uses the saved anchors and adds rear and front robe panels, cord, repaired cuffs, hand detail and contact spray. The original shirt and trousers remain under the new cloth. The movement rig keeps all 19 markers. The spray is hidden in clean view. Existing weapon tips and wardrobe choices retain their original geometry.

| Status and use | Saved master | Exported art and data |
| --- | --- | --- |
| Revised movement and robe, 311 cels and 32 tags. New pull, slide, plummet and brace use 12, 22, 10 and 9 cels | [motion_56](../art_source/characters/soldier/count/motion_56.aseprite) | [Atlas](../assets/characters/soldier/count/motion_56_parts.png) · [Rig](../assets/characters/soldier/count/motion_56_rig.json) |
| Revised robe on the eight secondary forms, 128 cels | [blade_forms](../art_source/characters/soldier/count/blade_forms.aseprite) | [Atlas](../assets/characters/soldier/count/blade_forms_parts.png) · [Rig](../assets/characters/soldier/count/blade_forms_rig.json) |
| Revised robe and sleeve during vial lift and recovery, 26 cels | [amber_vial](../art_source/characters/soldier/count/amber_vial.aseprite) | [Atlas](../assets/characters/soldier/count/amber_vial_parts.png) · [Rig](../assets/characters/soldier/count/amber_vial_rig.json) |
| Retained 4D.2 intake sources and 4D.1 comparison | [Intake](../art_source/characters/soldier/intake/) · [Trials](../art_source/characters/soldier/trial/) | [Intake](../assets/characters/soldier/intake/) · [Trials](../assets/characters/soldier/trial/) |

Re-export saved Count art from the root using the first line below. The exporter calls [the layer packer](../tools/aseprite/hero/pack_soldier.lua) and [the shared sheet exporter](../tools/export_art.ps1). The game reads the parts atlas and rig, leaving the flattened sheets and example outfits outside the active rig. The count selector is shared by the campaign, journal mannequin and Character Studio. The 4D.2 files remain available for comparisons.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_soldier.ps1 -Count -ExportOnly
& $godot --headless --path . --import
```

The [separate staging pass](../reviews/held_sea/4d3/hero/staging.log) produced 18 matching SHA-256 results across all 12 PNGs and six JSON files. All three source hashes stayed unchanged. [Count hero tests](../tests/count_hero.gd) matched each of the 465 prisoner composites to the flattened Aseprite output and checked all 412 retained poses across eight earlier outfits. The slide stays at or below 23 px on all sixteen low frames. Each tested robe roll, brace, drawer and slide frame met the floor.

- [Native equipment plate](../reviews/held_sea/4d3/hero/count.png) and [2×](../reviews/held_sea/4d3/hero/count_2x.png) show facing pairs for the prisoner, traveler, Iron Vigil and Cathedral Warden. Columns cover idle, pull, run, tuck, slide, falling, compression, recovery, drink and counter. These are assembled pose guides.
- [Native cloth plate](../reviews/held_sea/4d3/hero/cloth.png) follows the hem through breathing, the drawer, tuck, slide, long descent, impact, vial, climbing and death. [2× inspection](../reviews/held_sea/4d3/hero/cloth_2x.png).
- Native gameplay captures include [drawer](../reviews/held_sea/4d3/hero/pull_contact.png), [keys](../reviews/held_sea/4d3/hero/keys_contact.png), [bolt](../reviews/held_sea/4d3/hero/bolt_contact.png), [empty inventory](../reviews/held_sea/4d3/hero/empty_journal.png), [cudgel](../reviews/held_sea/4d3/hero/wood_journal.png) and [Font](../reviews/held_sea/4d3/hero/mark.png). Each has a matching nearest-neighbor `_2x.png`.

## Repeat the checks

Run the scripts with the disposable switches below. The capture uses the real GL renderer. The optional film is named separately to protect the reviewed take.

```powershell
& $godot --headless --path . --fixed-fps 60 --script res://tests/lot_47.gd -- --trial --intake --pose-sheets
& $godot --headless --path . --fixed-fps 60 --script res://tests/count_hero.gd -- --trial --intake --pose-sheets
foreach ($rate in 30,60,120) {
    & $godot --headless --path . --fixed-fps $rate --script res://tests/falls.gd -- --trial --intake --count=fall
}
& $godot --headless --path . --fixed-fps 60 --script res://tests/falls.gd -- --trial --intake --count=fall --classic-sip
& $godot --path . --windowed --resolution 640x360 --fixed-fps 30 --write-movie reviews/held_sea/4d3/hero/new_take.avi --script res://tests/falls.gd -- --trial --intake --count=fall --falls-film
```

| Check | Observed |
| --- | --- |
| [Intake and equipment](../tests/lot_47.gd) | 84 passed, with the three opening actions tested separately. The archived 4D.2 rig is read explicitly. |
| [Count art](../tests/count_hero.gd) | 53 passed, including native and enlarged sheets |
| [Falls and ordinary drink](../tests/falls.gd) | 358 passed per render schedule. These runs use simulated timing, separate from a real-time performance measurement. |
| [Comparison drink](../reviews/held_sea/4d3/hero/falls_classic.log) | 25 passed. Moving the roll request across elapsed ticks 41, 42 and 43 canceled only tick 41 with the new rule. With `--classic-sip` all three requests left the sip on 42. |
| [GL movie](../reviews/held_sea/4d3/hero/ropewalk_mix_movie.log) | 74 passed. The recording has 797 native frames and a stereo PCM track. |

The [mix](../scripts/count/count_mix.gd) currently maps fall cues to available local audio. The gasp and air use `breath` and `cloth`. The voice uses `agony`. Survivable landings use `land`. Lethal impact uses `crash` with a lower `land` layer at pitch 0.61 on the same tick until a dedicated `fall_crunch` is available. The contact material and equipped gear add detail. Recovery uses `tired`. The PCM excerpts revealed a thin lethal hit and a quiet voice in the first pass. The reviewed take has the added low layer, a louder voice and quieter gear. The brief voice still sounds like a grunt under wind. A dedicated frightened performance and a less metallic crunch remain priorities. Hardware playback and physical controller feel need human review.
