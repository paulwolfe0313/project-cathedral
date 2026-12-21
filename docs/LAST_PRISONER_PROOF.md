# The Last Prisoner · Production notes and verification

[Play the opening](LAST_PRISONER.md) · [Private gallery](../reviews/held_sea/4d5/index.html)

## Combat and presentation

| Test at 60 Hz | Observation |
| --- | --- |
| Landing | Player center x 742–990 at y 302. Both directions support a jump, a 102.58 px corner escape or a paid roll blocked by insufficient exit room. No walking through a standing guard. |
| Guard at 33 px | Release trials 17 / 21 / 25 first touched at 23 / 27 / 31 with identical damage. Kept 21 for a readable lift and compact check. Active ticks 27–33, first decision on a miss at 64. One attack, fixed facing. |
| Early / late | Light on tick 12 interrupts on 18. Start on 24 and lose the paid punch. At 28 the tick-27 hit already cost 18 HP. No deferred hit after interruption. |
| Counter | Roll on 20, turn back, press light on 52, touch on 59 for 11. Both actors change sides. No player damage. |
| Contact probes | At 30 px, fist lead / return / heavy first touched on samples 6 / 7 / 10 from the corresponding input or release. Baton lead / return touched on 8 / 7. Heavy reached on 14 at 45 px. A 45 px fist and 59 px baton missed in both directions. |
| Outcome | Five light hits in the film. Three heavy-input hits in the live landing test, finishing with 46 HP. A normal guard flinch costs 12 ticks. A true break lasts 43. The later protected heavy keeps its release. Paid overlapping player contact wins against an interruptible check in either tree order. |
| Recovery | Fresh roll and strike both accepted at 14 samples after injury, while protection remained. Existing roll retains 22 movement ticks, cost 24 and 17 protected ticks, or 14 protected with Skipping Stone. Vial resolves stock, heal and swallow together on 42 of 78. A legal cancel on 41 wins, one on 42 loses. |

The opening vignette now separates the guard from Mara, grounds the departing robe on the return edge of the pier, darkens the background behind the pale mask and keeps XLVII above the light. A five-tick ivory response preserves contour and cutouts. The first two samples are strong. The impact clock requests 33 ms for a light and 50 ms for a heavy, without stacking. The before / after pairs include the original warm-white wash and the revised tunic detail. The last UI pass removes a colliding third description line, labels the weapon slot correctly and keeps D-pad recall from turning the prisoner.

## Eight opening items

The [4D.4 register](veyr/targets.json) still describes 674 campaign entries, 88 studio entries, three in progress and three blocked. These are planning labels. IDL-11/12 and MIX-16 remain in progress. SND-07/08 and MIX-11 remain blocked. Keep the opening register separate.

| Item | Production source and implementation | Related rows |
| --- | --- | --- |
| OP-01 | The original Count rig underlies the adapted linen, two panels, bare feet and tied cord in `characters/last_hero/linen.aseprite`. The 56 px figure keeps the 192 × 160 canvas, (96,104) foot origin and guide system. | LOT-01–08, PLY-04–07 |
| OP-02 | The same plate adds bare lead, return, follow-through, hold, release and low front / rear reactions. It has 538 frames in 48 tags. The hero tests sample 209 attack cels across 15 forms. | PLY-04–07 |
| OP-03 | New layered `characters/last_cast/mask.aseprite`, 38 frames and four tags. Beak, glove, hem and sole poses carry the order. The figure never enters the foe list. | ACT-02–04, 06 |
| OP-04 | New `characters/last_cast/guard.aseprite`, 172 frames and 15 tags. The same actor walks back, checks, falls, breathes and loses the loose baton and ring. | ACT-02–04, 06, WIT-07 |
| OP-05 | Ash, wraps, pale nick and loop on the actor plates plus `characters/last_hero/baton.aseprite` for the icon. `cudgel` retains 17 power, 1.05 speed, 46 reach, 1.36 pressure. Bare values stay 8 / 1.14 / 32 / 0.48. Contact follows knuckles or the outer 8 px or 45% of ash, whichever is shorter, with a 3 px radius. | EQP-01, GAR-01–04 |
| OP-06 | `environment/last/{landing,pier,locks}.aseprite` supplies light, masonry, XLVII, jambs, wards and two moving leaves. Twelve paired cuts. The service grille commits collision at completion. | LOT-01–08 |
| OP-07 | `effects/last/contact.aseprite` has 72 frames across 12 material and response tags. A per-actor shader handles tint. The later shield, break, critical and recoil paths retain their distinct rules. | VFX-04 |
| OP-08 | Vesper panels, existing lettering and live bindings. Read, attempt and successful hit use separate flags. Six original captions. Speech recording remains open. | DIA-08, MIX-05 |

All eight editable masters live under `art_source/`. Their lossless textures and metadata mirror these paths under `assets/`. The artwork uses Aseprite and Lua, with the existing rig, anchored layers, wardrobe, campaign scenery and Vesper frames reused. Keep saved masters authoritative. Use [cast rebuild](../tools/aseprite/last_cast/README.md) and [hero export](../tools/aseprite/last_hero/export.ps1) from saved files. Stage first. The drawing scripts in `tools/aseprite/last_*` are for new destinations. Do not regenerate over manual edits. The [complete path list](../reviews/held_sea/4d5/changed_files.txt) includes every script, UID, source and runtime change relative to the local starting state.

