# The Held Sea · 4D.1 combat review

**Try 4 first.** It stops the Wanderer on the catching boot, keeps the old distance and defense budget, and gives back the turn two physics ticks sooner than the longer experiment. This is a trial recommendation. F5, New Game and Continue still use the original player, enemies, items, rewards and version 1 save logic.

Open [Combat Review](../scenes/tests/combat_review.tscn) and press F6. The drill creates fresh Enemy Studio and Pilgrimage instances with empty save and preference paths. Starting from an idle keyboard is intentional. Move or attack to begin. Every change of version, opponent or weapon rebuilds the encounter. A restart discards this disposable run.

```powershell
Set-Location -LiteralPath 'C:\GameDev\project-cathedral'
$godot = 'C:\Users\PaulWolfe\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe'
& $godot --path . --scene res://scenes/tests/combat_review.tscn -- --trial --candidate
```

For a separate trial with the usual title and New Game flow, run `& $godot --path . -- --trial --candidate`. Other options after `--trial` are `--original`, `--poses` and `--long-roll`. No flag changes the ordinary campaign. The two standalone studios accept the same trial options. Use the comparison scene to switch without relaunching.

## Five-minute route

| Minute | Exercise | What to judge |
|---|---|---|
| 1 | Use **1**, then **2**. Start from stillness. Tap Ctrl and release everything. Backspace resets. | Watch the shoulder and hip against the cobbles. The same slide after both versions isolates the old mechanics. |
| 2 | Try **3**, then **4**. Hold Shift+D for about a third of a second, release both, then roll right as the Guardian commits. Hold A late in the roll and click once to counter. | Judge how soon you can face him without drifting. Retry with a late roll and read the injury explanation. F7 shows open and protected ticks. |
| 3 | Use **[** and **]** to switch kits. Press **M** to mute the drill and **K** to suppress cosmetic feedback. Try a close Tally Knife cut, then a Sluice Greatsword heavy miss and a Mirror Tine return. | Watch distances and recovery without using sound or sparks. Try unarmed in close. Hold right mouse to charge, then release. |
| 4 | Cycle opponents with **Page Up / Page Down**. Take a hit and press F during a threatening windup. Then wait for a real opening before trying again. Try a heavy against the Halberdier and Q at the diamond. | Check the swallow, lost HP and remaining flask count. Recognize a miss, a clean hit, a buckle and an execution by the body poses. |
| 5 | Press **J** to start the existing district. Run west through Market, or take the first ladder into Loft and drop down. **U** returns to a fresh drill. Try **O** for Character Studio or **Y** for Enemy Studio. | Check ordinary traversal, crowd pressure and equipment. View the new roll frame by frame and try both facings. |

**Drill controls.** A/D move, Alt walks, Shift sprints, Space jumps, Ctrl rolls, left click strikes, R or right click attacks heavily, W aims up, S+Space drops, Q commits a critical, F drinks. H hides the help and injury report. Esc closes the drill. In the district and studios the regular keys apply, including R for Enemy Studio reset. U returns to the drill. The new comparison shortcuts use keyboard input. Existing Xbox gameplay bindings remain. The Court grip still uses V. No physical controller was connected for testing.

## Roll clock and input boundaries

Each row is measured at 60 physics updates per second. Tick 1 is the update that spends stamina and moves the body. A simulated button can be submitted one boundary earlier. The attack and turn columns assume level ground, sufficient stamina and a legal buffered command. Hit-stop pauses the action clock. A ledge can make a second dodge illegal because it requires ground. Protection is counted after the player update.

| Key | Trial | Committed ticks | Travel | Coast | First exposed tick, base / Skipping Stone | First free move, turn, attack or fresh dodge |
|---|---|---:|---:|---:|---:|---:|
| 1 | A, original 320 ms clock | 20 | 102.58 px | 13.13 px | 18 / 15 | 21 |
| 2 | B, revised art on A’s clock and regions | 20 | 102.58 px | 13.13 px | 18 / 15 | 21 |
| 3 | C, 400 ms | 24 | 102.58 px | 0 | 18 / 15 | 25 |
| 4 | C, 366.67 ms | 22 | 102.58 px | 0 | 18 / 15 | 23 |

