# The Held Sea | Combat and interface field guide

Phase 3D and 4A, 17 December 2026. From revision `a9aeb80`. Open the [local gallery](../reviews/phase_4a/index.html) for the nine combat recordings and interface comparisons. See [Playtest](PLAYTEST.md) for the complete control table and the district route.

## Play without touching a slot

Launch the project with `-- --trial`. Choose New Game. Continue is intentionally disabled in a trial. I, C, T and M open the four journal sections. E at a font restores the Wanderer and opens the level screen. The journal always pauses combat. Confirm opens a spending or equipment question with Cancel already selected. Move right, then confirm to proceed. You can also click the desired answer.

| Test | What to try | What to watch |
|---|---|---|
| A · Guardian | Enemy Studio 1, keep pressing light | Weak steel fails to interrupt a braced slam. The reference trial lost 32 HP. |
| B · Recovery | 2, one cut, roll through the mace, turn and strike | Compare 100 HP and a hit in the Guardian's recovery. |
| C · Posture | 3, tap heavy, face the broken Halberdier and press Q | The opening has a diamond. The action prompt waits for the player's commitment to end. |
| D · Cover | 4, T repeats the paired volley | Arrows stop at the screen and at the top of the metal deck. |
| E · Flight | 5, observe the rising screen | The archer loses its line after release. [Stationary cover](../reviews/phase_4a/shelter.gif) shows the player instead moving behind a screen. |
| F · Buffer | 6, rapid taps through a trade | One eligible action at most. Stagger and death discard it. |

R restarts the drill, P returns to the studio. Use right mouse or RT for heavy in Enemy Studio because R belongs to the studio. F7 shows facing geometry, attack state and remaining posture. The console-test fixtures reset the arena between takes. They never change campaign balance or personal progression.

## Contact and timing

[Trajectory queries](../scripts/demo/trajectory.gd) test the actual line segment on each physics tick. A ray for layers 1, 4 and 16 and slab intersections with authored solids, gates and decks establish the closest world contact. Hero and foe pose regions then compete against that distance. Solid geometry wins ties. One-way platforms block weapon paths from below and above. There is no terrain bypass for ordinary or magical shots. A ground curse or marked eruption is a telegraphed area, separate from the projectile path.

Live [cover](../scripts/demo/cover.gd) has a material, optional durability and optional travel. A lodged shaft follows wood in local space. Metal, stone and spells use separate contact effects. Shots expire by time, contact or leaving room bounds. Friendly fire uses the same resolver against enemy regions. The current campaign has no equippable bow, bolt launcher, throwable or heavy mace for the player. The Guardian owns the mace. Moving and destructible screens are fixtures for future room layouts. The ray checks the live pose of moving bodies once per physics step. Extremely fast obstacles crossing the whole path between ticks would require relative motion sweeps.

[Attack data](../scripts/player/forms.gd) defines seconds, cost, damage, posture, advance, reach and whiff time. L and H mean light and heavy. The return cut may branch to a thrust or overhead, the opener to a rising diagonal, and a heavy to a timed reprise or committed second heavy. Running L and H advance 20 and 44 pixels. A roll opens a counter window. Jump L and H select air slash and plunge. W plus L rises. Hold a neutral H to charge for up to 0.77 s. Only landed first or second light cuts can roll out in the final 12% of the swing. Charged damage and stamina cost rise together.

| Motion | Base cost | Base seconds |
|---|---:|---:|
| cross | 13 | 0.276 |
| return | 16 | 0.282 |
| thrust | 22 | 0.408 |
| heavy | 25 | 0.51 |
| rake | 22 | 0.422 |
| judgement | 34 | 0.685 |
| reprise | 15 | 0.304 |
| sundering | 37 | 0.724 |
| running cut | 19 | 0.358 |
| pierce | 32 | 0.594 |
| counter | 16 | 0.32 |
| rise | 17 | 0.34 |
| plunge | 25 | 0.455 |
| air cut | 16 | 0.302 |
| mercy | 25 | 0.765 |

The active interval is 30–63% of the swing, with a single 140 ms follow-up buffer. There is no attack invulnerability or mash damage multiplier. The dodge costs 24 stamina before skills. Sprint spends 21 per second. Base regeneration is 33 per second after a 0.58 s delay. An exhausted bar has to recover to 24. The [opponent profiles](../scripts/demo/opponent.gd) control posture limits, refill and stagger. A break locks repeat stagger until recovery. A heavy enemy takes 54% posture pressure while braced. Enemies are more vulnerable in recovery. Q or R3 requires a grounded facing approach 17–43 px away, within 12 px vertically and unobstructed. Silent approaches retain a 0.28 s grace at rest. The execution still uses the animated weapon contact. Hounds, spirits and bosses have no humanoid critical action.

## Journal and progression

