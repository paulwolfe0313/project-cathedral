# Lot 47 | Player art and contact

The Ninth Intake uses the [Version 4 poses](POSES_4D1.md) and 367 ms roll. A new campaign selects the prisoner parts when `intake.lot` is present and `intake.clothes` is absent. The locker releases the travel clothes. The Blade, Armor and Relic model and all previous item IDs are unchanged. The journal resolves its mannequin with the same wardrobe and equipped weapon as the actor. Old district characters retain their normal clothes.

## Editable sources

The three [new layered Aseprite masters](../art_source/characters/soldier/intake/) retain the 192 × 160 canvas, (96,104) foot origin and 19 pose anchors. The motion master has 258 cels, the forms master 128 and the Amber Vial 26. The same prisoner layers are present in every reel. In Aseprite the initial visibility shows the prisoner with wood for proofing. The runtime hides the weapon when the hand is empty. All weapons disappear during the four new interactions.

The head, patched linen and frayed hem, short trousers, sleeves, near and far hands, shins and bare feet are individually replaceable. The stubble, cold scalp, seam repairs, waist cord, wrapped grip, knuckles and light on the instep are small color clusters. Check them at 1× against both pale water and ironwork. The forward hand occludes the grip. On turns the cudgel can pass into the far stack. Tip6 stores the point on the painted knot. The [24 px inventory icon](../art_source/ui/intake/cudgel.aseprite) keeps separate wood and binding layers. Existing UI atlas indices remain fixed.

These are script-assisted original pixel drawings. [The Lua drawing pass](../tools/aseprite/hero/lot_47.lua) defines pixel masks, asymmetric light and shadow clusters, new pose tracks, twist and cloth lag, plus dedicated attack bearings. The existing drawing tools generate contours, joint-relative limb pixels, pose registration and the repetitive cels. Most base poses reuse the 4D.1 timing and skeleton. An inspection pass exposed a palm gap during the roll and a held weapon during interactions. The final new masters resolve both. Further edits belong in the saved masters. Never run the creator over an existing document.

### Re-export

From the repository root, use the existing PowerShell exporters. These commands read the edited masters and update the [matching assets](../assets/characters/soldier/intake/).

```powershell
.\tools\export_soldier.ps1 -Intake -ExportOnly
.\tools\export_art.ps1 -Asset ui/intake/cudgel -Columns 1 -ExportOnly
```

Run the usual Godot headless import once afterward. Keep the lossless imports, nearest player filtering, 16-column sheets and untrimmed marker coordinates. Production loads the three parts atlases and rig JSON files. The untrimmed sheets, Vigil and Warden composites are references. No gameplay path requires review media. The four-way laboratory keeps its own original and trial rigs. A repeat intake export produced the same SHA-256 hashes for all 37 files including master, metadata and import files.

## Actions

Hand guides are measured in native pixels from the foot origin while facing right. Flip X to face left. Each action spans eight cels. The table shows the fifth cel, when the fingers meet the prop. The room owns target alignment, rewards and door timing.

| Tag | Duration | Main grip | Read |
|---|---:|---:|---|
| keys | 800 ms | (30, −12) | Sink, reach through the bars, lift the key bow |
| unlock | 600 ms | (26, −27) | Lean in, twist the teeth and drop the wrist |
| take | 500 ms | (21, −8) | Brace and retrieve from floor level |
| palm | 1,000 ms | (25, −24) | Spread fingers, hold the rim and recover |

## Warden’s Cudgel

At base attributes the ash weapon has 17 power, 1.05 speed, 1.36 poise scaling and 46 px nominal reach. The striking segment is the outer eight pixels or 45% of the visible length, whichever is smaller, with a three-pixel radius. The normal form bounds still limit the segment. Cover is checked from the body and along the striking end. A missed heavy has an extra 55 ms of commitment. A plain first light takes about 247 ms, the basic heavy about 529 ms after release, and the roll counter about 277 ms before other modifiers. The airborne blade extension is disabled for wood.

An empty hand uses the actual main-grip point with four pixels of padding inside the attack bounds. It has no edge or tip. Changing the weapon during a paused attack clears contact and retains the remaining lock time to prevent the old weapon’s damage carrying to a different grip. Neither wood nor fists produce the steel trail.

| Input | Form | Wood action |
|---|---|---|
| Light | cross | Quick short side blow |
| Light, light | return | Rebound across the front |
| Light, light, light | thrust | Drive the knot forward |
| Light, heavy | rake | Sweep low into guard |
| Light, light, heavy | judgement | Finish with a high slam |
| Heavy | heavy | Raise and drop the club. Hold for more force and cost |
| Heavy, early light | reprise | Snap the head back across the body |
| Heavy, heavy | sundering | Follow with a committed guard break |
| Sprint, light | running_cut | Moving swipe |
| Sprint, heavy | pierce | Forward rush with the end leading |
| Roll, light | counter | Low catch into a rising backhand |
| Up, light | rise | Lift into a target above |
| Air, light | air_cut | Across the body in flight |
| Air, heavy or down and light | plunge | Drive down toward a grounded target |
| Critical at opening | mercy | Short planted finishing blow |

## Review

Open Character Studio with F6. Keys 1–3 still select the old outfits and M cycles the five mixed looks. At 56 px press 4 for the barefoot prisoner or 5 for wood. The ten fitting slots accept the new independent pieces. G shows geometry, J sockets, F reverses facing and P enters a save-free district test. The old 48 and 64 px references have no new prisoner or wood cels and fall back to base parts for those choices.

Run [lot_47.gd](../tests/lot_47.gd) through Godot 4.8 with `--headless --fixed-fps 60 --script res://tests/lot_47.gd -- --trial --intake --pose-sheets`. For native stills, run with a graphical display and add `--capture-lot` after the user flags. The fixture sets the save path to an empty string before the session enters the tree. It positions actors for individual checks and calls the live interactions. The facing sweep samples live controller clips. The practice light, roll, counter, heavy and sip use simulated controls at 60 physics ticks per second.

The headless and GL Compatibility passes each completed 81 checks including the two optional sheet checks. The unchanged legacy Character Studio suite passed 69 checks. The Vesper suite passed 37, including an explicit rejection of a cudgel injected into a v1 snapshot. These are overlapping reruns when included in the full regression tally.

- In both facings, the 380 previous reel cels × eight prior looks matched the previous packed layers pixel for pixel. All 412 Lot 47 cels recomposed to the new Aseprite sheets. The fourteen roll cels have a grounded silhouette without the weapon.
- The suite checks each contact guide, all fifteen forms wielding wood in both directions, no handle or unarmed ghost hits, equipment changes, hit response, the sip boundary, old and new looks and studio controls. It also checks one identical blow against the watchman in open space and behind the closed east barrier.
- Private outputs live under `reviews/held_sea/4d2/lot/`. Inspect `looks.png` for the nine outfits and `native.png` for key handling, stance, strike and counter poses. The 640 × 360 gameplay stills include the two journals, key, bolt, Mara, pickup, vial before and after, font, roll, the F7 guides with effects off and a clean strike with effects on. These are staged action samples. Continuous traversal and physical controller feel need separate playtesting.
