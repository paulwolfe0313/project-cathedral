# The Watch • 4D.1 comparison

**Try C short in the disposable Enemy Studio.** Against the Hollow Guardian, look for the heel coming up while the mace passes behind his helm. Start the roll on the plant into the downstroke. Wait for the chain and mace head to drop, turn and strike once. A sweep loads at knee height. The crush takes a shorter, more vertical line. A ground shock can still hurt after evading the weapon.

## Opponent checklist

Each row had three standing control fights (A, B, C short), a C short dodge and return, and a separate left and right release drill for **every** listed action. All ten standing A/B traces agreed tick by tick on position, AI state, move, HP, hero facing and form. The return landed during recovery without losing health in each of the ten C short fights. These are simulated inputs on the actual player with inspection safety and entry protection off.

| Opponent and attack tags | Problem and revision | What to look for in the fight |
| --- | --- | --- |
| Hollow Guardian · slam, sweep, crush | The shock could start with the head still rising. Separate backdraws, staggered foot plant and hand spacing. Let the weapon rest on stone at defeat. | At 62 px the slam hit three ticks later than A. Both facings fired the shock with the tip 14 px above stone on slam and 10 on crush. |
| Fallen Sentinel · cut, return, delay | The delayed cut looked like another fast lead. Lower the grip, load the rear leg and hold the blade across the body. A missed lead cut left too little time to reverse. | At 43 px roll early, turn and close. The return connected 26 ticks after recovery started, near the limit. |
| Wick Archer · arrow, fire, bash | A shot went under a stationary target. Aim at the torso. Separate the elbows for a normal draw, raise the bow for fire, tuck it in for bash. | At 147 px an idle player now takes 14. Roll late after the draw locks. Both static and moving cover stopped the shot. |
| Drowned Penitent · hook, lunge, grab | The weapon obscured the grab. Fold it behind the wrist and expose the fingers. The lunge gathers lower than the hook. | At 73 px wait out the emergence. Lunge travels through the old player position. Turn back for the opening. |
| Cathedral Halberdier · thrust, low, cleave | The outer blade overhung its marker. Move the marker 8 px along and 2 px across the blade. Distinguish the long plant, crouch and raised heel. | At 90 px thrust now connects on the first active tick, four ticks earlier. Dodge on the forward step. |
| Veiled Sister · star, curse, bless, shift | Similar palms hid intent. Lift both hands for the blessing, reach down for the curse, draw inward for shift. Correct star aim. | At 129 px the star hurt the standing target, then missed the advancing roll. Tested bless release without a recipient in this drill. |
| Carrion Hound · bite, pounce, snap | The bites and leap had similar silhouettes. Lift hindquarters for the pounce, stretch the forepaws in flight and raise the jaw for snap. | At 84 px roll into the leap. The low silhouette gets hard to separate at point-blank distance. Two Sump hounds also took turns attacking. |
| Bell Wraith · chime, dash, veil | A hovering origin lagged behind the palm and a stationary player could be missed. Sample the release height, lead the dash with the hand and gather the veil high. | At 140 px chime hits an idle target. The reverse-side drill needs open air because the western shop deck obstructs the cast. |
| Pell, Keeper of Wicks · shears, wax, cut | The closing line was unclear. Open the jaws during compression, close low, settle the hinge near the ground on defeat. | At 80 px roll through the jaws. In phase two leave more room to turn before the wick hazard. |
| The Antler Below · rush, root, tines, needles | The casts shared a rear-up. Raise one hoof for root, both front hooves for tines, lift the crown for needles. Align rush with the tine. | At 154 px evade the floor mark. In phase two the central lane at close range let the hero answer the six needles. |

### First attacks at 60 physics ticks per second

Zero-based ticks from placement, with the opponent to the right. **Stay** gives first damage tick for A/B and C short, followed by HP lost in C. **Evade** gives C short roll input, first release tick and first recovery tick in a separate run. **Return** gives attack input, first damage tick and enemy HP lost. Actual hit-stop can push timestamps apart. Inputs are injected before advancing the physics clock.

| Opponent · opening | Stay A/B → C (loss) | Evade · roll / release / recover | Return · input / hit (loss) |
| --- | --- | --- | --- |
| Guardian · slam | 55 → 58 (32) | 50 / 54 / 68 | 74 / 81 (35) |
| Sentinel · cut | 31 → 30 (17) | 21 / 30 / 44 | 61 / 70 (20) |
| Archer · arrow | miss → 64 (14) | 39 / 40 / 54 | 63 / 70 (26) |
| Penitent · lunge | 86 → 85 (14) | 78 / 81 / 95 | 116 / 125 (20) |
| Halberdier · thrust | 43 → 39 (21) | 36 / 39 / 53 | 60 / 67 (26) |
| Sister · star | miss → 80 (18) | 45 / 46 / 60 | 69 / 76 (22) |
| Hound · pounce | 36 → 35 (13) | 23 / 27 / 48 | 66 / 76 (16) |
| Wraith · chime | miss → 80 (16) | 40 / 41 / 55 | 64 / 73 (26) |
| Pell · shears | 123 → 122 (24) | 119 / 122 / 136 | 149 / 156 (26) |
| Antler · root | 132 → 132 (39) | 128 / 132 / 146 | 157 / 166 (26) |

The Antler primes the floor at the start of the warning. In the stationary control the root itself caused hit-stop at tick 132, delaying the visible release state until tick 135. The independent floor cue matters here.

