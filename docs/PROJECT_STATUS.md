# Project Cathedral | Repository status

## Phase 4D.5 · The Last Prisoner

[Safe New Game and return review](LAST_PRISONER.md) · [Production proof](LAST_PRISONER_PROOF.md) · [Private films](../reviews/held_sea/4d5/index.html)

Fresh characters start with the two escorts and the unarmed duel in the existing campaign. Older characters retain the prior route. Eight layered Aseprite masters are new. All 107 selected runs passed. Speech recording, dedicated foley, performance follow-up and physical controller review remain open.

## Phase 4D.4 · Veyr and the Ninth Intake

Start with the [handoff, safe commands and five-minute review](veyr/HANDOFF.md), [private films](../reviews/held_sea/4d4/index.html) and [768 production entries](veyr/targets.json). **Project Cathedral** is the public title. The live opening now uses Veyr, the Linen Hall, Witness Seal and Bell Foundry. Keep the legacy keys and existing campaign. The new [room library](veyr/masonry.md), [motion work](veyr/motion.md) and [24 cast studies](VEYR_CAST.md) add 48 editable masters. Cast, fitted trials and spell studies stay isolated.

The 85 counted runs yielded 6,767 passing checks. The strongest unresolved items are IDL-11 onward in [audio](AUDIO_PIPELINE.md), the first Ropewalk hitch and review on real speakers and a physical controller. See the [file comparison](../reviews/held_sea/4d4/changed_files.txt) before relying on Git alone. HEAD moved during production. Preserve the working tree and existing review slots. The notes below describe earlier builds.

## Phase 4D.3 · The Second Count

Use the [4D.3 handoff and safe launch commands](SECOND_COUNT.md) and [private film index](../reviews/held_sea/4d3/index.html). The previous opening, uncommitted at the start of this phase, is included in this tree. Do not rebuild from the last commit. The Office, Ropewalk, Bell Cistern, Lift Pit, yard and Count Room are now playable. The [art direction](ART_DIRECTION.md), [audio plan](AUDIO_PIPELINE.md), [rooms](COUNT_PLACES.md), [hero](COUNT_HERO.md) and [Rusk](RUSK.md) record what shipped locally. Local fallback music and vocals remain temporary. No ElevenLabs usage this phase. The [counted configurations](../reviews/held_sea/4d3/checks.txt) passed 2,695 assertions. Keep the 4D.3 lab under its own ignored directory. The next step is a real first-time playtest with the reinforcement off. Earlier status below is historical.

## The Held Sea · Phase 4D.2 · The Ninth Intake

New Game starts in the prison. Version 4 (367 ms) is the production baseline. [Play, test Continue and review measurements](PRISON_OPENING.md). For disposable gameplay use `-- --trial --intake`. F5 uses the personal character. The title, Godot 4.8 GL Compatibility, 640 × 360 viewport and existing district remain in place.

- [Physical combat](WATCHMAN.md), [Lot 47](LOT_47.md) and [prison artwork](INTAKE_ART.md) describe the new work, shared motion and saved-master export paths. The 4D.1 comparison stays separate.
- 1,641 checks passed across baseline and opening scenarios. Isolated disk tests exercised both legacy fonts, replacement, backup recovery, unsupported future data and write failure. Private [footage and stills](../reviews/held_sea/4d2/index.html) use simulated controls. Keep the entire review tree out of Git.
- Review first-time pacing, overlap during through-rolls, hardware input, laptop sound, cold title load and frame times in Hollow Nave at 2×. The next wing remains a proposal.

## The Held Sea · Phase 4D.1 · Archived local combat comparison

Open [Combat Review](../scenes/tests/combat_review.tscn) and press F6. The [playtest route and measured timings](COMBAT_REVIEW_4D1.md) cover the original, revised poses on original rules, and two separate gameplay trials. **Key 4** is the recommended first playtest. At this milestone the ordinary campaign still used the original rules and assets. The comparison creates disposable instances with empty save and preference paths.

