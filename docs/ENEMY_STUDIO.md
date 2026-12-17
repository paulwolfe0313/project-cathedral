# The Held Sea | Enemy Studio and the Amber Vial

> **Phase 3D** · Press 1–6 for [combat drills](VESPER.md). R retries, P returns and T repeats the paired volley in drill 4. Use right mouse or RT for heavy during studio testing. F7 shows state and posture. Trial arena saves remain disabled.

[Review gallery](../reviews/phase_3c/index.html) · [Lineup at 2×](../reviews/phase_3c/lineup.png) · [Healing at ¼ speed](../reviews/phase_3c/drink_slow.gif) · [Combat geometry](../reviews/phase_3c/geometry.png)

## Reviewing a fight

Open [Enemy Studio](../scenes/tests/enemy_studio.tscn) with F6. The studio reuses the enemy controller, its marker data and the 56 px player rig. Press P to switch between the sample and an isolated encounter. Both studios set an empty save path before the game enters the tree. Use `-- --trial` in the normal demo to play without loading or writing the personal slot.

| Input | Result |
| --- | --- |
| Left / right | Previous or next opponent, including both bosses |
| Up / down | Previous or next animation tag |
| Space, T | Pause or resume, switch between 1× and ¼ speed |
| N, Shift N | Advance or reverse one cel and pause |
| F, Z, C | Mirror the subject, cycle 1–4× scale, show or hide the Wanderer |
| B | Inspection grid followed by the eight game environments |
| G, V | Show geometry, toggle optional effects |
| I | Toggle inspection invulnerability, enabled initially |
| P, R | Enter or leave a bout, immediately reset the current bout or animation |
| Esc | Return from a bout, close the studio from inspection |

The overlay shows the published cel duration. Blue marks body collision, mint marks damageable regions, gold is the weapon or emission point, and red identifies the active segment. The timeline highlights release frames even for non-contact spells. The thin arc shows sight range. F7 in the main demo toggles geometry for the current room. K suppresses cosmetic feedback. Attack warnings remain visible.

Use [Character Studio](../scenes/tests/character_studio.tscn) with `-- --vial` for the 56 px drinking animation or cycle to `drink`. The original movement master remains editable. The live 56 px actor uses the separate Vial reel for this action. The 48 and 64 px comparison rigs retain their earlier poses.

## Editable artwork and review

The first number counts distinct visible full-canvas RGBA images at the saved layer visibility. The second counts timeline frames including holds. Aseprite tags include individual attacks, reactions and, for bosses, an independently timed second-phase ornament. Shared or held cels are counted once in the distinct column.

| Master | Distinct / timeline | Tags | Review |
| --- | ---: | ---: | --- |
| [Approved Wanderer](../art_source/characters/soldier/motion_56.aseprite) | 215 / 216 | 21 | [Motion guide](MOTION.md) |
| [The Amber Vial](../art_source/characters/soldier/amber_vial.aseprite) | 26 / 26 | 1 | [Reel](../reviews/phase_3c/drink.gif) · [Poses](../reviews/phase_3c/poses_drink.png) |
| [Fallen Sentinel](../art_source/characters/enemies/watch/sentinel.aseprite) | 121 / 150 | 16 | [Reel](../reviews/phase_3c/sentinel.gif) · [Poses](../reviews/phase_3c/poses_sentinel.png) |
| [Wick Archer](../art_source/characters/enemies/watch/archer.aseprite) | 135 / 154 | 16 | [Reel](../reviews/phase_3c/archer.gif) · [Poses](../reviews/phase_3c/poses_archer.png) |
| [Hollow Guardian](../art_source/characters/enemies/watch/guardian.aseprite) | 139 / 154 | 16 | [Reel](../reviews/phase_3c/guardian.gif) · [Poses](../reviews/phase_3c/poses_guardian.png) |
| [Drowned Penitent](../art_source/characters/enemies/watch/penitent.aseprite) | 161 / 178 | 18 | [Reel](../reviews/phase_3c/penitent.gif) · [Poses](../reviews/phase_3c/poses_penitent.png) |
| [Cathedral Halberdier](../art_source/characters/enemies/watch/halberdier.aseprite) | 139 / 154 | 16 | [Reel](../reviews/phase_3c/halberdier.gif) · [Poses](../reviews/phase_3c/poses_halberdier.png) |
| [Veiled Sister](../art_source/characters/enemies/watch/sister.aseprite) | 116 / 170 | 17 | [Reel](../reviews/phase_3c/sister.gif) · [Poses](../reviews/phase_3c/poses_sister.png) |
| [Carrion Hound](../art_source/characters/enemies/watch/hound.aseprite) | 117 / 154 | 16 | [Reel](../reviews/phase_3c/hound.gif) · [Poses](../reviews/phase_3c/poses_hound.png) |
| [Bell Wraith](../art_source/characters/enemies/watch/wraith.aseprite) | 111 / 154 | 16 | [Reel](../reviews/phase_3c/wraith.gif) · [Poses](../reviews/phase_3c/poses_wraith.png) |
| [Pell, Keeper of Wicks](../art_source/characters/enemies/watch/pell.aseprite) | 181 / 196 | 19 | [Reel](../reviews/phase_3c/pell.gif) · [Poses](../reviews/phase_3c/poses_pell.png) |
| [The Antler Below](../art_source/characters/enemies/watch/antler.aseprite) | 164 / 212 | 20 | [Reel](../reviews/phase_3c/antler.gif) · [Poses](../reviews/phase_3c/poses_antler.png) |

