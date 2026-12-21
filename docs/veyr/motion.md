# Project Cathedral · Veyr motion

The private [rehearsal book](../../reviews/held_sea/4d4/motion/index.html) includes 16 timed studies, opposite-facing stills against three walls, a draggable plain/diagnostic comparison, campaign stills and timing logs. It needs the adjacent private captures and the project's existing local sound library. The [working register](motion.json) covers the 192 assigned IDs. A staged GL verification describes the recorded condition. It does not constitute artistic sign-off.

## Open the rehearsal table

From the project root, use the executable in the existing Godot 4.8 installation.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
& $godot --path . res://scenes/tests/character_studio.tscn -- --trial --intake
& $godot --path . res://scenes/tests/veyr_motion.tscn -- --trial --intake
```

Choose one command. In Character Studio, use **F8** outside the playtest to carry a copy of the current ten-slot kit into the rehearsal table. The second command opens only the table. F8 or Escape returns to the original host with its choices intact, or closes a standalone table. No visual piece registers a new item, cost, skill, attack or save field.

| Key | Action |
|---|---|
| Left / Right | Browse the sixteen studies |
| Tab | Swap between equipment and spell at the same row |
| Space / R | Pause or resume / restart and play |
| Q / E | Freeze and step backward / forward |
| S | Toggle full and quarter speed |
| F | Change facing |
| B | Cycle light stone, dark gallery and furnace |
| Z | Inspect 1× or 2× |
| V | Suppress secondary airborne specks |
| X | Cycle the three full kits, five mixes, prisoner and imported selection |
| M | Mute or restore future cue dispatches |

Equipment studies begin in profile, brake across a facing change and enter the fitted action. The studio turn uses two profiles around a brake pose. The live actor has a separate head transition. Mask and weapon fittings clear the conflicting slot in the private copy. The shoulder wrap, apron and leg bindings are overlays on existing clothes. The final two weapons are visual rehearsals without combat results. Spell warnings are baked into each effect and survive the dust toggle. The caster, timing, progress, sound and backdrop remain inspectable at each cel.

## Editable plates

All nine new masters are in [art_source/veyr/motion](../../art_source/veyr/motion), with matching PNG and JSON in [assets/veyr/motion](../../assets/veyr/motion). They contain 632 timeline cels and 61 tags. The tag count includes stills, registration variants and held drawings. It is not a count of separate authored animations.

| Stem | Columns | Cels | Tags | Primary work |
|---|---:|---:|---:|---|
| seal | 10 | 10 | 3 | Cut bronze drum with 47 teeth, old impressions, cold channels, palm fill, resting print |
| linen | 8 | 32 | 4 | Mara whisper, mend and glance, distant linen comparison |
| fitting | 12 | 192 | 8 | Eight 24-cel gear branches on production sockets |
| rites | 10 | 160 | 8 | Eight 20-cel spells with independent silhouettes and cast timing |
| bench | 3 | 3 | 3 | Private rehearsal backgrounds |
| bite | 12 | 96 | 16 | Ground, strike, vial, guide, shield and hard-landing contact accents |
| acting | 8 | 80 | 10 | Paper, spindle, tally and taps, fingers, jaw, hood lamp and pickup details |
| stances | 9 | 27 | 5 | Bare-headed turn, prisoner glance, raker snag, foreshortened draw and exchange |
| sky_load | 8 | 32 | 4 | Distant worker, folded uniforms, narrow loading arch and return route |

The [Aseprite workshop](../../tools/aseprite/veyr_motion.lua) uses individually specified pixel stamps, silhouettes, trajectories and socket transformations. The hand, cheek guard, key, flame, bell, shard, grip and altered faces have explicit pixel contours. Architectural repeats, trajectories, selected body landmarks and keyed offsets use scripts. Mara's torso and the grate worker's base come from the established transparent exports. The studio samples the existing production actor and fits the added art around it. Originals remain available separately. No GUI repaint or custom voice recording is implied.

Keep the workshop separate from re-export. It refuses existing master names. A reviewed source file is canonical. For example, after a deliberate edit to the fitted pieces, re-export that single saved source with the matching column count, then run the ordinary Godot import. The inspector only reopens saved masters and checks their layers, guide cels, tag coverage, dimensions and timeline lengths.

```powershell
& powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File tools/export_art.ps1 -Asset veyr/motion/fitting -Columns 12 -ExportOnly
& 'C:\Program Files\Aseprite\Aseprite.exe' --batch --script-param "dir=$PWD\art_source\veyr\motion" --script "$PWD\tools\aseprite\check_veyr_motion.lua"
```

## What drives the live work

* [Seal](../../scripts/veyr/seal.gd) samples the existing binding, checkpoint, Mara speech, rescue, return and reply clocks. The lower palm plate sits at the measured hand contact. The warm imprint remains visible without haze.
* [Marks](../../scripts/veyr/marks.gd) tracks motion, equipped wrist, step count, dodge obstruction, flask consumption, canceled drink and paid landing damage. Its drawings and the actor accents read state. They do not seek new collision poses, change the length of an action or replay a cue. The short paper, spindle, tally and pipe gestures yield immediately to a conflicting pose. Reach is limited at the edge of the prompt.
* The watchman's second key pull is tighter. His lamp retains the authored bail. The raker draws in a snag on every third idle cycle, foreshortens the head when turning and exchanges the grips during the tell. The damaging row remains the return at cels 29–32. Rusk samples the existing loaded turn during the listening transition. A small jaw accent uses the four current speech windows. The flange, guide debris and projectile light observe the existing scale and release counters.

## Reproduction and evidence

From the project root, use the console executable and the local review folder. Use a different log name for each suite. The five tests below create disposable actors and do not load a personal save.

```powershell
$console = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
$folder = "$PWD\reviews\held_sea\4d4\motion"
New-Item -ItemType Directory -Force -Path $folder | Out-Null
foreach ($name in 'veyr_motion','veyr_live_motion','veyr_obstruction','veyr_windows','veyr_loader') {
    & $console --path . --resolution 640x360 --fixed-fps 60 --disable-vsync --audio-driver Dummy --log-file "$folder\$name.log" --script "res://tests/$name.gd" -- --trial --intake
}
```

* `veyr_motion` compares 352 fitted/effect cels with the real 56 px rig, captures 120 pose samples for all 15 forms and exercises F8 handoff and return. The actual GL mixer dispatched all 32 selected local cues to a dummy audio driver. The browser presentation independently uses example files from those event families. Physical listening and browser timing remain human checks.
* `veyr_live_motion` passed 45 checks in a staged GL trial. `campaign.json` records the capture tick, room, root, hero clip and story-gesture position for each still. Trial positioning, story interactions and the heavy-hit sample are scripted. Cinematic progression uses its ordinary clock.
* `veyr_obstruction` passed five checks, including a real metal-contact event against the closed cell and a blocked roll ending on its legal side. The blade is a test fixture.
* `veyr_windows` passed eight checks and wrote 210 fixed-root miss traces for seven hand choices, fifteen forms and both facings. The test populates each attack at its measured kit speed and samples the promoted attack routine in 60 Hz increments. The 14% field is the authored commit boundary. Readiness is calculated from the observed miss timer, without queuing a follow-up. This isolates the sweep. It does not prove a hit against each enemy or that each form can be entered from every stance.
* `count_places` passed 66 checks during integration, including contact cel 29, the inside safe lane and the one-time raker reward. All nine staged source, PNG and metadata hashes matched the reviewed project copies. Each imported PNG uses lossless compression and no mipmaps. Rehearsal and campaign nodes use nearest sampling.

The weapon rows follow `Forms.DATA` insertion order. The seven socket rows show empty hand, Keeper's Blade, shears, greatsword, knife, tine and cudgel. Outfit rows show three current sets, five mixes and the prisoner. The gait sheet is indexed in `pose_keys.json`. The raker sheet includes the occasional snag branch. Actor sheets use clip samples and omit unrelated live overlays. For campaign timing and camera context, inspect the native views alongside them.

* `veyr_loader` passed seven checks. The decorative rear hoist follows the eight-second service clock. A folded uniform bale rises after the worker releases it and steps clear. The worker's sole line, lintel and chain remain on the rear plane. Reduced motion holds the clear pose. The [32-frame GL sheet](../../reviews/held_sea/4d4/motion/loader.png) replaces the older shared haul for LIF-12. The doorway pairs predate this detail. The final continuous New Game film and [laptop runs](HANDOFF.md) include it.

## Remaining review

The worker silhouettes and Mara behind bars are the weakest small-scale comparisons. Inspect arm seating at the far edges of interaction ranges, the same-direction recoil on heavy hits, the latch-hook sweep, the short profile swap in studio, the faint first tooth contact and the card gesture at normal speed. The live turn draws new profiles for the bare head and keeps the existing helmet silhouettes. The plate tests cover timing and routing, not physical controller feel. The speech accents are timed expression changes and do not attempt phoneme synchronization.