The original nominal 320 ms locks 20 updates. The original 270 ms protection covers 17 updates, or 14 at 220 ms. Both C trials have 5 or 7 exposed updates at base, versus 3 in A. Skipping Stone adds three more exposed updates. The cost stays at 24 stamina before modifiers. A previous damage immunity timer can still be longer. The measurements explicitly clear spawn immunity.

[Roll clock](../tests/roll_clock.gd) and [boundary tests](../tests/trial_edges.gd) cover the speed curve, immediate turns in both directions from rest, walk and sprint, wall, gap, hurt, dodge chaining and counter. The short trial accepted eight remaining ticks of lead and rejected nine, consistent with the 140 ms limit. Inputs within hit-stop retain the first eligible command. Critical, healing, interruption, death and menu boundaries retain their own legality checks. A new hit cancels an exposed C roll and its counter opportunity. The original could retain the roll timer through hurt.

## Tuning ledger

| Change in C | Reason and consequence |
|---|---|
| Roll | Normalize the old 102.5833 px impulse to a decreasing velocity with zero endpoint. Sample pose phase at t + 0.13 sin(πt). Earlier shoulder contact and a visible rise replace coasting. The total protected interval never grows. |
| Ground braking from 1,860 to 2,640 px/s², reversing from 1,450 to 2,850, drink braking to 3,600 | Prevent a neutral release from crossing danger and face the new direction after weight transfers at under 45 px/s, with immediate exceptions for a deliberate dodge or strike. Acceleration from rest and the 73/143/230 speed tiers stay intact. The Guardian walks an extra five ticks in the approach exercise. |
| Travel | Keep 40/56/80 px cycles and correct the leading support from the previous world coordinate at a speed change or turn. Allow half a pixel of phase rounding at lift-off. The three-cel brake lasts up to 120 ms without locking movement. |
| Grip and interaction | Four overhead grips share a 400 ms reel. The visible handle is 27 px higher for the raised hands while the pivot physics stay fixed. The three-cel interaction takes 180 ms and yields to movement, combat or travel. No new mandatory prompt or traversal gate. |
| Vial | Keep 26 cels and 1.30 s. At elapsed tick 41 there were three charges and 30 HP. At 42, cel 15, there were two and 76 HP. Interruptions at 41 and 43 retained exactly the appropriate spend. Holding never consumed a second charge. |
| Strike resolution | C samples damage after moving on the same tick as the displayed pose. Keep terrain occlusion, a directional maximum and one hit per target. A four-pixel fist check replaces the empty-hand attack rectangle. No sword restoration cue when unarmed. |
| Recovery | Keep the move-specific miss delay even if a follow-up was buffered. Replay the last 14% of a missed heavy over the delay instead of snapping to idle. Queued input no longer bypasses the penalty. The first two connected light cuts can still evade only in the last 12%. |
| Buffer | Keep 140 ms and one paid intent. Include remaining miss delay and overlapping landing recovery when deciding eligibility. Use the legal early dodge boundary for a connected opener. Accept an eligible input during hit-stop. Discard conflicting stale jump intent, queued action and charge on interruption. |

### Individual form contact

Previously all forms used 30–63%. The table gives the nominal interval in C and the observed tick of the actual hit in each scripted drill. The hit timings include all setup, preceding actions and freeze ticks. Every form caused one contact in its intended fight. The separate out-of-range runs caused none. Mercy requires an opening, so it has no fabricated miss trial.