- [Vesper](../ui/vesper.tscn) shares a theme, nine-slice styles, texture regions, cached font and a prompt container. The gameplay viewport remains 640 × 360 in GL Compatibility. The journal fits the same 16:9 composition using live text and 2× or 3× integer display scaling. A second viewport could give smaller type finer curves, at the cost of another render target and coordinated pointer transforms. It was unnecessary for this content. Georgia is requested on Windows, with local font fallbacks.
- [Inventory and character](../ui/journal.gd) use the same [build derivation](../scripts/demo/arsenal.gd) as combat. The UI shows current values and the change on equipping or removing an item. There are three slots. Rings and relics share the relic slot. Rarity is a presentation classification, with no hidden multipliers. Unique inventory entries have quantity one. Materials is an empty filter. There are no attribute gates, player poise pool, resistances or banked attribute points. Leveling spends brass directly on one attribute. Critical damage is before target modifiers. The attack speed line is a multiplier, and poise damage is the pressure of an opening cut. Existing art variants still share some weapon silhouettes.
- [Rose and chart](../ui/chart.gd) use a clipped pan and zoom surface. The 15 existing skills retain their adjacency, prices and one-pinnacle constraint. Bastion carries the blue shield, Edge a red sword, Passage teal water. A purchased link can light an adjacent node. The refund at a font returns all points. Each map room has an authored layout rectangle and engraved inset. Exits, ladder spans and locks read the district and session. Authored connectors are schematic. Six horizontal bands track a room's surveyed area. One marker per discovered room can be set or cleared at the crosshair. The sealed cell stays concealed until its wall opens. The Foundry Key symbol requires discovery.
- Settings are local to the session in a trial. Normal play persists them in `user://vesper.cfg`. Master, music and effects control the generated title chord and menu tones. The project still needs a full audio pass. Reduced motion freezes menu movement and accelerates chart positioning. High contrast adds a HUD backing and numeric vitals. The window size selector uses supported desktop sizes. Fullscreen follows the desktop.

## Artwork and rebuilding

The [new soldier master](../art_source/characters/soldier/blade_forms.aseprite) has 128 cels on the timeline, eight tags and the existing modular rig. [Forms](../tools/aseprite/hero/forms.lua) provides the initial authoring keys. The [illuminator](../tools/aseprite/illuminate.lua) creates new UI masters only in a clean destination. Re-export saved work with the scripts below. The authoring code is never called by those exports.

| Editable UI master | Purpose |
|---|---|
| [main_menu.aseprite](../art_source/ui/main_menu.aseprite) | Moonlit cathedral, flooded skyline and reflections |
| [rose_window.aseprite](../art_source/ui/rose_window.aseprite) | Leaded panes, ribs, heart and voussoirs |
| [panels.aseprite](../art_source/ui/panels.aseprite) | Velvet and carved nine-slice borders |
| [equipment_slots.aseprite](../art_source/ui/equipment_slots.aseprite) | Gilded item sockets |
| [skill_nodes.aseprite](../art_source/ui/skill_nodes.aseprite) | Locks, branches, major seals and selection |
| [selection.aseprite](../art_source/ui/selection.aseprite) | Wax and metal focus strips |
| [inventory_icons.aseprite](../art_source/ui/inventory_icons.aseprite) | Twelve items, flask and brass |
| [illuminations.aseprite](../art_source/ui/illuminations.aseprite) | Attributes, tabs and map legend |
| [hud.aseprite](../art_source/ui/hud.aseprite) | Medallion, meters, bell and candles |
| [controller_prompts.aseprite](../art_source/ui/controller_prompts.aseprite) | Button and stick caps |
| [cartography.aseprite](../art_source/ui/cartography.aseprite) | Engraved compass and chart lines |
| [map_vignettes.aseprite](../art_source/ui/map_vignettes.aseprite) | Eight district miniatures |

```powershell
.\tools\export_soldier.ps1 -FormsOnly -ExportOnly
.\tools\export_ui.ps1 -ExportOnly
& $godot --headless --path . --import -- --trial
```

The exports keep one pixel of origin precision, nearest sampling, lossless compression and mipmaps off. The two composite armor sheets stayed hash-identical when the new attack atlas was packed by height. Repeating the exports preserved the masters, rig, composite sheets, UI PNGs and JSON. The overlaid map, settings, inventory, skill paths, text and character remain live Godot content.

## Regression and recovery

The owner had already committed the previous loose work. A snapshot with 376 files and 25 masters was verified outside this checkout before edits. The personal primary and backup had already changed on the previous pass. A separate normal GL run and writes were recorded at 20:24 UTC, before the isolated gameplay review began. The available logs cannot attribute those writes conclusively. The [save layer](../scripts/demo/chronicle.gd) and session now guard headless, scripted, trial, timed and movie launches. Nested non-current sessions default to no slot. Test saves use private paths. Survey and marker data are optional v1 fields. There is no migration write on loading an older save.

