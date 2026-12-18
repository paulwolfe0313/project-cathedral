# 4D.1 · Timed exercises

Use the [paired recordings](../reviews/held_sea/4d1/proof/index.html) on this workstation. Select the two versions independently, pause, and advance one frame at a time. Choose **Neutral roll**, **Footwork**, **Guardian** or **Late roll** to compare all four versions. The other views compare the original with the shorter timing candidate. The **1× file** and **¼× file** links on the Guardian, neutral roll and footwork pages open standalone animated PNGs. The player presents each captured frame at the requested rate. Browser decoding and display refresh can affect perceived speed.

[Original](../reviews/held_sea/4d1/proof/0/ticks.csv) · [Poses](../reviews/held_sea/4d1/proof/1/ticks.csv) · [400 ms](../reviews/held_sea/4d1/proof/2/ticks.csv) · [367 ms](../reviews/held_sea/4d1/proof/3/ticks.csv) · [Candidate contacts](../reviews/held_sea/4d1/proof/3/contact.csv)

## How the fights were played

[Trial fights](../tests/trial_fights.gd) uses the actual character and enemy studios followed by the populated campaign with empty save and preference paths. It sets equipment and starting locations for each exercise and releases all controls between exercises. No inspection immunity or spawn protection in the fights. The foe chooses and plays its moves. The script injects simulated buttons before physics, records the result at the next physics boundary, and captures the corresponding native viewport in camera mode. Counts start at zero. A simulated just-pressed event can first be consumed one tick after submission. This is no measure of a physical controller's latency.

- **Fixed start.** The Guardian and player start 62 px apart. Roll at 48, hold left at 68–76 and request one light at 76. The enemy enters the tell at 0 and releases at 54. The punish takes 35 HP at 83 in recovery. See the `fixed_slam` rows for the timing control.
- **Approach.** Begin 175 px apart. Hold sprint and right at 0–18. Release both and let the enemy approach. A brakes at tick 26 at x 433.825. The shorter C brakes at tick 24 at x 429.625. That 4.2 px separation costs the pursuing Guardian five extra ticks. Its release moves from 100 to 105 despite an unchanged 54-tick tell. The approach is a test of spacing as well as timing.
- **Matched roll.** Submit the dodge at 95, hold left at 115–120, then request a light at 120. The candidate rolls on tick 96, turns at 118 and hits at 127, after the enemy enters recovery at 119. The player has 100 HP and the Guardian has 89. On the late run, the enemy hits at 109 before the dodge request at 112. HP falls to 68. No extra invulnerability bridges the error.
- **Neutral roll.** At x 365 with no direction held, the original rolls 102.58 px then carries 13.13 px through a run, walk and step before stopping. The shorter C rolls to x 467.58 then plants. The old mid-tuck frame leaves the shoulder above the cobbles. In the [new frame](../reviews/held_sea/4d1/proof/3/roll/018.png), the rounded body bears on the floor and the blade points up and away from the support.
- **Vial.** In the clear, the drink starts on 5 and charges fall from three to two on 47 as health rises from 42 to 88. The interrupted drink begins at 36. A live mace hit at 58 knocks the player back, replacing the drink pose before the dose. The player keeps all three charges and drops from 75 to 43 HP.
- **Rear attack.** A Sentinel facing away is approached at walking pace. The player's explicit critical command produces mercy and a lethal hit. A separate Halberdier encounter earns a critical by breaking posture with a heavy release. Mercy requires a vulnerable target. No artificial mercy whiff was injected.

## Fighting checklist

Each row names the exercised player form. Times below come from the shorter timing candidate, in ticks from the start of that exercise. Active is the observed interval, including repeated visual samples during hit-stop. Free is the first post-action observation with both swing and recovery timers clear. A separate clear-space run tests a full miss. On branches, the input is tied to remaining commitment so a missed opener can change the follow-up tick. The durations should be compared against the button times in the gallery. In particular, a heavy miss still owes 120 ms after the swing. The previous early follow-up at 33 is outside the candidate's buffer, while the later tap at 37 enters it.

