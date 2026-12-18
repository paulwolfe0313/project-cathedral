# Ninth Intake • Watchman and solid combat

## Read the guard

Wait in the cell. One lantern moves along the east gallery. Its owner checks each lock twice, writes his tally, descends the service stair and crosses behind the lower gate. He steps out of the recessed sally port into the counting gallery only when he has room. In the quiet run the same actor reached that plane about 21 seconds after startup. Opening the door or rattling the chain can cut that routine short. The upper gallery and rear descent cannot deal or receive hits.

In the lower gallery the officer can see 221 px ahead across clear stone. The pier at x1100 interrupts sight. Loud movement can draw him toward the source. Approach quietly from behind or fall back toward the font. A suspect sound makes him shield the lamp, take a bearing and investigate. A positive sighting leads to confirmation, pursuit and attack. Lose him and he searches his last known point before returning to his beat. His facing stays fixed from his first attack pose through recovery. His [controller](../scripts/intake/watchman.gd) uses position, sight lines and audible events.

| Read at arm's length | Tell | Active | Recovery after hit / miss | Response |
| --- | --- | --- | --- | --- |
| Elbow draws inward, front boot steps, truncheon levels | 490 ms | 160 ms | 440 / 650 ms | Wait until the step. Roll toward him, turn, give one short answer. |
| Heel plants, lantern tucks under the ribs, iron clears the helmet | 1,040 ms | 210 ms | 760 / 1,310 ms | Dodge as the shaft rises to vertical. Follow him in and charge as he pulls the iron free. |

Those are authored durations. Simulation rounds at 60 Hz. Both moves start within 56 px. A check takes 15 HP and an overhead takes 27 HP against linen. The officer has 91 HP. A charged blow can collapse his posture. The grounded fall extinguishes the lamp. Defeat and pass collection are separate persistent transactions handled by the Intake. The controller reports defeat through the existing session immediately upon lethal damage.

### Two complete fights

The [footing suite](../tests/footing.gd) uses the actual production trial and simulated buttons, no inspection immunity, no entry protection, no bonuses and the Warden’s Cudgel. It stages starting positions 136 px apart on the gallery floor. Both fights ended at 100 HP, with the officer at zero and the pass still available. Timings use zero-based ticks from the staged start. The position of the actor and his attack selection run normally after placement.

| Opening | Dodge input | First active tick | Start of recovery | Cudgel input | Contact and result |
| --- | --- | --- | --- | --- | --- |
| First check | 103 | 106 | 116 | 131 | Tick 137, counter for 22 |
| First overhead | 235 | 238 | 251 | 277 | Tick 316, heavy for 36 and a stagger |

The second check left a longer gap after the through-roll. Closing it converted the light answer to a normal 17-damage cut. The fourth return finished the fight on tick 625. For a spacing-only victory, backpedal during each commitment to about 79 px and close during recovery to under 43 px. The test held heavy for 25 ticks on each overhead opening. Neither approach needed a draught.

At the closed east stair gate, the same roll could not pass the officer. Pressing at 64 ms or less remaining in the tell evaded cleanly. Pressing at 322 ms or less remaining brought the check down on **roll tick 18**, after protection expired, for 15 damage. Both attempts stayed on the entry side.

## Collision rules

- The [lane check](../scripts/demo/footing.gd) sweeps a 16 × 54 px player footprint against fixed enemy body rectangles before horizontal movement. Existing masks still handle terrain, stairs and one-way platforms. Attack reach follows the separate painted markers and body contact causes no damage. Weapons, arms and cloth can overlap. The actors never use one another as ground.
- A paid roll reserves one ordinary target only as the near edge is reached. The test uses the original 102.58 px endpoint. It checks remaining distance, the world sweep, obstacles, other bodies, support along the path and support under both feet at the exit. Clearance is checked again during overlap. Enemy advance can stop to keep a valid exit and a near-side fallback clear. Attacks remain live. A hit, cancellation, pause, mid-roll obstruction or death resolves the overlap back to the near side. A room placement clears the old target. No extra distance, protection time or payment is applied.
- The ordinary group is the officer, Fallen Sentinel, Wick Archer, Drowned Penitent, Cathedral Halberdier, Veiled Sister, Carrion Hound and Bell Wraith. The Hollow Guardian, Pell and The Antler Below hold ground while planted. Breaking posture creates a chance to cross if the remaining path fits. The Sister’s shift and Wraith’s veil retain their translucent, intangible states. Corpses are clear. Jumps only pass with vertical separation. A landing into a body settles to a free flank. The existing critical adjustment, ladder snap and rope grip also check bodies.
- In a disposable campaign use **F7** for the footprint overlays, remaining protected ticks, roll tick, crossing target, exit rectangle, active attack segment and refusal reason. Cyan shows a solid body. Amber marks a planted enemy or a proposed exit. Common refusal reasons include insufficient distance, a crowd, a wall or gate, an unsupported edge and a planted body.

