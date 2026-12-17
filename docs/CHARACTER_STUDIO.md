# The Wanderer | Character Studio

**Phase 3A review candidate.** The [studio](../scenes/tests/character_studio.tscn) runs separately with F6. F5 still launches [The Held Sea](../scenes/demo/pilgrimage.tscn). The studio has no player save path. The proposed hero and item IDs are local to this study. Approval is pending for the design, scale and animation work.

## Review at native scale first

Press Tab twice for Scale, then B twice for Hollow Nave and again for Wax Market. The left figure uses the Phase 2 drawing code on a grounded idle reference. The three new figures are drawn at one texture pixel per world pixel. Switch to Fitting to inspect individual pieces.

| Key | Function |
|---|---|
| Tab | Cycle Lineup, Fitting, Scale and Mixes |
| 1, 2, 3 | Dress in the Wanderer, Iron Vigil or Cathedral Warden outfit |
| M | Cycle through all five mixed outfits |
| W / S | Move between ten equipment slots |
| A / D | Cycle the selected component including its base or empty state |
| Space | Take off the selection or restore the previous choice |
| X | Isolate or restore the selected piece. Rings use inventory artwork. Select a nonempty slot to see a piece. |
| B | Charcoal, neutral slate, Nave or Market |
| F | Reverse the full assembly, including the weapon grip and marker positions |
| [ and ] | Cycle the 48, 56 and 64 pixel studies |
| Z | Enter Fitting, then cycle 1×, 2×, 4× and 8×. Lineup is a separate 3× view. |
| Arrows / Home | Pan the fitting view or recenter it. At 8× only part of the body fits in 360 pixels. |
| L / N | Pause or resume idle, or step to the next cel |
| G / J | Toggle geometry with points, or toggle attachment points independently |
| V | Toggle the blade study pose. The orange line in inspection is a guide. Only active frames deal damage in play. |
| P | Start a fresh disposable test run or return to the studio. Market starts at the eastern entrance. Other backgrounds start at the Nave font. |
| F1 | Open or close keyboard help |

Play uses the [Phase 2 controls](PLAYTEST.md) for movement, jumping, ladders, drops, interaction, attacks and dodging. G, J and 1–3 also work during play. P returns to inspection from any state. Journal and pause shortcuts in live play also return to the studio. Choose mixed outfits in Fitting before pressing P. The test run uses the existing controller, timing, enemies and rooms. Directional weapons rotate about the hand, while the body holds its standing art during movement and actions. The new full-body animation library is deliberately deferred.

## Scale decision

The original art has approximately 47 pixels of standing silhouette including the plume and an 18 × 38 physical body. The new studies use a 192 × 160 RGBA canvas, a shared foot origin at (96, 104) and six idle cels. Body heights are measured from the uncovered crown to the planted sole in the first cel. A small rise during inhalation is intentional.

| Study | Viewport height | Base physical body | Observation |
|---|---:|---:|---|
| [48](../art_source/characters/soldier/wanderer_48.aseprite) | 13.3% | 14 × 46 | Most room to read the next landing. Smaller face, knuckles and rivets merge quickly. |
| [56](../art_source/characters/soldier/wanderer_56.aseprite) | 15.6% | 16 × 54 | Recommended. The eight-pixel head, angled knees, hand wraps and metal edges remain legible beside a low platform. |
| [64](../art_source/characters/soldier/wanderer_64.aseprite) | 17.8% | 18 × 62 | Strongest facial detail. The helm approaches the underside of low Market ledges. |

The proposed identity uses a short burgundy neck wrap, a torn strip on the belt and a travel-worn diagonal harness. A similar diagonal becomes an iron fastening and then a gilded rib on the plate. The upper ridge of the closed helmet echoes a pointed arch. The starting figure carries a levy sword with no helmet or shoulder plates. The three grids share hand-authored pixel patterns. Grid-specific seam rows, blade lengths, profile pixels and joint positions are in [layout](../tools/aseprite/hero/layout.lua) and [source construction](../tools/aseprite/hero/create_soldier.lua). Each finished master is independent and editable.

## Editing a set in Aseprite

