# Phase 4D.1 | The Wanderer’s trial reels

For this comparison the ordinary 56 px animation sheets remain the control. The [trial masters](../art_source/characters/soldier/trial/) contain 380 cels in three editable documents. All 19 anatomical and equipment anchors are relative to (96,104) on the existing 192 × 160 grid. The [trial exports](../assets/characters/soldier/trial/) include untrimmed 16-column sheets, Aseprite JSON, two additional armor references, packed parts and rig metadata per reel. The 48 and 64 px studies remain unchanged.

| Source | Timeline | Use |
|---|---:|---|
| [motion_56](../art_source/characters/soldier/trial/motion_56.aseprite) | 226 cels, 24 tags | Six existing breathing cels with revised weapon carriage, revised body and sword poses, three appended tags |
| [blade_forms](../art_source/characters/soldier/trial/blade_forms.aseprite) | 128 cels, 8 tags | Secondary forms, 16 cels each |
| [amber_vial](../art_source/characters/soldier/trial/amber_vial.aseprite) | 26 cels, 1 tag | Live 56 px healing action, 50 ms per cel |

The old six-pose drink study survives in motion_56 for index compatibility. The 56 px game and studio select amber_vial instead. The nominal roll timeline stays 320 ms in the master for direct comparison. Additional timing experiments belong to the controller.

## Ground contact

The original Wanderer’s body gap in pixels from poses 1 through 14 measured **0, 0, 1, 3, 5, 7, 13, 17, 4, 0, 0, 0, 0, 0**. The largest gap was one cel later than the initial concern. In the trial it measured **zero at each pose**, also for both armor sets and the five mixed looks. Minimum clearance for the five weapon layers including their pommels was two pixels. The first redraw exposed a pommel touching the ruler during the hand plant. Moving the wrist up on cels 3 and 4 fixed this before publication.

The ruler uses the tight pixel bounds of the selected arm, hand, boot, leg, torso and head layers, excluding hair, loose cowl, ribbon, weapon, shield and effects. Visual inspection of the body is still necessary. Follow the planted foot into the free palm, then the outside arm on 5–6, round back on 7–9, low hip and catching boot on 10, and loaded leg on 11–14. A zero gap alone cannot measure how convincing the transfer of weight feels.

## Pose review

The following observations come from the native pose sheets and the source tracks. The automated result for every row was matching cel timing, five valid painted tip anchors and exact packed reconstruction of all three base tiers. Use the live play traces separately to judge input and contact.

| Action | Observed constraint and treatment |
|---|---|
| idle | Keep the approved six-cel breath. Blade point now settles with the wrist. |
| step, walk, run | Keep existing footfall coordinates for distance sampling. Change the shoulder rotation, free elbow, head counter-motion and trailing cloth with effort. |
| brake | Previously the gait could land directly in idle. Three new cels load the extended leg, settle low and stand. |
| jump, apex, fall, land | Distinguish takeoff gaze, crest, falling gaze and compression. The ribbon lifts in descent before settling on landing. |
| ladder | Retain the back view and alternating grips. Move the weapon behind the shoulder and swing the cloth. |
| grip | Replace the reused ladder pose with four overhead holds around a fixed midpoint 58 px above the foot origin. |
| interact | Three new cels follow the outward hand, full reach and relaxed return. |
| roll | Redraw the fourteen hip paths, load-bearing contour, tucked head, knees, feet, hands and cloth. See contact results above. |
| hurt, death | Brace the rear foot in hurt. Change head pitch with knockback and collapse. Keep the held final body and return to the original stance on respawn. |
| drink | Bring the elbow up with the bottle, wrap fingers around it and show a two-cel throat beat beginning at cel 15. Retain original lift, lip contact and return timing. |
| charge, heavy | Bring the far hand to the hilt. Reserve the deepest forward lean for weight past contact. |
| cross, return | Contrast opposing windups, release and return angles. The free arm counters the weapon shoulder. |
| thrust | Keep the near-level point as the arm extends and bring the ribs back before the sword drops. |
| rise | Keep the short vertical line to avoid sweeping beyond the intended overhead lane. |
| plunge, air_cut | Break the planted silhouette with separate knees and the free arm raised back. |
| rake, reprise | Separate low preparation and high return from straight thrusts. Reduce forward tilt as the hand draws back. |
| judgement, sundering | Brace the hilt, turn the pelvis against the shoulders and carry the shoulders through recovery. |
| running_cut, pierce | Retain the forward step. Give the cut an overtravel arc and keep the point supported from behind during the long lunge. |
| counter | Preserve the low first pose and open the arm upward out of the crouch. |
| mercy | Retain an extended guarded point and let the free arm pull back against the finishing line. |

Keeper’s Blade carries a silver bevel, Wick Shears a second jaw and pivot, Sluice Greatsword a wide square section and marked brass edge, Tally Knife a short raised bevel and Mirror Tine an asymmetric open fork. Their separate weapon layers use different handle lengths, projected angles and tip markers. The common hand joint allows the ten fitting slots to remain independent. Unarmed assembly omits weapon layers. The long weapons share the body’s release poses and have individual blade and grip art. A separate full-body reel for each weapon would require another pass.

## What was authored and automated

The [trial Lua score](../tools/aseprite/hero/trial_motion.lua) defines the tuck silhouettes, new actions, hand and limb coordinates, lighting accents, secondary motion, five blade shapes and move-specific changes. The [existing construction tools](../tools/aseprite/hero/create_motion.lua) reuse the original local pose tracks and individual armor panels. Lua rasterizes tapered limbs, joint overlaps, material ramps, strap marks, cloth and weapon masks into separate editable cels. Intermediate poses for the eight extended blade forms still use the existing keyed interpolation. This workflow combines individually authored poses and native inspection with scripted pixel drawing. The frame count includes interpolated and reused poses.

Re-export saved editions from the checkout with the following command. The exporter never calls the authoring script.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_soldier.ps1 -Trial
```

After import, run the isolated art checks. Omit `--pose-sheets` to skip local review output.

```powershell
$godot="$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --script res://tests/trial_poses.gd -- --trial --pose-sheets
```

[The art suite](../tests/trial_poses.gd) passed 25 checks, including 1,900 painted tip anchors, all three packed reference sets, roll clearance, tag ranges, and head coverage in mirrored and unmirrored composites for eight looks. The repeated export preserved all 21 source and published file hashes. Git diff against HEAD was empty for tracked soldier masters and exports. Local evidence is in `reviews/held_sea/4d1/poses/`. Use `before_roll.png` beside `roll.png`, `roll_floor.csv` for exact gaps, `weapons.png` for six loadouts, and `looks.png` for fitting silhouettes. The [native pose sheet reader](../tools/aseprite/hero/pose_review.lua) uses the visible Aseprite layer state. Its horizontal line marks the first pixel below the soles.