- [Wanderer](POSES_4D1.md) and [Watch](WATCH_4D1.md) describe the separate layered masters, saved-source exports and remaining shared poses. Re-export with the trial switch only. Keep original masters and private audio intact.
- [Simulated fights and captures](PROOF_4D1.md) cover the fifteen combat forms, traversal and fitting trials. The [private gallery](../reviews/held_sea/4d1/proof/index.html) and logs are excluded from Git. Two complete Watch reruns passed after an unexplained native process exit. Manual input comfort, sustained frame pacing and uninterrupted boss victories still need review.
- The player subsequently chose Version 4 for 4D.2.

## The Held Sea · World and audio pass · 17 December 2026

Read the [world review](HELD_SEA.md) and [audio pipeline](AUDIO_PIPELINE.md). The workstation has a private gallery at `reviews/held_sea/index.html`. The project still starts at Pilgrimage in GL Compatibility at 640 × 360. The original prototype, character and enemy masters, room links, attack timing and save format are intact. The work began on `b210dfb`. A pre-overhaul copy outside the checkout verified 576 files.

- Eight playable locations now use 26 new layered Aseprite masters with synchronized texture and JSON exports. Regional wind, rain, shelter, moving water, lighting, surface reactions and an optional V grip in Countercourt are active. Both studios are independent trial scenes.
- The private library contains 313 effects and 21 music files. All 334 imported MP3s decoded in Godot. The game has local playback only. Keep the generated audio, private review media and credentials outside Git distribution.
- The pass reserves 45,543 of 50,000 credits including the integration allowance. Successful effects reported 5,036 billing units. Music and rejected attempts returned no billing figure. Generation is closed for this pass.
- 499 existing headless checks, 85 new headless checks, 56 graphical and mouse checks and seven real-time mixer checks passed. The final 60 FPS profile averaged 60.07–60.10 FPS across eight rooms on Intel Graphics, with a 22.83 ms slowest warm frame. A physical gamepad and native 1440p remain unverified.
- Next review the mix by ear, both boss joins, the shelter transition, movement across the shallow and deep water and the revised environmental art at native scale. Prioritize remaining cold entry hitches. See the field guide for performance, reproduction steps, reuse of props and audio, and limitations.

## Phase 3D and 4A · Combat and interface · 17 December 2026

Start with the [combat and interface field guide](VESPER.md), [playtest controls](PLAYTEST.md) and [native gallery](../reviews/phase_4a/index.html). Work started from clean `a9aeb80`. A verified recovery copy outside Git contains all 376 project files in the preservation set. The existing Pilgrimage startup path, original prototype, renderer and 640 × 360 game resolution remain intact.

- Projectile paths now stop on the nearest solid or actor. Enemy Studio has six numbered drills. The 56 px Wanderer gains eight authored combat motions, branching actions, explicit critical input and attack commitment. Enemies have individual posture profiles.
- Twelve editable UI masters feed the title, HUD and journal. Inventory comparisons and character forecasts share combat calculations. The 15 Rose skills and eight rooms retain their gameplay data. Version 1 saves accept optional map survey data and markers.
- The isolated regression run passed 499 checks across 17 suites plus 56 GL layout and mouse checks. Simulated controller input and live Windows GL rendering were tested. Native 1440p and a physical controller still need hardware review.
- During the final 60 FPS profile each room averaged approximately 60 FPS. The longest steady-play sample took 24.29 ms. Room entry and warm gameplay are reported separately in the guide. Watch texture memory as more equipment variants enter production.
- Next, play the six drills on a physical Xbox pad, review remaining attack overlap and class readability, and check 1440p on a suitable display. Earlier milestones follow.

## Phase 3C · Enemy population and healing · 17 December 2026

The approved 56 px Wanderer sets the production standard for new humanoids. The [review gallery](../reviews/phase_3c/index.html) covers all eight regular enemies, both bosses and the Amber Vial. [Enemy Studio](ENEMY_STUDIO.md) lists the active editable masters, controls, contact sheets, publishing workflow, profiling data and open issues. Work began from clean revision `90f031a`. Startup, renderer, room geometry, player movement artwork and the v1 save schema are unchanged.