| Form | Input | Active | Hit | Free on hit / full miss | What to inspect |
|---|---|---|---|---|---|
| Cross | Light | 11–18 | 13 | 25 / 26 | The first cut should feel immediate. One hit despite the contact hold. |
| Return | Light × 2 | 31–37 | 31 | 44 / 47 | The second edge crosses early. Compare the later release after a missed opener. |
| Thrust | Light × 3 | 53–60 | 53 | 71 / 79 | The point reaches forward before contact. Damage starts one tick later than A. |
| Heavy | Power tap | 17–28 | 19 | 40 / 45 | The higher wind-up defers opening by one tick. At this close range actual impact is unchanged. |
| Rake | Light, heavy | 33–43 | 33 | 54 / 58 | Rising diagonal must still reach across the short opening. |
| Judgement | Two lights, heavy | 59–72 | 61 | 89 / 100 | The overhead gains two preparation ticks. Original impact retained in this drill. |
| Reprise | Heavy, light | 46–53 | 46 | 61 / 68 | Early return after connection, deliberate later restart after a miss. |
| Sundering | Heavy × 2 | 56–69 | 56 | 87 / 103 | Greater weight than a quick cut, including the full miss recovery. |
| Running cut | Sprint, light | 25–33 | 26 | 42 / 45 | The strike travels with the player and spends stamina once. |
| Pierce | Sprint, heavy | 30–42 | 30 | 57 / 67 | The committed advance makes contact one tick later than A. |
| Counter | Roll, light | 32–40 | 32 | 48 / 51 | Two more roll ticks than A carry through to impact. |
| Rise | Up, light | 13–20 | 13 | 29 / 31 | Upward reach meets the tall target. |
| Plunge | Jump, heavy | 23–34 | 23 | 55 / 52 | Contact adds a hit-stop to an already committed landing. |
| Air cut | Jump, light | 15–22 | 18 | 30 / 31 | Short aerial cut contacts the upper body. |
| Mercy | Heavy, critical | 58–74 | 58 | 93 / locked target | Opening waits for the point. The target dies once. |

Every listed hit drill produced one damaging contact on the named form. Every eligible miss produced zero. The charged heavy held through 39 lands at 53. The F7 exercise uses the session's actual geometry toggle. Effects are off for the five weapon and bare-hand comparisons. These are close-range trials, so frame step and inspect the weapon against the far side of the Guardian as well as the hand. At 35 px, the knife lands at 10 and clears at 18. The Greatsword lands at 18 and clears at 33. The Tine lands at 11 and clears at 21, with an open tip distinct from the broad rectangular Greatsword. The Shears land at 12 and clear at 24. The unarmed check starts at 20 px.

## Traversal and dressing

- The marked Market floor uses minor marks every eight pixels and major marks every 40. It shows the first step, slow walk, stop, acceleration through normal run to sprint, reversal and release. A camera-relative view alone would hide sliding. Use the x and foot coordinates in the trace alongside the ruler. C changes facing when velocity reverses around tick 91 after the left input at 87.
- The first 367 ms pass shifted the rear support marker by 6.2 px between sprint and walk at ticks 87–88. Transferring its world position into the new stride brings that change down to 0.2 px, from x 536.9 to 537.1. Allowing half a pixel at stance release also brings the tick 90–91 reversal from 4.2 px to 0.2 px, from x 537.3 to 537.1. Across 155 consecutive pairs with the same marked supporting foot in the final 367 ms movement and fight trace, the largest marker shift is 0.9 px. Coordinates are rounded to a tenth of a pixel. This measures the rig marker during stance. A foot in flight, or a newly planted foot, falls outside this comparison.
- The populated district exercise traverses the jump, apex, descent, compression and idle. It climbs the Nave ladder to its upper landing and drops back through a platform. In Court it pumps the grip and jumps clear. The lift interaction prompt can overlap the grip. The Nave bell changes tide, then a live Market patrol kills the one-HP test player, triggering the existing death and font return. The death notice covers part of the animation.
- Character Studio loads each of the three outfits and five mixed looks. Each runs a roll, a light counter, a drink and a return to idle in both directions. Assertions check dressing, facing, armed contact frames, vial use and readiness. **Fitting samples** shows six stills from each pass. It is a sample reel and does not represent continuous action timing.

