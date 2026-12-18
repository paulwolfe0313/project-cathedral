# Motion review | The Held Sea

> **4D.2** · Version 4, 22 ticks at 60 Hz, is now the campaign default. Read [Lot 47](LOT_47.md) and [the physical crossing rules](WATCHMAN.md#collision-rules). The earlier comparison below is retained for reference.

> **4D.1 comparison** · [Combat Review](COMBAT_REVIEW_4D1.md) isolates the revised 56 px reels, enemy pages, foot plants, dodge clocks, hit sampling, buffered inputs and miss recovery in a trial. The controls below describe the original. [Pose notes](POSES_4D1.md) and [recordings](PROOF_4D1.md) distinguish authored changes and measured outcomes.

> **Phase 3D** · [Blade forms](../art_source/characters/soldier/blade_forms.aseprite) adds eight 16-frame tags to the same 56 px rig. See [attack keys](../tools/aseprite/hero/forms.lua), [playback and contact rules](VESPER.md) and [recordings](../reviews/phase_4a/index.html#combat).

> **Phase 3C** · [Enemy Studio and the Amber Vial](ENEMY_STUDIO.md) supersede the earlier drinking, enemy and timing notes. The original 56 px movement and sword masters remain the production reference.

## Play and inspect

F5 starts [Pilgrimage](../scenes/demo/pilgrimage.tscn). Enter or Xbox A selects the highlighted option. **New Game in an ordinary launch can replace the active slot.** For a disposable run, pass `-- --trial` after the engine arguments. This sets the save path to an empty string before the title loads. Check the window title for “No saves”. The [controls guide](PLAYTEST.md) lists the existing bindings. Use K to suppress impact particles, damage numbers, hit tints, charge glow and camera shake. Combat hit-stop, dangerous projectiles and enemy warnings stay readable. The former generic arc has been removed.

Run [Character Studio](../scenes/tests/character_studio.tscn) with F6. It opens on the three walking kits. Press period or comma for another tag. T switches between full and quarter speed, L pauses, N advances and Shift+N reverses a frame. F mirrors the whole kit. The heading shows local frame, frame count, phase and contact. Use V for a frozen cross-cut. G toggles geometry and J toggles sockets. Amber marks live steel, muted blue an inactive edge. Use 1–3 or M, then W/S and A/D for individual equipment. Press Z for zoom and the arrows to pan oversized poses. P starts a disposable run at 56 px or returns to inspection. See [the full fitting guide](CHARACTER_STUDIO.md).

## Poses and contact

The [editable motion set](../art_source/characters/soldier/motion_56.aseprite) begins with the six approved standing cels. The other 210 cels are drawn on the same 192 × 160 grid with the foot origin at (96, 104). The [pose score](../tools/aseprite/hero/poses.lua) controls spine pitch, shoulder turn, pelvis, foot plants, joint paths, sword direction, projection and delayed cloth. The [one-time constructor](../tools/aseprite/hero/create_motion.lua) reads the saved idle, reuses its material panels and draws articulated limbs, back views, equipment, guides and blades. It refuses an existing target. The saved master is the editing source. Re-export never invokes the constructor.

[Keeper](../scripts/player/keeper.gd) owns velocity, facing, action budgets, recovery, interruptions and damage. [MotionActor](../scripts/player/soldier/motion_actor.gd) extends it for the live scene. [FittingActor](../scripts/player/soldier/fitting_actor.gd) inherits that path with local inventory and test equipment. [SoldierArt](../scripts/player/soldier/soldier_art.gd) seeks a tag by cumulative duration. Live art never advances an independent process clock. Studio supplies one shared inspection phase and keeps it through equipment and facing changes.

| Input or controller state | Pose and sampling rule |
|---|---|
| Ground travel | Alt step at 73 px/s, ordinary walk at 143, Shift sprint at 230. Actual horizontal displacement after collision advances a 40, 56 or 80 px stride. The nearest of 20 samples supplies both legs. Correct only the support leg for the remaining pixel rounding during stance. Reverse the phase on a turn. Zero motion at a wall selects idle. |
| Air and ladder | Vertical velocity selects jump, apex and fall. Ground contact adds up to 150 ms of compression, shorter while moving. Signed vertical displacement advances ladder poses in either direction and holds still on a rung. |
| Roll, hit, death | Roll follows the 320 ms timer. A valid hit cancels the edge and selects hurt. Death follows the session transition and holds its last frame until respawn. |
| Charge and flask | The 770 ms charge can use traveling support feet. The 56 px Vial action plants the feet for 1.30 s by default. Cel 15 restores health and consumes one charge. |
| Light chain | Cross-cut, return cut, thrust. Nominal actions last 276, 276 and 370 ms divided by attack speed. |
| Heavy, up and aerial | The heavy release lasts 510 ms before speed modifiers. Up selects rise. Down in air selects plunge. Neutral airborne strikes share the air cut. The same directional rules apply to heavy variants. |

On each strike tick the controller decrements its timer, samples the pose **before** contact and uses the original inclusive 30–63% window. The live weapon check intersects the target with the existing direction and reach box, then tests the painted edge with 1.5 px padding. The per-strike target dictionary prevents repeats. Selection of a clip never opens a damage window. Separate environmental triggers retain the existing reach and proximity rules. Bare hands retain the demo's original box. No change to damage, combo windows, invulnerability or AI clocks.

[SoldierRig](../scripts/player/soldier/soldier_rig.gd) keeps the 16 × 54 movement body fixed. Incoming areas follow anatomy and exclude cosmetic extensions. A turned torso replaces the breastplate with the back surface. The rear depth group carries far equipment, and the foreground glove covers the grip. Hidden socket planes preserve all 19 markers even if two coincide. Each moving blade has a dedicated tip guide. The inventory uses the Wanderer, Vigil and Warden for unarmored, coat and plate. Keeper's Blade uses the levy sword, Wick Shears the steel silhouette, Sluice Greatsword and Mirror Tine the Vesper silhouette. Tally Knife has a shorter fourth blade. Reach differences adjust the grip-relative horizontal projection and contact tip together. The ten-slot fitting inventory, jewelry bonuses and two shields remain local to Studio. Shields have no guard action.

## Archived Phase 3B enemy pass

The [original Sentinel](../art_source/characters/enemies/fallen_sentinel.aseprite) remains available for the Phase 3B plates. The [live Sentinel](../art_source/characters/enemies/watch/sentinel.aseprite) builds on its saved idle and march cels. The [shared motion cursor](../scripts/demo/foe_motion.gd) now supplies the animated weapon segment and posed hurt regions for regulars and bosses.

Proposed order for the next work is Wick Archer for the draw and release cue, Hollow Guardian for shield and heavy recovery, Pell for the mandatory boss cuts and wax tells, then Antler for the quadruped rush and root attack. Follow with distinct reward weapon silhouettes, interaction hands, cloth and room props.

## Rebuild from saved artwork

Run these from the project root on this Windows installation. Godot [4.8 sprite animation](https://docs.godotengine.org/en/4.8/tutorials/2d/2d_sprite_animation.html) and the [Aseprite CLI](https://www.aseprite.org/docs/cli/) are the implementation references. The enemy uses the project's standard tagged sheet builder. The hero also needs the hidden layers and pose metadata from the Lua packer.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
$ase = 'C:\Program Files\Aseprite\Aseprite.exe'
$root = (Get-Location).Path
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_soldier.ps1 -MotionOnly
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_art.ps1 -Asset characters/enemies/fallen_sentinel -Columns 8
& $ase --batch --script-param "root=$root" --script-param motion=1 --script tools/aseprite/hero/check_soldier.lua
& $godot --headless --path . --fixed-fps 60 --script res://tests/motion.gd
```

Omit `-MotionOnly` to include the three earlier scale studies. The [16-column sheet](../assets/characters/soldier/motion_56.png), two tier references and [rig](../assets/characters/soldier/motion_56_rig.json) share timing and order. The runtime uses a padded, deduplicated 1024 × 3690 parts atlas. Imports are lossless with mipmaps disabled. Keep the rig JSON in packaged builds. Split the atlas by action family before it exceeds the packer's 4096 px guard.

## Reproduce the review

The following scripts write local evidence under `.godot/motion-review/`. The first command uses a visible GL window and simulated input. Avoid physical input during recording. It instantiates the configured startup scene with an empty path and enters from the title. The capture fixture repositions the actor for framing, restores stamina between takes and starts the encounter near the Market sentry. Each PNG is an actual 640 × 360 viewport readback at 30 samples per simulated second. GIFs are palette-limited. Use the PNG sequences for exact color.

```powershell
& $godot --path . --disable-vsync --fixed-fps 60 --script res://tools/godot/motion_review.gd
& $godot --path . --disable-vsync --fixed-fps 60 --script res://tools/godot/motion_plates.gd
foreach ($take in 'nave','cuts','aim','sentinel','study') {
    & $ase --batch --script-param "root=$root" --script-param "take=$take" --script tools/aseprite/review_motion.lua
}
```

- **Gameplay.** `nave.gif` covers the three speeds, reversal, jump, landing and dodge. `cuts.gif` shows the chain and heavy in both directions. `aim.gif` shows rise, plunge and air cut. `sentinel.gif` shows the Wax Market exchange. Combat takes use clean view with hit-stop intact.
- **Art inspection.** `study.gif` is enlarged quarter-speed Studio playback. `footwork.png`, `swords.png`, `vertical.png`, `outfits.png` and `mask.png` are rendered pose comparisons. `geometry.png` and `mixed.png` are Studio screenshots.

## Validation and remaining limits

On 17 December 2026, 12 suites passed 287 checks under Godot 4.8 Stable. [Motion checks](../tests/motion.gd) reproduced 648 tier frames pixel for pixel, checked sockets and blade endpoints, exercised interruptions, Studio stepping, wall blocking and the actual Sentinel encounter. Sampled support positions deviated at most 0.79, 0.92 and 0.84 px in step, walk and sprint on level ground. The light chain reached 60 px and the heavy reached 74 px with the starter blade. The encounter showed the player taking 17 damage and receiving 14 brass for defeat of the Sentinel. Aseprite 1.3.18.7 found zero disconnected groups in 1,728 sampled combinations. All 49 character files matched on repeat export.

A local uncapped Intel GL Compatibility sample over 96 warm frames per room measured median / p95 of 11.68 / 13.85 ms in Nave and 14.32 / 15.47 ms in Market. First submissions took 46.76 and 72.05 ms respectively. One room was active and Godot reported a peak of 126 MiB static memory. These are local development samples. Transition hitches, high-speed frame skipping, physical Xbox play, display latency and final build packaging need further review. Armor uses full-component coverage and the movement body remains upright through the roll. Foreshortening is authored in 2D. The body stays committed during a cut even if the controller permits reduced movement.