- [The Held Sea](../scenes/demo/pilgrimage.tscn) has 28 placements across eight rooms, including ambushes along the Sump approach to Mirror Weir. The player drinks with F or LT. Restoration and consumption happen on cel 15 of 26. Character Studio accepts `-- --vial`.
- In [Enemy Studio](../scenes/tests/enemy_studio.tscn), use arrows to select the enemy and animation, G for geometry and P for an isolated fight. The ten active enemy masters live under [enemies/watch](../art_source/characters/enemies/watch/). Earlier unversioned drafts are preserved separately.
- Godot 4.8 Stable passed 400 checks in 14 suites including the 287 earlier checks. Import and trial startup completed without warnings. Aseprite re-export preserved all 170 compared character-file hashes. The progression tests use a private disposable slot.
- The capped GL run averaged approximately 60 FPS per room, with a 45.3 ms Sump spike. The uncapped Market first frame measured 20.45 ms after atlas packing and static stone baking. Preserve the editable artwork and rebuild the vault textures after geometry changes.
- Next review priorities are controller feel, attack readability and foot placement at native scale, remaining shared spell poses and intermittent frame spikes. The notes below record earlier milestones.

## Phase 3B · Live character motion · 17 December 2026

The owner approved the 56 px soldier. [The Held Sea](../scenes/demo/pilgrimage.tscn) and [Character Studio](../scenes/tests/character_studio.tscn) now share [the animated actor](../scripts/player/soldier/motion_actor.gd). The starting scene path, 640 × 360 viewport, GL Compatibility, save format and reference course remain unchanged. This pass began at clean revision `f86c050`. The earlier approval notes below record prior decisions.

- [Motion guide](MOTION.md) covers inspection, contact, rebuilds, recordings, limits and remaining sprite order. The [hero master](../art_source/characters/soldier/motion_56.aseprite) contains 216 frames and 21 tags. The [Fallen Sentinel](../art_source/characters/enemies/fallen_sentinel.aseprite) has 58 frames across seven actions in six encounters. The three 3A studies remain separate.
- Aseprite 1.3.18.7 reopened the saved artwork. A second export matched SHA-256 across 49 files in the character source and asset directories. The connectivity check covered 1,728 motion composites without detached pixels. Godot 4.8 Stable imported and started cleanly. Twelve suites at 60 Hz passed 287 checks including the [35 motion checks](../tests/motion.gd), 69 Studio checks and 183 earlier checks. The two personal slot hashes matched.
- GL captures from simulated play show the Nave route, clean attacks in both directions, aerial actions and a Wax Market defeat. Studio footage is a separate quarter-speed study. Local proofs and logs live in `.godot/motion-review/`. A sprint contact sample moved at most 0.84 px from its starting point. Physical controller trials, human combat feel and packaged-build validation remain open.


## Phase 3A · Visual approval pending · 17 December 2026

[Character Studio](../scenes/tests/character_studio.tscn) and the [equipment production guide](CHARACTER_STUDIO.md) are available for review. The working recommendation is the [56 px Wanderer](../art_source/characters/soldier/wanderer_56.aseprite). The editable 48 and 64 px studies remain alternatives. No hero, physical size or final design has been adopted for the live game.

The repository started clean at `5f41b98`. The original startup, character renderer, torch source and exporter, world content, balance values, GL Compatibility, resolution and camera remain in place. Three existing scripts delegate incoming and outgoing contact checks to the player. The original player retains the same rectangle and timing. The studio injects its own actor, test equipment and empty save path. SHA-256 checks of the personal primary and backup matched before and after testing.

- **Artwork** · Three layered Aseprite 1.3.18.7 masters, six idle frames, 19 per-frame markers, three tiers, five mixed examples, ten slots, nine full reference strips, three part atlases and three pose files. The 33 source, export and import files were byte-identical across re-export. The Lua check found no disconnected groups across 4,374 composed armor poses. Review still needs human judgment.
- **Godot** · Godot 4.8 Stable imported the resources. All ten prior suites passed 183 checks. [Studio QA](../tests/hero_studio.gd) passed 69 more, including reconstruction of all 54 reference cels, timing, slot changes, coverage, jewelry, both facings, planted feet, every doorway at three scales, ladder, drop, ceiling, wall, enemy contact, active blade and lower-leg gaps. Default headless startup passed. No warnings or runtime errors in the final checks. Simulated inputs only.
- **Visual checks** · Native 640 × 360 GL Compatibility captures in Nave and Market, 4× mixed contacts in both directions for all three scales, and a six-frame 4× idle proof are local under `.godot/hero-review/`. Rebuild the contact sheets via [character_plates.gd](../tools/godot/character_plates.gd). A short uncapped Intel GL sample measured lineup median 2.36 ms, Nave median 12.39 ms, Market first submission 64.5 ms and one live room. These are local measurements.
- **Limits** · Only standing and breathing art exists. Motion and attacks use the standing pose with a weapon pivot for evaluation. The shield has no new combat behavior. Full-part coverage handles these outfits. Future partial visors, reverse grips and locomotion need fresh masks or poses. Approve a design and native height before replacing the live hero or extending the animation library.