| Form | C interval | Hit tick A → C short | Why |
|---|---|---|---|
| cross | 30–63% | 13 → 13 | Keep the opening light quick. Its extended steel first reaches the guard at the same tick. |
| return | 30–63% | 31 → 31 | Preserve the low-to-high follow-up. A queued miss must now wait. |
| thrust | 34–60% | 52 → 53 | Exclude the retracted point and end before withdrawal. One extra tick to react. |
| heavy | 34–63% | 19 → 19 | The point is still high at 30%. Allow one more windup tick in this drill and preserve the floorward finish. |
| rake | 30–63% | 33 → 33 | Keep the rising diagonal available immediately above the floor. |
| judgement | 36–61% | 61 → 61 | The weapon is still behind the shoulder at 30%. Two fewer early danger ticks. |
| reprise | 30–63% | 46 → 46 | The compact reversal remains quick on a hit. A whiff no longer removes the first heavy’s recovery. |
| sundering | 36–61% | 56 → 56 | The broad overhead begins behind the head. Delay danger until the blade crosses the shoulder. |
| running_cut | 30–63% | 26 → 26 | Keep the moving cut. Resolve the edge from the final position each tick. |
| pierce | 33–61% | 29 → 30 | Delay forward danger during the first extension and close before the point sinks. |
| counter | 30–63% | 30 → 32 | Use the same riposte. The additional two ticks come from the paid roll recovery. |
| rise | 30–63% | 13 → 13 | Keep the vertical sweep through the overhead target. |
| plunge | 30–63% | 23 → 23 | Keep the downward point and the landing lock. Landing while active still adds 170 ms of commitment. |
| air_cut | 30–63% | 18 → 18 | Preserve airborne control and the descending edge. |
| mercy | 34–60% | 58 → 58 | The grip precedes the target at 30%. Wait for the point on a valid rear or broken-guard target. |

### Handling after the normal equipment speed calculation

| Loadout | Change to duration or missed recovery | Live cross contact / first free tick |
|---|---|---|
| Bare | Retain speed. Require actual hand contact, no drawn steel. | 11 / 23 at 20 px spacing |
| Keeper’s Blade | Reference timings unchanged. | 13 / 25 |
| Tally Knife | Cross, return and counter −12 ms. Missed heavy family −12 ms. | 10 / 18 |
| Wick Shears | Heavy, judgement and sundering +25 ms. Missed heavy family +25 ms. | 12 / 24 |
| Mirror Tine | Cross, return and counter −8 ms. Heavy, judgement and sundering −18 ms. Missed heavy family +18 ms. | 11 / 21 |
| Sluice Greatsword | Cross, return and counter +34 ms. Heavy, judgement and sundering +48 ms. Missed heavy family +50 ms and other misses +25 ms. | 18 / 33 |

The missed heavy family includes pierce. A 16 ms minimum applies to the extra recovery. These changes preserve item stats, equipment slots and progression. A longer total duration affects both approach and response, while the extra delay on a miss belongs to the defending player or enemy. The Tine and Greatsword have separate handle artwork and bearings on the common hand socket. They still share the underlying body and grip skeleton. A separate two-handed locomotion rig was outside this pass.

The edge test exercised 4,612 phase, equipment and facing samples, checking painted active tips within two texels and empty-hand behavior. The A/B test checked 2,311 sampled pose and edge comparisons with the reach perk, including the old roll regions. This does not prove every collision in every possible character build. F7 in the live B drill deliberately shows original contact regions against the revised art. The fixed world collider remains 16 × 54. Main incoming melee and projectile queries use the head, torso and pelvic regions. The debug leg segments also show the finer local overlap model.

## Evidence

