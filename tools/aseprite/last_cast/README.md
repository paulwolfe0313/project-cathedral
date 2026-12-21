# Last Prisoner · the two escorts

OP-03 and OP-04 are original 2D Aseprite actors. The sources under `art_source/characters/last_cast/` are canonical. The live renderer is `scripts/last/cast.gd`. The guard and the player share the same ash, grip, cord and pale nick through `baton.lua`. The hero's own attack anchors determine his reach.

## Art and timing

Each frame occupies a transparent untrimmed 192 × 160 canvas. The foot pivot is at 96,104. Each actor has 12 layers, including editable hidden Pivots. The projection uses the existing 56 px character scale. The hood peaks a few pixels above the guard. The 12-column pages use transparent margins, nearest filtering, lossless compression and no mipmaps.

* The Masked Man has 38 timeline cels and four tags. Walk the violet hem on a slower beat than the guard's. The signet clasp, long pale beak, separate lens, dark strap and pointing glove hold the silhouette through the order. Keep the hidden identity out of captions.
* The Collection Guard has 172 timeline cels and 15 tags. Let the visible cap, red scarf, stitched crown, dark quilt, belt hook, wrapped ash and swinging iron identify the same actor from his first step to his final breath cycle. Finish `turn` before reversing the live facing. `unlock` reaches the wicket at x +20, y −28 in its rightward projection. `reach` has an open glove. The check, retreat, approaching foot, short stop, hurt and collapse are timed separately.
* The 64-tick strike has individual danger cels from ticks 27 through 33. The first three show the descent and the middle reaches +47,−30. The last three lower the rounded end to +43,−22. Pass the action's own normalized elapsed fraction to both drawing and contacts. Grip and tip are tracked separately. The actor node owns action eligibility and any actual damage.
* Interrupt high preparation with `hurt_high`, a rear strike with `hurt_rear` and a lower interruption with `hurt`. These three visual tags settle in 24 ticks. The actor can regain control earlier. `fall` lets the club leave the wrist and land independently. `down` and `empty` share the breathing and ground contour. The second drops both the key ring and loose stick from the drawing and leaves the hook intact.

The drawings use authored key positions, exposure timings, pixel grids for small features and programmable ink and cloth routines on separate Aseprite layers. Cycles vary knee bend, foot lift, grips, eye and shoulder direction, secondary key swing and drape. No purchased artwork was used. The first inspection revealed a short beak in three-quarter views, a hem too close to the ankle, a key ring dipping beneath the tread during collapse and a baton direction jump on the turn. The accepted revision reworks all four and adds two recoil directions. Inspect the paired `a2` and `readback` sheets under `reviews/held_sea/4d5/cast/`.

## Re-export after hand edits

Never run the authoring pass on production sources. `build.lua` refuses an occupied master destination. It is for fresh private experiments only. After editing a saved master in Aseprite, re-export it with the other actor from the checkout root.

```powershell
& .\tools\aseprite\last_cast\rebuild.ps1
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
$proof = "$PWD\reviews\held_sea\4d5\cast"
& $godot --headless --path . --log-file "$proof\import.log" --import
& .\tools\aseprite\last_cast\rebuild.ps1 -CheckOnly
& $godot --path . --resolution 640x360 --audio-driver Dummy --log-file "$proof\check_opengl.log" --script res://tests/last_cast.gd -- --trial --intake
```

`review.lua` opens both saved masters, rebuilds the timing and anchor JSON and saves native contact sheets. `pivots.lua` lists the 19 pin colors. Each anchor is a single hidden pixel. Move the existing pixel intact so its alpha retains the correction used where pins coincide. Keep tag order contiguous and do not add blank cels. The project exporter and a separate staging export must match byte for byte. The test also checks that the contact markers are on painted cells and that the released baton disappears after search. The contact boards use scripted sample poses and never load a session.