The following Phase 2 record is retained as the playable baseline.

## Phase 2 · Live development record

Owner authorized a separate eight-room demo and a startup switch after validation. The sections below this record describe the original prototype. Before edits, both existing suites ran under Godot 4.8 with 32 gameplay and 20 torch checks passing. The original Nave, untracked art pipeline and documentation remain reference material. Controller tests are simulated.

**Exploration checkpoint.** The demo fixture passed 21 district checks covering movement, eight-room routing, drop-through, key, tides, lift, seal, pit and repeated transfers. The fixture uses named anchor placement for some transitions. The startup scene is still the reference Nave at this stage.

**Combat checkpoint.** All 17 duel checks passed after adding roll timing to the test fighter and tuning Pell's fixed early-game stats. Coverage includes three enemy types, both heavy inputs, light chain, aerial hit, roll, flask, damage, phase change and a simulated-input victory. This does not measure human difficulty.

**Progression checkpoint.** All 29 progression checks passed. Simulated A, B, RB and View inputs exercise menu boundaries. A unique disposable directory under user data covered repeated checkpoint saves, loading into a fresh scene, backup recovery and refusal to overwrite a newer format. No personal slot was used.

**Expanded demo checkpoint.** The optional encounter passed 11 checks. The 19-step journey cleared the Loft, hidden entrance, Market, gate, court font and Pell exclusively through player actions from the title. Another 19 checks covered precise jumps, bindings, directional cuts, navigation of all 15 nodes and nearest-filtered gameplay torches. GL Compatibility viewport captures showed both victories and all rooms. The validated demo can now become the default. The original gameplay suite will target its reference scene explicitly.

## Playable build · 17 December 2026

[The Held Sea](../scenes/demo/pilgrimage.tscn) now starts by default. See [controls, routes, saves and retest steps](PLAYTEST.md). Press Enter or Xbox A to start. The reference [Nave](../scenes/levels/nave.tscn) and [torch inspection](../scenes/tests/torch_preview.tscn) remain separate. No change to GL Compatibility. No Git staging, commits or installs.

**Final validation** · Godot 4.8.stable.official.6b1d9928d on Windows, Intel OpenGL Compatibility. Resource import and the 190-frame headless default startup completed without reported errors. The ten suites below returned **183 passed, 0 failed** at fixed 60 fps.

| Suite | Passed | Scope |
|---|---:|---|
| [integration](../tests/integration.gd) | 32 | Existing prototype assertions now load the original course explicitly |
| [torch_art](../tests/torch_art.gd) | 20 | Existing Aseprite export and Godot resource checks |
| [district](../tests/district.gd) | 22 | Movement, doors, concealed loot, tide links, lift, pit, respawn and room cycling |
| [duel](../tests/duel.gd) | 17 | Enemy behaviors, attacks, stagger opportunities, evasion, healing and Pell |
| [progress](../tests/progress.gd) | 30 | UI, six attributes, gear, skills, refunds, version checks, backup and fresh-session boss persistence |
| [journey](../tests/journey.gd) | 19 | Continuous input-only run from the title through the secret, Market key, level-up, court and Pell victory |
| [culvert](../tests/culvert.gd) | 8 | Continuous keyless Sump route, brake release and return lift at level one |
| [weir](../tests/weir.gd) | 11 | Retreat, eruption, pier, fixed stats, upgraded test build, optional victory and reward |
| [precision](../tests/precision.gd) | 19 | Binding inspection, coyote and buffer, directional attacks, all 15 nodes reachable, pan, zoom and native torches |
| [cadence](../tests/cadence.gd) | 5 | Sprint cap, landing, reversal, roll, slash, exhaustion and recovery |