At 60 Hz the Guardian blocked the side change. Input on tick 50 still let the player evade and land the Blade answer on tick 81 during recovery. The Sentinel and Hound permitted the change of sides and took the recovery answer at ticks 69 and 67. In their own rooms both bosses completed phase transitions and died to simulated controls. Pell left the unlevelled Blade user at 33 HP with two draughts available at the start. Antler left the upgraded Shears, plate and band build from [the Weir suite](../tests/weir.gd) at 97 HP. These fights exercise the encounters directly. They do not measure a new player's learning curve or a complete campaign playthrough.

## Art and evidence

The [master](../art_source/characters/enemies/watch_trial/watchman.aseprite) has 16 tags, 188 timeline cels and 177 distinct packed frames on a 192 × 160 grid, pivot (96,104). Twelve drawing layers separate the wet mantle, boots, lamp arm, keys, tunic, cowl, crown, cage, weapon, glove and weather. Eight hidden guides locate Heart, Crown, Hilt, Tip, Light, Grip and both soles. The [Lua drawing script](../tools/aseprite/watch/watchman.lua) uses keyed grip, shoulder, stance and weapon coordinates, individual pixel masks and material ramps. It calculates gait cycles, joint links, shading, trailing keys and cloth, and assembles the cels in Aseprite. The full composite sheet is 2688 × 2240. The runtime page is 1024 × 613. Saved-source export goes through `& .\tools\export_watch.ps1 -Trial -Actors watchman` and the [marker survey](../tools/aseprite/watch/survey.lua). The build script refuses an existing destination.

Aseprite initially extended earlier tag ends as each new frame was appended. The cel-by-cel check exposed this. I corrected the ranges in the new officer document after verifying its hash, exported it again and changed the generator to add tags after all cels exist. The suite verifies contiguous tag coverage and the eight live frames. It checks socket proximity to visible ink and at least one sole on the ground outside the collapse and corpse. The older Watch and Wanderer masters remain separate.

Run from the project root in PowerShell.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/footing.gd --quit-after 42000 -- --trial --intake
& $godot --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 --script res://tests/footing.gd --quit-after 7200 -- --trial --intake --footing-film --footing-capture
```

The final headless run passed **98 of 98**. Tests cover stationary bodies from both sides for every opponent, converging bodies, a jump over the Hound, crowds, a wall pin, knockback, a changing exit, movement on the far side, interruption, pause, cancellation, death, crossing a corpse and room replacement. Some tests stage a pose or move a target directly to isolate a rule. Two extra graphical checks cover the planted-body and gate overlays.

Both officer fights ran again in GL Compatibility on Intel Graphics. At fixed render rates of 30, 60 and 120, Godot drew 664, 1,327 and 2,654 frames. All three returned the same trace hash `2765436839` as the headless run for quantized player and officer x positions, player and officer health, officer state and cycle, player form, roll tick and completion, stamina and remaining protection. The 8 / 10 / 8 graphical checks include the same eight fight checks at each speed. Count **100 distinct checks** across the suite. This fixed-step comparison does not measure real-time frame pacing. Audio used the dummy driver. No physical controller was involved.

Local review files stay in `reviews/held_sea/4d2/watch/`. Use `confirmed.log`, `final30.log`, `final60.log` and `final120.log` for the corrected timeline. The [officer pose sheet](../reviews/held_sea/4d2/watch/master.png), [quick preparation](../reviews/held_sea/4d2/watch/check_tell.png), [overhead preparation](../reviews/held_sea/4d2/watch/overhead_tell.png), [recovery](../reviews/held_sea/4d2/watch/wrench.png), [crossing](../reviews/held_sea/4d2/watch/guides_crossing.png), [gate](../reviews/held_sea/4d2/watch/guides_gate.png) and [planted Guardian](../reviews/held_sea/4d2/watch/guides_guardian.png) are review aids only.

Judge the elbow and heel cues at natural speed, the distance after the roll when starting nose to nose and the feel of the near-side correction on interruption. Manual placement and forced interruption tests cannot cover every emergent crowd or moving-platform configuration. A very close pair can briefly obscure the lantern and hands. Starting distance still determines whether there is time to reach the opponent during recovery.