The ten enemy timelines total 1,676 frames, 1,384 distinct images within their respective masters and 170 tags. The [roster](../tools/aseprite/watch/roster.lua) specifies the ground pivots and move names. Use the masters in [enemies/watch](../art_source/characters/enemies/watch/) for edits. The unversioned Phase 3C drafts one directory above and their exports are retained for comparison. The Phase 3B [Sentinel](../art_source/characters/enemies/fallen_sentinel.aseprite) is the source for the refined idle and march.

All eight regular reels show the isolated enemy in an actual game room. Boss reels combine opening and second-phase excerpts from each fight. Player input is simulated with inspection immunity. Boss loadouts use an upgraded build. The two Vial recordings share the same 37 viewport samples. The normal run lasts 1.85 s including the lead and tail. The slow run lasts 7.40 s. GIFs quantize color, PNGs preserve the renderer output. Room screenshots use the full population with a positioned player.

## Combat and world

- The [Amber Vial](../tools/aseprite/hero/amber.lua) occupies 26 cels of 50 ms each. Press F or LT while grounded, injured and free to act. The first empty-liquid frame is cel 15, 700 ms into the 1.30 s default. The character spends one flask and restores the build’s current healing value together. Earlier interrupts preserve the charge. Later interrupts retain the heal and the cost. Change `drink_duration` on [Keeper](../scripts/player/keeper.gd) to scale the action. The sip stays at 14/26 of the total.
- [Opponent](../scripts/demo/opponent.gd) uses the same [motion cursor](../scripts/demo/foe_motion.gd) for drawing, damage and projectiles. Hand-keyed attacks have seven anticipation frames, four release frames and five recovery frames. Enemy-specific state durations stretch these segments and preserve their internal timing weights. Melee tests the marked segment against the player's pose once per strike. The halberd's shaft has a blind spot. The Guardian takes less damage from the front. Armor and magic effects, sparks, blood, debris, foot dust, hit flash, recoil, trails, projectile bursts, hit-stop, shake and death motes have separate controls in [Effects](../scripts/demo/effects.gd).
- Regular actors use sight, noise, last known position, local patrol limits, ledge checks and a short shared delay between commitments. Fast movement and swings attract attention. Patrol speed and idle phase vary by actor. Bosses have their own engagement rules. The Antler casts a fan of six brine needles with the center lane left open. Pell grows a crown of fire and drops two cuttable wicks. Boss reward IDs, stat scaling and the v1 save schema are unchanged.
- [Encounter placement](../scripts/demo/encounters.gd) contains 28 authored spawns. Nave 3, Market 6, Loft 3, Cell 2, Sump 8, Court 4, Kiln 1 and Weir 1. The Drowned ambush guards the west Sump approach to the Weir, leaving the withdrawal door and cleared arena free. Patrols leave both fonts quiet. Resting restores regular enemies, while boss flags survive.

## Publishing edits

Run from the project root in PowerShell. The scripts reopen saved masters and validate hashes. The independent [construction script](../tools/aseprite/watch/build.lua) refuses to replace a master. Its output belongs in a new directory for experiments.

```powershell
.\tools\export_soldier.ps1 -VialOnly
.\tools\export_watch.ps1
.\tools\export_watch.ps1 -Actors 'guardian hound'
```

Keep the ten drawing layers and the four hidden, single-pixel guides. Heart and Crown mark the torso and head. Hilt and Tip bound the dangerous part of the weapon. Red above 200 on Tip marks active frames. Keep the pivot and the cel timing in sync with the roster. [Survey](../tools/aseprite/watch/survey.lua) produces a deduplicated, tightly packed runtime page and per-frame offsets. [Export Art](../tools/export_art.ps1) still publishes the full untrimmed sheet and JSON. Reimport after using `-ExportOnly`. The [watch tests](../tests/watch.gd) compare every packed frame to the untrimmed export.