- Existing test changes preserve the assertions. Motion allows a missed attack to recover before an unrelated strike. Hero Studio allows posture break and recovery before looking for retaliation. Progress and Journey navigate the grid and title ordering and explicitly approve changes in the new confirmation dialogs.
- The [commitment](../tests/commitment.gd), [firing lane](../tests/lanes.gd) and [interface](../tests/vesper.gd) tests cover real contact, timing, backstabs, interruption, gates, cover, allocation, comparisons, persistence and menu input. The end-to-end routes still fight Pell and the Antler. The GL layout run injects mouse and Xbox events. No physical pad was attached. The 1920 × 1080 desktop could not display native 1440p.
- Review runners use `-- --trial` and write into `.godot/vesper-review`. [Capture](../tools/godot/vesper_capture.gd), [layouts](../tools/godot/vesper_layouts.gd) and [recordings](../tools/godot/vesper_reels.gd) run with GL and `--fixed-fps 60`. [Aseprite](../tools/aseprite/vesper_reels.lua) encodes GIFs from actual draws, reopening them to check duration.

## Validation results

Godot 4.8 Stable ran 499 headless checks in 17 suites. The original 14 suites contributed 400. Commitment added 39, Lanes 24 and Vesper 36. The separate GL layout and injected mouse run passed 56 checks. The GL runs repeated 68 checks per render cadence (commitment, lanes and cadence) at 30, 60 and 120 fixed rendering FPS with 60 Hz physics. The cadence trace was identical at each rate. Those repetitions are excluded from the headless total. No physical pad was attached. Windowed 1280 × 720, windowed 1920 × 1080 and native 1920 × 1080 fullscreen all retained the 640 × 360 game drawing area.

[Phase 3C harness](../tools/godot/watch_profile.gd) on Intel integrated graphics, with VSync disabled, 90 startup frames and 192 warm samples per visit. First-frame times include room construction. Warm statistics exclude the first 13 frames. The cap includes frame pacing. These short trials are sensitive to Windows scheduling and GPU load.

| Metric | 3C reference | 3D / 4A final |
|---|---:|---:|
| Wax Market first uncapped frame | 20.45 ms | 14.75 ms |
| Wax Market warm uncapped median | 7.76 ms | 5.80 ms |
| Slowest capped warm frame | 45.30 ms | 24.29 ms |
| Peak static allocation | 126.2 MiB | 130.16 MiB |
| Peak texture allocation | 118.9 MiB | 130.69 MiB |

| Location | Uncapped first ms | Warm median ms | Capped FPS | Capped p95 ms | Capped max ms |
|---|---:|---:|---:|---:|---:|
| Hollow Nave | 14.31 | 5.37 | 60.11 | 18.43 | 22.71 |
| Wax Market | 14.75 | 5.80 | 60.11 | 17.96 | 20.50 |
| Rope Loft | 24.91 | 7.40 | 60.09 | 18.06 | 19.28 |
| Saintless Cell | 21.73 | 7.80 | 60.10 | 17.69 | 20.09 |
| Sump Stairs | 25.00 | 7.42 | 60.13 | 18.46 | 22.68 |
| Countercourt | 20.07 | 8.35 | 60.11 | 18.19 | 23.03 |
| Kiln Chapel | 24.24 | 7.74 | 60.12 | 18.51 | 19.84 |
| Mirror Weir | 19.47 | 7.28 | 60.09 | 18.63 | 21.43 |
| Wax Market return | 19.67 | 6.81 | 60.15 | 18.78 | 24.29 |

An earlier run dipped to 52.29 FPS in the Loft. The atmospheric pass was drawing eleven groups of gears even when all were above the camera. Culling those circles, spokes and offscreen torch lights reduced unnecessary drawing. The second pass averaged 60.09 FPS there. The new attack atlas shrank from 1024 × 2345 to 1024 × 1394 by grouping pieces of similar heights. Additional resident art and the warmed weapon and drinking rigs still increase memory over 3C. These two passes do not establish an isolated cause for each individual spike. Some transitions remain above 16.67 ms. The slowest capped room entry was 30.98 ms at the Sump, with 1.42 ms in room construction. The largest uncapped warm outlier was 25.74 ms in the Loft.

A [50-cycle journal test](../tools/godot/vesper_profile.gd) alternated the Market and Loft and opened all five pages each cycle. Samples at the end of each ten-cycle block showed 83 live nodes and no orphans. Static memory changed from 126.007 to 126.014 MiB, including the accumulating samples. Uncapped page-opening medians for inventory, character, Rose, map and controls were 10.11, 9.55, 9.47, 9.53 and 7.72 ms. The largest opening took 13.91 ms. Continue tracking equipment memory and room transitions before adding more cached pages.