## Verification and limits

[107 logs](../reviews/held_sea/4d5/checks.json) contain **6,597 passing assertions**, including repeats at different rates or sizes. Totals are 301 campaign, 1,400 cast, 287 input and caption, 1,018 hero, 1,325 contact, 1,516 regression and 750 separate-process persistence. Earlier development failures and superseded recordings are excluded. The two legacy routes and slot tests retain historical fixtures. Other coverage includes Rusk, district bosses, falls, lifts, the Vial, studio fitting, Combat Review, settings, windowed and fullscreen layouts. See [combat timings](../reviews/held_sea/4d5/spacing.log), [disk tests](../reviews/held_sea/4d5/slots/51528572/results.json) and [the campaign log](../reviews/held_sea/4d5/final.log).

At 30, 60 and 120 fixed render settings, the headless tests and 30 FPS recording matched input and state hashes over 6,592 physics ticks. Actual Windows OpenGL rates below were measured separately with the dummy audio driver. The contact and repeated-entry tests stage positions and progression.

| Window and cap | Opening FPS | First contact FPS | Fight FPS | Third return FPS |
| --- | ---: | ---: | ---: | ---: |
| 640 × 360, 30 | 30.2 | 30.7 | 30.1 | 30.1 |
| 640 × 360, 60 | 59.8 | 51.2 | 54.8 | 54.5 |
| 640 × 360, 120 | 81.8 | 50.9 | 55.2 | 56.4 |
| 1280 × 720, 60 | 59.9 | 58.1 | 58.2 | 59.2 |

Preloading the new rig moved work to title startup. At 2× the longest measured New Game frame fell from 113.71 to 40.92 ms. Title setup took 416 ms, retry averaged 59.2 FPS. Third Hollow Nave entry averaged 51.8 FPS at 2×, with a 57 ms first frame. The original native baseline was near 60 in the Nave and on the older Watchman fight. The new native third Nave sample averaged 46.8 and the title sample took 453 ms. These short samples vary with host load. Profile longer runs before claiming a locked rate. The game renders at 640 × 360 in either window. Physical Xbox hardware, the room speaker mix, human difficulty and a packaged export remain unverified.

Audio uses the offline catalog. I listened to seven downsampled extracts of the Godot capture. Metal and cloth read distinctly in the approach. The knockout groan is long and the pickup is quieter than the lock. The full stereo mix peaks at 7,169 / 32,768 with no samples at the integer rails. [Source inventory](../reviews/held_sea/4d5/audio/sound_log.json) lists potential variants, not observed plays. [Pending takes](../reviews/held_sea/4d5/audio/queue.json) include six caption lines and 37 effects. No ElevenLabs requests, charges or new recordings. The protected credential and archive were unavailable. Prioritize original casting, keys, blunt impacts and the baton drop when private access returns.

## Saves and rollback

`last.revision = 1` lives on fresh campaign characters within the existing schema. Interrupted collection restarts. Handoff saves the wicket alone. Knockout persists the body. One search commits the wood, ring and first equip together. The service lock, optional slip, Mara, officer, pass, bridge and later Count facts are independent. The previous opening keeps its drawer and keyring inference. A damaged primary can recover from backup. A future save locks replacement. The 22-process fixture exercises a write refusal and interruption during pickup and unlock. Numbered disk trials live in `reviews/held_sea/4d5/lab/<number>`. The old opt-in slot argument now points to lab 1 in this review tree.

To repeat the recorded route without writing any character, use the console in the repository. Historical intake tests use `--prior-intake` after the other trial flags. The private return harness accepts `--last-return` only with both isolation flags and the completed trial fixture.

```powershell
$g = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $g --headless --path . --fixed-fps 60 --script res://tests/last_route.gd -- --trial --intake --evidence --patrol=280 --trace --last-trace
& $g --headless --path . --fixed-fps 60 --script res://tests/last_landing.gd -- --trial --intake
```

The pre-edit copy is at `%USERPROFILE%\.codex\visualizations\2026\12\17\01a284c1-46fd-7f81-b7ad-0915796b3373\Cathedral-4D5-initial`. It includes the 1,380 original local files, including untracked work. All 151 earlier Aseprite masters and 131 protected files retained their hashes. Branch main, starting HEAD c96e290 and the empty index diff were preserved.

For a selective rollback, close the game and editor. Compare current hashes with [after.csv](../reviews/held_sea/4d5/after.csv) and the snapshot’s before.csv. Restore only matching changed paths from the snapshot’s files tree. Move only unchanged new files in [new_paths.txt](../reviews/held_sea/4d5/new_paths.txt) to a separate archive. Merge any subsequent edits by hand. Keep personal data, old labs and private proofs intact. Reimport and check the no-save launch. A Git reset would discard earlier work.