[Bake Vaults](../tools/godot/bake_vaults.gd) rerenders static architecture at native size after changes to the room decoration, ladders or floor artwork. Reimport its PNGs. Collision, interactive props, the scrolling sky, water, actors, dynamic lights and flames remain live. Cached wall art can go stale after geometry edits.

```powershell
$engine = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $engine --path . --headless --import
& $engine --path . --headless --fixed-fps 60 --script res://tests/amber.gd
& $engine --path . --headless --fixed-fps 60 --script res://tests/watch.gd
& $engine --path . --disable-vsync --max-fps 60 --script res://tools/godot/watch_profile.gd
& $engine --path . --disable-vsync --fixed-fps 60 --script res://tools/godot/watch_plates.gd
& $engine --path . --disable-vsync --fixed-fps 60 --script res://tools/godot/watch_review.gd
& 'C:\Program Files\Aseprite\Aseprite.exe' -b --script-param "root=$PWD" --script-param 'takes=drink sentinel archer guardian penitent halberdier sister hound wraith pell antler' --script tools/aseprite/watch/reels.lua
```

The recorder and pose scripts write to `.godot/watch-review`. The [gallery](../reviews/phase_3c/) is a saved snapshot. Recheck frames before publishing a new snapshot. Keep the raw review cache outside Git.

## Measurements · 17 December 2026

Godot 4.8 Stable, Intel Graphics, GL Compatibility, 640 × 360, VSync disabled. [Profile](../tools/godot/watch_profile.gd) samples 192 frames after 13 warm-up frames per room, with a positioned protected player issuing attacks. The frame intervals run to `frame_post_draw`. They include frame pacing, and measure submission rather than display latency. Results below use the 60 FPS cap.

| Room | Enemies | Peak engaged | First frame ms | Median ms | p95 ms | Max ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hollow Nave | 3 | 2 | 28.79 | 16.61 | 18.08 | 24.67 |
| Wax Market | 6 | 2 | 31.50 | 16.59 | 18.94 | 21.25 |
| Rope Loft | 3 | 1 | 29.52 | 16.67 | 17.88 | 20.13 |
| Saintless Cell | 2 | 1 | 30.11 | 16.62 | 17.48 | 18.76 |
| Sump Stairs | 8 | 3 | 30.33 | 16.67 | 18.71 | 45.30 |
| Countercourt | 4 | 2 | 33.35 | 16.64 | 18.79 | 20.22 |
| Kiln Chapel | 1 | 1 | 27.30 | 16.65 | 18.23 | 20.42 |
| Mirror Weir | 1 | 1 | 24.22 | 16.69 | 18.37 | 20.31 |
| Market revisit | 5 | 1 | 27.25 | 16.62 | 18.52 | 20.27 |

Average sample rate was approximately 60 FPS. Room setup alone took 0.50–1.28 ms. The packed pages and vault textures are loaded at startup, with 381 ms from demo instantiation to first draw. Godot reported 109.1–109.4 MiB static memory in play, 126.2 MiB peak static and 118.9 MiB peak texture memory. These counters have different scopes and should not be summed into process RAM.

In the uncapped fixed-step comparison the first Market frame measured 304.46 ms using the initial large sheets and live geometry, then 20.45 ms using runtime pages and baked stone. The earlier Phase 3B figure was about 72 ms on its own workload. The latest uncapped six-room route plus Market revisit had five intervals above 16.67 ms out of 1,344. Worst was 40.71 ms in the Sump. A short run cannot certify uninterrupted 60 FPS.

## Validation and remaining work

All 287 prior checks passed across 12 suites, including both continuous routes, the original course and torch, progression, backup recovery and boss victories. The existing duel test now waits for the actual sip. [Amber](../tests/amber.gd) added 14 checks and [Watch](../tests/watch.gd) added 99. The clean 400-check run and startup used disposable data. Re-exporting the eleven active masters matched hashes across 170 character files. F and LT were tested with injected events. A physical controller still needs a hands-on pass.

Several spells share the same casting gesture, some recovery poses reuse the standing silhouette, and the warning shapes and release effects distinguish related moves. Death holds use the final collapsed body. The grab is a pull, and the Wraith fades during its shift. Enemies stay on assigned platforms. They do not route across ladders or gaps. The Antler grapple and mural, Pell's wax-block cover and additional crafting drops remain design proposals. Check high-speed foot contacts, the longest weapons at high studio zoom, the Sump spike and extended play on hardware in the next art and balance pass.