For each boss the test entered the real arena and applied a staged hit of 57% maximum health during the introduction to reach the second phase. Count from that setup, 14 ticks after placement. Both played their transformation. Pell at 95 px released shears on tick 186. The turn and attack on tick 206 took 26 HP during recovery. Antler at 68 px released six needles on tick 210. Holding the center and attacking on tick 240 took 20 HP during recovery. Both left the hero at 100 HP.

## C mechanics

- After movement, use the current drawn edge on each active tick. Drop the old contact check against the previous pose. Consume even a protected overlap once. Only actual HP loss counts as a landed blow. The Guardian now gives his existing 1.51 s miss recovery after an evasion instead of the 1.05 s hit recovery. Keep the original 31% minimum swing progress for a shock, adding a second requirement of tip height at most 14 px above the floor.
- Extend **only a missed Sentinel lead cut** from 0.26 s (about 16 ticks) to 26/60 s. Ten extra ticks let the hero reverse and close the roughly 78 px gap after a through-roll. No speed or protection multiplier.
- The old projectile target sat 21 px above the foot while the stationary body's lowest region ended about 25 px above it. Use the torso center. Retain the original tracking period of 55% of the tell, final 45% lock and terrain checks. Match the Wraith's shot to its current hover height.
- A small hit outside committed states shows 150 ms of recoil during idle, pursuit, patrol, investigation, retreat or guard. No new AI lockout. A posture break still uses the full stagger and opening. The Guardian drill verified recoil, buckle and the terminal corpse state.
- A uses the original art and rules. B retains the original Heart, Crown, Hilt and Tip markers while displaying trial frames. A visible offset in B is intentional during this comparison. Both C timings use candidate markers and the changes above. The comparison factory loads only the selected texture set.

## Art and verification

All ten trial masters live under [watch_trial](../art_source/characters/enemies/watch_trial/). Original layers, anchors and timing survive in separate source files. The [Lua build](../tools/aseprite/watch/build.lua) starts from duplicates and refuses to replace a destination. [Pose keys](../tools/aseprite/watch/timing.lua) control pelvis, compression, lean, step and lift. Actor-specific scripts place hands, limbs, individual weapon arcs and masks. Lua rasterizes the jointed artwork, shading, layers and hidden markers. Reusable drawing primitives and timing curves automate in-betweens. Some poses intentionally hold. Re-export the saved trial masters with `& .\tools\export_watch.ps1 -Trial`. Export checks source hashes and publishes sheets, packed pages and metadata into [the trial asset folder](../assets/characters/enemies/watch_trial/).

- Reviewed tag strips alongside native gameplay. The common clips are idle, look, march, run, turn, alert, guard, fall, land, hurt, stagger, death and corpse. Retain the locomotion cadence, silhouette, fall and readiness loops to preserve approach spacing. The revised combat keys distinguish loads, impacts and recovery. Stagger compresses the stance, and long weapons settle at defeat. Penitent keeps dormant and emerge. The bosses retain emerge, transform and crown. Each of the 32 listed attack clips uses cels 1–7 for preparation, 8–11 for release and 12–16 for recovery. The AI scales these segments to its own clock.
- [The test](../tests/watch_trial.gd) sought every one of the 1,676 timeline cels in 170 Enemy Studio tags. It compared timing, flags and visible pixels in the packed page to the full trial export. On active melee frames it looked for opaque pixels around the two contact markers within the contact radius. This proximity check permits small gaps between a marker and the silhouette. It cannot verify the entire collision volume.
- The 64 mirrored drills force move choice, distance and a 620 ms tell, then let the real attack run. They check all four live cels, the world-space tip, release and recovery. Each of 20 melee attacks took health once in each direction. The four aimed projectile types launched at the current marker. The spell drills cover release, with separate natural tests for root and needles. Cover, tracking lock, elevated separation on the Market deck and the two-hound Sump encounter passed.
- No claim of every move being naturally selected or countered, every corpse reached through normal play, every crowd combination, an uninterrupted full boss victory, or human reaction-time validation. Hero regions omit loose cloth and the extremities below the pelvis. The close Hound overlap and the Sentinel's narrow return deserve a manual pass. This suite focuses on C short. It uses simulated controls, a dummy audio driver and disabled studio effects while keeping necessary projectile and ground cues.

### Reproduce

From the checkout, use PowerShell with the 4.8 Stable console executable.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/watch_trial.gd --quit-after 18000 -- --trial
& $godot --path . --disable-vsync --audio-driver Dummy --fixed-fps 60 --script res://tests/watch_trial.gd --quit-after 6200 -- --trial --watch-capture
```

The fixed clock advances at 60 simulated ticks per second and is unsuitable for performance measurements. One headless process ended during the Sister cases with Windows status `0xC0000005` and no GDScript error. The cause remains unknown. Two subsequent full runs exited normally with **183 checks, 0 failures**. The second enforced exactly one health deduction per directed melee. The graphical run passed **47 repeated checks** and wrote 34 native screenshots. Count those checks once. The latest local logs are `confirmed.log` and `native.log` under `reviews/held_sea/4d1/watch/`. That ignored folder also contains sampled pose strips in `A/`, `C/` and `compare/`, plus tell, release + 6 ticks, punish and transformation captures. The release sample uses a fixed offset and can catch the end of a roll.