- [Animation checklist and Aseprite process](POSES_4D1.md)
- [Input traces, contact results, movement and media reproduction](PROOF_4D1.md)
- [Opponent checklist](WATCH_4D1.md)
- [Local comparison gallery](../reviews/held_sea/4d1/proof/index.html)
- [Local roll trace](../reviews/held_sea/4d1/roll_clock.log) and [boundary results](../reviews/held_sea/4d1/trial_edges.log)
- [Drill screenshot](../reviews/held_sea/4d1/drill.png) and [Tine inventory preview](../reviews/held_sea/4d1/inventory.png)
- [Changed and added files](../reviews/held_sea/4d1/changed_files.txt) and [regression logs](../reviews/held_sea/4d1/regression/)
- [Previous roll](../reviews/held_sea/4d1/poses/before_roll.png), [trial roll](../reviews/held_sea/4d1/poses/roll.png), [loadouts](../reviews/held_sea/4d1/poses/weapons.png), [outfits](../reviews/held_sea/4d1/poses/looks.png) and [guides](../reviews/held_sea/4d1/roll_guide.png)

## Movement and action checks

Read alongside the [art checklist](POSES_4D1.md), [form drills](PROOF_4D1.md) and [opponent drills](WATCH_4D1.md). These observations use simulated inputs in the actual rooms and studios. An automated joint check cannot decide whether the weight looks natural.

| Action | Problem or reason to keep | Observed result in short C |
|---|---|---|
| Idle and breathing | Keep the six existing breaths and settle the point with the wrist. | Neutral roll stopped at x 467.58 from 365. All eight looks returned to idle after drinking in both directions. |
| First step, slow walk | Avoid a running silhouette on short inputs. Keep the 40 px step cycle. | The floor reel passes through step, walk and brake. The quiet rear approach reached a Sentinel and enabled mercy. |
| Walk, run, sprint, acceleration | A gait change moved a planted foot. Transfer its support coordinate and keep the three speeds. | Approach accelerated through all three gaits. Largest same-support marker shift was 0.9 px over 155 pairs. |
| Brake, turn, reversal | Turning across a still-sliding foot obscured intent. Brake sooner and transfer weight before turning. | Stopped 4.2 px earlier in the approach. Reversal at 90–91 moved the support 0.2 px. A light or roll can still initiate a deliberate turn. |
| Jump, apex, fall, landing | Make ascent, float, descent and compression distinct without increasing movement delay. | Observed all four clips between idle poses. The active plunge kept its landing penalty. |
| Ladder, step-off, platform drop | Keep alternating grips and move steel behind the shoulder. Keep the existing collision mask change. | Climbed to the upper Nave platform, dismounted and dropped to solid ground. No independent dismount tag. |
| Overhead grip | An upright ladder pose put the hand below the grip. New overhead keys keep the pivot fixed. | Pumped the Court grip and released into a jump. The nearby lift prompt can overlap the action. |
| Use | A standing interaction gave little visible feedback. Three short reach poses can yield immediately. | The Nave bell flipped tide. The drill checked the state change, not every frame of every interaction. |
| Damage, knockback, stagger | Ground the hurt pose and clear stale intent. Player stun uses hurt. Sustained posture stagger belongs to opponents. | A late roll lost 32 HP and showed hurt, fall and landing. An exposed hit ended the roll and a mace interrupted a drink. |
| Death and return | Keep the font return and collapse. Prevent a drill death from silently loading studio defaults. | Live Market death returned to Nave with full HP. A forced fatal drill hit displayed loss and reset to the selected kit, 175 px spacing and zero spawn protection. The death notice partially obscures the body. |
| Drink | Make the committed dose visible. Keep the full 26 cels. | A clean sip healed once. Before and after interruptions preserved the correct charges and HP at 41, 42 and 43 ticks. |
| Charge and release | Brace visibly without shortening the existing hold. | With heavy held through 39 the blow landed once at tick 53. A mid-heavy roll was refused. |
| Roll, turn and punish | The original body floated by 13 and 17 px at poses 7 and 8. Stop the neutral coast without extending protection. | All 14 trial poses reached ground. The Guardian counter took 35 HP on tick 127 with no player loss. See the clock above for both protection settings. |
| Exhaustion and rearming | Preserve the stamina gate through hit-stop and repeated commands. | A second cut failed when exhausted, recovered when legal and an unaffordable roll gave no protection. A queued opener dodge waited for the last 12%. |