Separate cadence checks at fixed 30, 60 and 120 render rates returned matching hashes over 170 samples of position, stamina and swing time with 60 Hz physics. Two additional checks observed the drawn victory screens in real GL runs with simulated controls. The [test harness](../tests/demo_harness.gd) disables normal saves. Persistence testing used a fresh disposable directory. The 33 local PNGs and gallery under `.godot/demo-review/` include staged room and UI views. The Aseprite source and export hashes were unchanged. The earlier Lua and export workflow was not rerun.

**Performance sample** · A short local uncapped Nave sample measured 13.12 ms median, 14.23 ms p95 over 80 warm frames, with one active room and a reported 93.5 MiB peak of Godot static memory. First rendered room changes measured about 48–122 ms to frame submission. Separate prop redraws took about 13–20 ms including the frame. A short fade covers the change. These samples do not measure end-to-end display latency or other machines.

**Next work** · Human keyboard and physical Xbox trials including reconnect, first-run time and boss balance. The 15–30 minute estimate remains unverified. Profile first draws before adding areas. Continue with the M07 layered knight and one material sample, including animation contact tests and audio cues. The current demo uses procedural stand-ins, a simplified Antler second phase, a single versioned slot, session-only settings and no audio pass. Formal milestone sign-off is still open.

## Earlier baseline · retained for reference

The following historical notes predate the playable build. Their startup paths, authorization, test and roadmap statements describe the earlier snapshot.

**Snapshot of 17 December 2026** · Design and architecture phase. No feature implementation authorized in this phase.

Start here before planning a change. The [design document](GAME_DESIGN_DOCUMENT.md) describes the intended game. This page describes the working directory at inspection time. Recheck it after checkout, especially if the torch files are absent.

## How to read the evidence