## Results

The 61 checks passed in each of the four variants. Each was repeated at 30, 60 and 120 fixed render schedules. The state and input digests were identical across rates within each variant. Both the control and pose-only pass produced the same measured state digest. The heavy follow-up input after a miss is deliberately delayed for the commitment change, so the full input digests for C differ from A and B. The approach and fixed slam inputs are identical for all four versions.

| Version | Input SHA-256 prefix | State SHA-256 prefix | First turn in approach | First turn in fixed start |
|---|---|---|---|---|
| A | 30aec235 | 7f04f3db | 116 | 69 |
| B | 30aec235 | 7f04f3db | 116 | 69 |
| C 400 | fa2810b2 | 758687dd | 120 | 73 |
| C 367 | fa2810b2 | e72ba506 | 118 | 71 |

The shorter C allows a turn two ticks earlier than C 400 while still giving the body a distinct planted finish. In this exercise the light request is late enough for either version, so both land on the same tick. This is a useful reason to prefer the shorter version for a manual playtest.

The review contains 7,232 native frames across 32 selectable sequences, including the sampled fits, plus 24 independently timed APNG files. Only the representative start and stop, Guardian and roll exercises have separate APNGs. All 32 sequences can be stepped and played at either speed in the gallery.

## Reproduction

The following PowerShell commands run from the repository root. Use the installed Godot console and Python 3.14. The test replaces its own disposable evidence under `reviews/held_sea/4d1/proof`. Keep that subtree private and ignored. Each 60 Hz render pass needs GL. The 30 and 120 rate passes use headless fixed simulation scheduling. All three retain 60 physics ticks per second. Comparing input and state hashes tests deterministic simulation, independent of monitor refresh or audio playback. The traced portion covers the fights and marked ground exercises. The fitting and campaign portions have their own assertions.

```powershell
$exe = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
$py = "$env:LOCALAPPDATA\Programs\Python\Python314\python.exe"
$r = "reviews/held_sea/4d1/proof"
New-Item -ItemType Directory -Force -Path $r | Out-Null
foreach ($v in 0,1,2,3) {
    foreach ($hz in 30,60,120) {
        $engine = @('--headless')
        $flags = @('--trial',"--proof-$v","--rate$hz")
        if ($hz -eq 60) {
            $engine = @('--disable-vsync','--resolution','640x360','--audio-driver','Dummy')
            $flags += '--film'
            if ($v -in 1,2) { $flags += '--compact' }
        }
        & $exe @engine --path . --log-file "$pwd/$r/r${v}_${hz}.log" --fixed-fps $hz --script res://tests/trial_fights.gd --quit-after 18000 -- @flags
        if ($LASTEXITCODE) { throw "Failed variant $v at $hz" }
    }
}
& $py -I -B tools/godot/trial_review.py
```

[Packager](../tools/godot/trial_review.py) · [Viewer template](../tools/godot/trial_review.template) · [Original film log](../reviews/held_sea/4d1/proof/original_camera.log) · [Short C film log](../reviews/held_sea/4d1/proof/candidate_camera.log)

The initial A recording preceded addition of the separate fixed-distance control. The complete A assertions were repeated at all three rates. A final shorter C pickup re-recorded the marked floor after the half-pixel stance correction. The film writer records rendered PNGs. The packager reuses their compressed image data and changes presentation intervals only. The recording demonstrates simulated play. Hand comfort, input latency on physical hardware and subjective readability still need player review.