## Validation and performance

**647 existing checks passed.** The 19 headless suites account for 584, the GL layout pass for 56 and the real-time Dummy mixer for seven. Count the isolated persistence test once. **553 trial checks passed** across [roll](../tests/roll_clock.gd) 28, [input and contact](../tests/trial_edges.gd) 50, [poses](../tests/trial_poses.gd) 25, [GL comparison](../tests/combat_review.gd) 23, [fights](../tests/trial_fights.gd) 61 × four variants and [Watch](../tests/watch_trial.gd) 183. Repeated render schedules and 47 overlapping graphical Watch checks are excluded from this sum. Import and completed runs had no reported script errors. One earlier headless Watch run exited with Windows code `0xC0000005`. Two complete reruns passed and the cause is unresolved.

The original 65 source entries, 970 asset entries and project.godot matched the 4D.0 SHA-256 inventory. The trial uses new directories. No startup, save format, private audio, progression or reward changes. The comparison disables personal persistence before session initialization. The existing persistence suite uses its own temporary test slot.

The [existing GL profiler](../tools/godot/held_sea_profile.gd) measured 192 frames per visit after 13 warmup frames. Intel Graphics, Godot 4.8 Stable, Compatibility, 640 × 360, 60 FPS cap, VSync off and Dummy audio. The profiling fixture uses a safe player to keep the room active during measurement. The fights above disable this protection. Entries are **original / short C**, one machine and one final pass each. First draw includes room entry. The two runs were separate and system load can vary.

| Visit | Average FPS | Median ms | p95 ms | First draw ms |
|---|---:|---:|---:|---:|
| Nave | 49.8 / 57.3 | 20.0 / 17.1 | 23.0 / 22.3 | 26.6 / 29.3 |
| Market · storm | 51.2 / 55.8 | 19.7 / 17.7 | 22.8 / 22.6 | 49.2 / 54.4 |
| Loft | 59.5 / 58.4 | 16.9 / 16.9 | 20.2 / 20.6 | 36.2 / 36.9 |
| Cell | 59.9 / 59.7 | 15.4 / 16.1 | 28.3 / 21.8 | 61.2 / 68.8 |
| Sump | 60.0 / 58.4 | 16.2 / 16.5 | 24.6 / 22.9 | 80.7 / 99.9 |
| Court | 55.6 / 50.8 | 17.7 / 19.9 | 21.1 / 24.1 | 66.4 / 63.8 |
| Kiln | 56.1 / 51.1 | 16.9 / 19.2 | 24.9 / 25.1 | 64.1 / 69.3 |
| Weir | 50.8 / 53.1 | 19.3 / 19.0 | 26.2 / 21.3 | 78.4 / 70.1 |
| Market · return | 54.7 / 47.5 | 18.2 / 21.0 | 21.4 / 24.3 | 93.0 / 109.0 |

The original had 1,151 of 1,728 frames above 16.67 ms, short C had 1,189. The worst warm frame was 50.4 / 36.1 ms. Peak static memory was 152.6 / 155.3 MiB. Preloading only the selected edition brought the candidate texture peak from 215.5 to 133.7 MiB versus 133.2 MiB in A. That describes single-edition district runs. Switching variants in a single review process may retain both caches. The return to Market took 109 ms to draw. Neither pass sustained a locked 60. See [original](../reviews/held_sea/4d1/final_original.log) and [short C](../reviews/held_sea/4d1/optimized_candidate.log) for raw measurements.

**Limits for review.** No physical controller, input-to-display latency measurement, 1440p client, every skill/loadout permutation, uninterrupted boss victory or full campaign run. Both boss phases were exercised with staged damage. Directed move tests force a selection. They do not show a natural punish for every move. No reachable player form was skipped. Mercy has no legal free-space miss. The new blade shapes share the same body sockets. The closest Hound overlaps, the Sentinel’s short return opening and the weight of the final two roll ticks deserve human review before promotion.
