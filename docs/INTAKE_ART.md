# Ninth Intake · Art, light and staging

The [wing](../scripts/intake/wing.gd) draws the prison in world pixels. [Intake](../scripts/intake/intake.gd) owns the route, movement, interactions and durable facts. In particular a moving bridge is scenery until the controller installs its floor. A clock or sprite frame alone never awards a pickup, protects an actor or opens a passage.

## The five source sheets

The [editable sources](../art_source/environment/intake) and [published PNGs with JSON and import settings](../assets/environment/intake) use the same stems. Keep the guides hidden at export. Dimensions and layer counts include hidden registration layers.

| Master | Canvas and layers | What to edit |
| --- | --- | --- |
| `ninth` | 2240 × 1000, 20 layers | Both upper landings and their bearing stone, stairs, two reliefs, ledger desks, wash trough, open well, basin, cracked glass and the sally port. The hard ground rows are 302 and 920. |
| `beyond` | 960 × 500, 8 layers | The overhead sea, Veyr, the supporting wall, inhabited galleries, light and distance haze. The wall horizon is on row 253. |
| `rigging` | 640 × 384, 10 layers | A cutout page. The truss occupies the first 300 columns at the top, with tread contact on row 8. Its lower-left figures are Edrin and the fallen guard. Edit the hands, signet, props, prisoner clothes on the line, pulls and penumbras here. The hidden guide is named Registry. |
| `returns` | 640 × 256, 10 layers | Details drawn after the first native review, including the masonry cover pier, Odran’s profile, the people below his arms, key bow, drain outlets, stair wear and passage sign. Some alternate details remain available on the page, including an unused half-vault. |
| `mara` | 64 × 64, 6 layers, 18 cels in each | Sole pivot (32,60), palms and contact soles on a hidden layer. The idle, service walk and shutter pull occupy frames 1–4, 5–12 and 13–18 respectively. Each frame lasts 250, 42 or 120 ms in its corresponding tag. The runtime uses the complete shutter transition to pace the pull. |

[The Lua drawing workshop](../tools/aseprite/intake.lua) was the drawing interface for these originals. It creates layers and cels inside Aseprite, drawing pixel maps, masks, polygons and ordered clusters. Mara has explicit brow, hem, knee, ankle, elbow and hand positions per pose. The two facings share reflected poses. The profile stamp, cuffs and some cloth shapes are reused. Edrin and the fallen guard are stationary cutouts. The ring stays fixed while the reflected glint, key bow, chain, bolt, hinged door and light change independently. The faces, hands, relief, lettering, stair sections, ornaments and stamp patterns were specified directly. Repeated masonry, cloud bands, tower spacing, window details and salt wear use deterministic construction and variation. All image sources were drawn locally.

### Republishing an edit

Save a reviewed master in Aseprite. For a one-sheet update, put just its stem in the array. The project exporter reads the saved file and keeps untouched outputs if the hashes match.

```powershell
foreach ($stem in 'ninth','beyond','rigging','returns','mara') {
    & .\tools\export_art.ps1 -Asset "environment/intake/$stem" -Columns 18 -ExportOnly
}
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --import -- --trial --intake
& $godot --headless --path . --script res://tests/intake_art.gd -- --trial --intake
```

The workshop refuses existing destinations. It is construction history. Re-export from the saved masters. The four static page tags each span a single cel. The runtime crops their regions directly. Preserve untrimmed origins and use nearest filtering, lossless compression and no mipmaps. Test a changed region against every use in the wing, including both clock directions for reversible actions.

## Native review

At 640 × 360 the lettered stone, amber lamp and near hand read across the open gap. The bridge takes up slack before the counterweights fall. Two differently timed responses loosen dust above the deck. The shutter follows Mara’s actual arrival. At the dry recess the bead, worn rim, hand and small active mark remain readable with secondary effects disabled. The wet steps and the washhouse pressure pulse are local to this room.

The moving lantern follows the watchman's authored hand coordinates. Layered amber textures tint stone, metal and the foreground. Shielding the lantern reduces the light. The pier has a persistent back and a foreground face that fades near the play lane. These are painted light effects. They approximate occlusion without tracing rays. The walk cycle follows time and the same cels carry Mara between the stair landings. Judge her treads and the pull cadence in motion. The hanging sleeves and practice cloth respond by offsetting cut strips. The intake plates and marks rely on their authored scale.

The first native inspection found a face overlap at Mara’s lock, a spare arch floating beside a stair, crossed chains in a light sample and weak support detail at the crossing. Mara now takes a short step back, the arch is omitted, the light sample is clear, and a new relief and full masonry return support the crossing.

For a diagnostic comparison, hide the hero art, watchman and HUD in a trial and set `intake.wing.actor_free` true. Static remains and pickups stay visible. [The private review folder](../reviews/held_sea/4d2/wing) contains `trial_current.png` and the `trial_silhouette_*.png` set covering cells, steps, washhouse, shrine, gallery, exit and return. These composition checks repositioned the camera and actors in a disposable campaign. They are separate from the live route footage.

Five saved originals reopened with hidden guides. All 15 source and published PNG/JSON hashes matched after re-export. The [art checks](../tests/intake_art.gd) passed 25 of 25, including imported page sizes, export grids, distinct cels, sole height, timing and guide exclusion. GL Compatibility rendered the campaign room at native scale with no script errors in the final composition pass.