| Label | What it means |
|---|---|
| Verified in files | Configuration, source or data inspected locally. This alone says nothing about current runtime behavior. |
| Previously reported | A previous session or retained output records the result. No new run in this documentation phase. |
| Approved direction | A creative or technical requirement from the owner. |
| Proposal | A concrete option for discussion, including numbers, names and interfaces. |
| Future goal | An intended capability outside the current build. |
| Owner decision | A choice still open. See the [decision register](GAME_DESIGN_DOCUMENT.md#owner-decisions). |

## Baseline and preservation

- Repository root `C:\GameDev\project-cathedral`. Local `main` tracks `origin/main`. HEAD `97424d6` describes the v0.1.0 playable prototype. No tracked or staged changes showed at inspection. No fetch or comparison with the live server was performed.
- The working tree also contained **19 untracked torch files**, including the editable master, export tooling, generated assets, preview and test with their sidecars. A checkout of this commit alone cannot reproduce the torch workflow. Keep these files intact. Review them together when the owner requests version control work.
- There was no existing root agent guide or `docs/` tree. This documentation pass adds the guide and eleven Markdown references. No scenes, gameplay scripts, assets, tests, engine settings or Git settings are part of the change.

## Verified in files

| Area | Present | Boundary |
|---|---|---|
| Project | [project.godot](../project.godot) names `ProjectCathedral`, targets 4.8, sets `gl_compatibility` for desktop and mobile, nearest canvas filtering and transform snapping. Viewport 640 × 360, window override 1280 × 720, viewport stretch with expand. | The Windows rendering device setting does not change the selected rendering method. No autoload list. |
| Entry | [nave.tscn](../scenes/levels/nave.tscn) starts the game. [nave.gd](../scripts/nave.gd) builds three floor spans, eleven elevated platforms, side blockers, two pits, five hostile wards and two shrines. | One horizontal test course with raised paths. No room transfers, map, doors, inventory or save file. |
| Player | [knight.tscn](../scenes/player/knight.tscn) uses CharacterBody2D, an 18 × 38 box, foot origin and separate Art child. [Controller](../scripts/player/knight.gd) includes acceleration, jump buffering, coyote time, sprint, roll, swing, hurt, depletion, regeneration and respawn. | One swing, also usable airborne. No directional combo, blocking, distinct plunge, gear stats, spells or level system. |
| Encounters | [ward.gd](../scripts/ward.gd) draws both ward and shrine. A hostile ward takes two sword hits. It charges within 74 px and checks a 58 px range after 0.89 s. A hit costs the knight 25 HP. | No locomotion, general AI, boss phases or room reset model. Destroyed wards free themselves. Respawning the knight does not recreate them. |
| Recovery | Crossing y > 400 or receiving `died` calls the same respawn routine. The middle shrine heals and changes the in-memory return position. The last only heals. | No currency loss, persistent checkpoint, travel network or automatic saving. |
| Art and HUD | [Knight drawing](../assets/sprites/knight_art.gd), [sky](../assets/environment/sky.gd), [masonry](../assets/environment/masonry.gd), [fire](../assets/environment/fire.gd) and [vitals](../ui/vitals.gd) use GDScript drawing. The camera follows x and adjusts for higher landings. | The Nave still draws its own fire. The Aseprite torch is a separate example. |
| Torch pipeline | [Source](../art_source/environment/props/gothic_torch.aseprite), [Lua generator](../tools/aseprite/create_gothic_torch.lua), [PowerShell export](../tools/export_art.ps1) and [Godot builder](../tools/godot/build_sprite_frames.gd) are present locally. [JSON](../assets/environment/props/gothic_torch.json) and [SpriteFrames](../assets/environment/props/gothic_torch_frames.tres) describe eight 32 × 48 cells at 100 ms, tag `burn`. | Export is manually invoked. It needs a saved source, tags and untrimmed, unrotated frames. |
| Preview | [torch_preview.tscn](../scenes/tests/torch_preview.tscn) references the generated resource at 1× and 4×. L switches illumination, Space pauses, arrows step, Esc exits. | An inspection scene with its own input, lighting and wall. It does not replace the startup scene. |

### Current gameplay bindings

| Action | Keyboard or mouse | Xbox mapping in settings |
|---|---|---|
| Move | A / D | Left stick horizontal or D-pad left / right |
| Jump | Space | A |
| Sprint | Shift | LB or right trigger |
| Roll | Ctrl | B |
| Sword | Left mouse | X or RB |
| Quit | Esc | Menu |

Menu currently quits immediately. Revisit that binding before adding menus and saves. Physical controller behavior, simultaneous input, remapping and accessibility support remain to be exercised on hardware.

## Previously reported validation

| Evidence | Historical result | Coverage limit |
|---|---|---|
| [Gameplay suite](../tests/integration.gd) and local `.godot/torch-review/integration.log` | 32 checks, 0 failed | Fixed-frame synthetic input, actions, damage, two jumps across gaps, checkpoints, camera and boundaries. Several cases reposition the player directly. |
| [Torch suite](../tests/torch_art.gd) and local `.godot/torch-review/torch_art.log` | 20 checks, 0 failed | PNG, JSON, atlas, timing, synchronization and controls. Does not itself open the source in Aseprite or rerun export. |
| Prior editor and CLI work | Godot 4.8 stable, Aseprite 1.3.18.7 x64, 56 cels, seven layers, repeated identical export and visible preview reported. Retained local render log identifies Intel OpenGL Compatibility. | Ignored logs are machine-local. No claim that windows are still open, binaries are on PATH or another machine is ready. |

The checks above were **not rerun here**. Use the [future validation procedure](TECHNICAL_ARCHITECTURE.md#validation-procedure) for implementation work. Capture the revision, untracked dependencies, hardware, test totals and failures on each run.

## Direction and next action

The owner approved an original four-direction dark fantasy action RPG, deliberate combat, extensive builds, editable pixel art and preservation of the prototype. The named setting, region graph, bosses, balancing, technical contracts and release scope are proposals. Nothing in the [roadmap](DEVELOPMENT_ROADMAP.md) beyond the repository baseline is evidence of completion.

**Next, after approval** — establish a repeatable movement and input baseline in isolation. Keep the current Nave and torch tests as controls. Confirm controller ergonomics and vertical movement expectations before committing to room dimensions.