1. Open the approved height under [art_source/characters/soldier](../art_source/characters/soldier). Work from the saved master. The one-time constructor refuses to overwrite a master. Re-export does not invoke it. The editable files are visible to Git and excluded from Godot's import scan by the original `art_source/.gdignore`.
2. Expand the numbered groups. From back to front these hold the future cloak placeholder, far arm, far leg and boot, near leg and boot, neck, head and hair, clothing or cuirass, belt, off hand, weapon, near sleeve and gauntlet, amulets, inventory icons and hidden guides. The far and near arm layers deliberately straddle the torso. Keep the default Wanderer visible for the ordinary composite export.
3. The stable layer convention is `slot_number_description`. Examples include `head_0_hair`, `head_2_vault` and `arms_2_gauntlet`. All rows sharing an ID are one equipment choice. To preview a choice in Aseprite, hide the other IDs for that slot across both near and far groups. Leave `body_0` visible. The renderer applies this selection automatically.
4. For a new piece duplicate its corresponding layers, pick an unused ID in the same slot and draw only that component. Add its display name at the same index in [regalia](../scripts/player/soldier/regalia.gd). Supply every participating cel. Use light from above, compact steel edges, short cloth-fold clusters and darker contact shadows. Draw contact shading and highlights under the same slot ID as their owner.
5. Coverage currently uses whole-part replacement. A closed helm suppresses both face and hair. Arm equipment replaces both sleeves and both wrapped hands. Boot replacement leaves both thigh components intact. The belt and neck persist. An open visor that needs selected face pixels should include that local patch or gain a dedicated submask before adoption. Avoid painting complete outfits into every layer.
6. Every slot has the same frame sequence and canvas. To add a pose, duplicate a complete frame across all layers, set the duration and assign a forward tag. Show the hidden guide group, including `Anatomy_reference` and `Sockets`. Move each color-coded socket pixel with its own anatomical landmark. Preserve its color, including the blue channel carrying its ID. Keep the origin and planted feet stable. The 19 markers cover head, neck, both shoulders, elbows, wrists, grips, sternum, waist, knees, ankles, feet and origin. Hide the guides again before saving.
7. The layer hierarchy defines default depth. A per-cel Z-index adjusts depth within the flattened sequence on a particular frame. Check both facings in Godot after moving an arm across the torso. Exported weapon tips currently use the farthest right painted column of a right-facing blade. Future reversed grips, backswings and non-blade weapons need explicit tip markers before their contact poses are added.

## Export and playback

Run from the project root with the installed applications. The script reopens each saved master, derives its visible six-column sheet using the existing [torch exporter](../tools/export_art.ps1), packs its hidden alternatives in [Aseprite Lua](../tools/aseprite/hero/pack_soldier.lua), then imports through the Godot console. Use `-ExportOnly` to defer import. No plug-in is required.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_soldier.ps1
$ase = 'C:\Program Files\Aseprite\Aseprite.exe'
& $ase -b --script-param "root=$((Get-Location).Path)" --script .\tools\aseprite\hero\check_soldier.lua
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --fixed-fps 60 --script res://tests/hero_studio.gd
& $godot --path . --script res://tools/godot/character_plates.gd
```

The [export directory](../assets/characters/soldier) contains the transparent Wanderer, Vigil and Warden reference sheets for each scale. Each strip is 1152 × 160. The original sheet JSON contains frame durations and tags. The matching `_parts.png` packs unique cropped cels with padding. `_rig.json` restores their exact canvas positions, stable identifiers, per-pose order, sockets and blade tips. The renderer draws the requested regions from one atlas with nearest sampling. Shared pixel blocks are stored once per atlas. All three tier composites serve as visual checks. The runtime loads the atlas and rig.

The [renderer](../scripts/player/soldier/soldier_art.gd) supports named clip selection, per-frame timing, looping and one-shots. Only idle is authored here. Before adding hundreds of poses, partition large atlases by clip family, export the rig JSON with the game package, and expand the six-frame fixtures to check each clip. Keep the action clock authoritative for attack windows. Check a first contact and recovery pose against an actual weapon before commissioning variants.

## Contact, inventory and isolation

The [test actor](../scripts/player/soldier/fitting_actor.gd) gets its own physical shape. Green shows that body. Red shows head, torso and the lower region with a pelvis and articulated thigh and shin segments. Orange follows the grip-to-tip segment, blue marks the foot pivot and yellow shows the attachment points. Weapon hits use a padded edge inside the existing 30–63% attack window. Decorative ridges, shield, hair and toe extensions grant no extra vulnerability or damage multiplier. The [geometry helpers](../scripts/player/soldier/soldier_rig.gd) can consume different per-frame markers. Future crouch, climbing and roll poses will need their own review.

The loadout slots are head, chest, arms, legs, boots, main hand, off hand, left and right rings, and amulet. The final three provide test-only bonuses. Copper rings add 5 HP each and signets add 5 stamina each. The Vow increases stamina recovery by 2 per second. The Reliquary adds 6 healing per flask. Shields are visual samples. Armor and blade selection do not revise Phase 2 balance values.

The studio injects an empty save path before attaching the game to the tree. It does not use Continue or migrate inventory. [Automated checks](../tests/hero_studio.gd) compare assembled cels against exported pixels and test pose geometry, movement, contacts and slot behavior. The Aseprite checker checks connected silhouettes across 243 armor choices, six idle frames and three scales. Neither system can approve artistic quality. The original startup path, camera and renderer remain in place.
