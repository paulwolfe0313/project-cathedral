# Technical architecture | From one course to connected rooms

## 4D.3 · Prison state and ownership

[Second Count](../scripts/count/second.gd) is owned by the campaign session. [Layout](../scripts/count/layout.gd) provides district rooms. [Places](../scripts/count/places.gd) owns the moving supports. [The officer](RUSK.md) owns one seeded decision stream and two beds with one falling mass. No parallel player controller. [Descent](COUNT_HERO.md) uses pre-solver speed and real contacts. The shared approach loader prepares adjacent prison textures one at a time, including the deduplicated Rusk page from the Ropewalk. Room exit releases locks, presentation, voices and transient hazards. See [save migrations, timings and test commands](SECOND_COUNT.md). Preserve the 4D.2 disk laboratory. All new persistent trials go to the 4D.3 tree only.

> **4D.2** · [Session, v2 Chronicle and recovery](PRISON_OPENING.md#state-and-recovery) cover production. Use `-- --trial --intake` for an isolated campaign and `-- --trial --intake --intake-slot` for disposable disk testing. Existing v1 characters stay at their district font. The [body solver](WATCHMAN.md#collision-rules) runs on physics ticks.

> **Held Sea update** · The [world review](HELD_SEA.md) describes layered regions, bounded adjacent-room loading and the optional grip. The [audio guide](AUDIO_PIPELINE.md) covers local event playback, the music director, offline recovery and credit controls. Both trial studios use isolated state.

> **Phase 3D and 4A** · [Field guide](VESPER.md) documents live sweeps, posture timers, isolated save guards, the native Vesper controls, optional v1 survey and marker fields, reproducible art exports and profiling. The renderer and world resolution are unchanged. Use `-- --trial` for all development playthroughs.

> **Phase 3C** · The demo preloads shared compact actor pages. [FoeMotion](../scripts/demo/foe_motion.gd) reads marker positions and variable cel timing for rendering and combat. [Room](../scripts/demo/room.gd) combines baked static vaults with live geometry, sky, light and props. See [runtime assets and measurements](ENEMY_STUDIO.md) for rebuilds, timings and limitations. The original course remains separate.

> **Phase 2 implementation** · The demo retains one knight, camera and HUD. Session swaps one room subtree using paired destination names. A versioned local snapshot restores the last font. The original course can still be run directly. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Assessment and proposal** · The audit describes local files at the [status snapshot](PROJECT_STATUS.md). Everything after the audit is a future design unless identified as an existing command. No new classes, resources, autoloads, save files or room scenes have been implemented for this plan.

## Prototype audit

Keep the present combination of Godot 4.8, GDScript, GL Compatibility, Git, editable Aseprite sources and headless tests. The small scenes and direct physics make useful reference fixtures. Preserve a stable baseline while testing alternatives in separate scenes.

| Verified evidence | Expansion risk | Smallest useful change to evaluate later |
|---|---|---|
| [Nave construction](../scripts/nave.gd) holds global coordinates for spawn, two shrines, 14 stones, blockers, wards and candles. Platform height under 50 selects one-way behavior. | Layout, collision rules and decoration are inseparable. Loading another floor or a room to the left would reuse unrelated blockers. | Extract one test room with explicit local geometry, surface type, bounds, named exits and spawn markers. Keep the Nave as a control. |
| [Camera](../scenes/levels/nave.tscn) has x limits 0–2560, bottom 360. The script follows x, clamps target y to 130–180 and subtracts (320,180) for sky scrolling. | Tall shafts, negative coordinates, different aspect ratios and vertical returns can show void or hide a landing. | Derive limits and parallax origin from the active room and actual viewport. Test one narrow room and one shaft before general streaming. |
| `knight.position.y > 400` is always a fall. Checkpoints are positions. The last shrine heals without binding. | A legal descent would respawn the player. A point alone cannot identify a safe return after unloading. | Distinguish an exit volume, a lethal hazard and a safe ledge. Store a room plus an anchor, with a dry fallback. |
| [Knight](../scripts/player/knight.gd) mixes input, physics, stamina, deadlines, damage and reset. Maxima and action timings are literals. Respawn clears some timers but leaves grace and recovery to their next updates. | Attributes, load and action cancellation can drift. A stale timer can cross a transfer. | Characterize behavior first. Consolidate a reset contract, then extract one tuning definition and separate intent from physics while comparing identical inputs. |
| `sword_hit` broadcasts a global rectangle once to each wired ward. [Ward](../scripts/ward.gd) has fixed HP and pulse rules, a direct player reference, drawing and a shrine flag. Its ring is drawn 20 px above the point used for distance. | Broad fan-out, no occlusion or target history, fragile geometry and mixed friendly/hostile roles. Ring alignment deserves a test. | Use a local strike query and target contract when the second enemy arrives. Isolate shrine interaction. Check body centers against the authored tell. |
| [Vitals](../ui/vitals.gd) finds `../../Knight`, divides values by 100 and redraws each frame. [Knight art](../assets/sprites/knight_art.gd) reads parent fields and timers. | Reparenting, different maxima or swapping art could break presentation. | Inject a read-only view of current and max values. Supply action progress and facing to an interchangeable visual child. |
| [Masonry](../assets/environment/masonry.gd) repeats fixed world spans and ground y. Fire expects an active camera. The [torch preview](../scenes/tests/torch_preview.gd) assumes its own nodes and eight-frame art. | A global procedural backdrop becomes expensive and inaccurate across regions. Preview code brings its own UI and input. | Author per-room art bounds, reuse the generated torch frames independent of the preview, and profile lights and redraws before pooling. |
| [Integration tests](../tests/integration.gd) load the configured main scene, find fixed child names and teleport to map coordinates. [Torch tests](../tests/torch_art.gd) depend on locally untracked assets. | Legitimate layout changes could mask a behavior regression. A clean clone may lack the art path. | Retain both suites. Add named fixture tests and one uninterrupted route traversal. Review availability of source, generated resources and UIDs before clean-checkout testing. |

## Ownership before abstraction

**Proposed first boundary.** Let a play session outlive any one room. Keep the knight, camera, HUD and a single active room under that session. A test harness may compose exactly the same children with a tiny fixture. No global service framework is needed. Add a separate component only for distinct lifetime, repeated behavior or independent testing.

| Owner | Mutable state and responsibilities | Avoid |
|---|---|---|
| Session | One character, loaded slot, current world records, transition lock, last safe anchor | Persisting entire scene trees or handing UI a mutable save dictionary |
| Room host | Resolve destination, prepare one room, coordinate entry, update camera and retire prior room | A monolithic map with all actors processing |
| Room instance | Local collision, spawn and exit markers, temporary enemies, encounter state, camera guides, scenery | References to live nodes in an unloaded neighbor |
| Character | Input intent, locomotion, current action, resources, inventory instances and passive allocation | Reconstructing the player on every doorway |
| Combat participants | Strike identity, target history, damage resolution and condition timers | Broadcasting every strike globally or computing damage in animation scripts |
| Encounter director | Local boss phases, arena gates, temporary summons, retreat and reset | Owning global quest flags or award logic |
| World records | Stable facts about discovery, locks, loot, tides, shortcuts, quests and defeated bosses | Using a label or position as identity |
| Presentation | Bind HUD, sprite playback, camera kick, local light, particles, audio and prompts to confirmed state | Deciding whether damage, loot or an unlock happened |
| Save adapter | Validate, migrate, encode and recover a per-slot snapshot | Owning combat, movement or menu flow |

Prefer a direct call for a command with a result, such as trying to equip an item. Use a typed signal for a fact with multiple consumers, such as a completed health change. The parent wires rooms on activation and disconnects session subscriptions when they retire. Keep one authority per value. A result must remain correct when no visuals or sound are present. Introduce an autoload only if a proven lifetime extends across sessions, such as durable preferences.

### Definitions, instances and identity

Author reusable tuning as typed custom Godot Resources once a second consumer or a real variant justifies one. Treat loaded definitions as immutable shared data. A room can reference its local enemies and art. Keep the global topology catalogue small, with IDs, lightweight metadata and scene paths. Avoid hard resource references from each room to all neighbors, which could pull in the entire graph. Resolve paths at load time and ensure release export includes every dynamically loaded room.

| Definition family | Example fields | Runtime counterpart |
|---|---|---|
| Room, exit, region | Stable IDs, bounds, anchor, destination, access condition, camera profile, audio palette | Current scene, active crossing and small room delta |
| Character, move, enemy | Movement tuning, attack windows, damage channels, sensing, legal transitions | Meters, motion, local state machine, target and cooldowns |
| Encounter | Arena markers, phase graph, permitted moves, reset policy, reward key | Current phase, reservations, projectiles and hazards |
| Item, recipe, passive | Definition ID, costs, requirements, effect records and UI keys | Instance ID, quantity, investment and allocation set |
| Dialogue, quest | Entry conditions, alternatives, named outcomes, grants | Seen nodes, commitments and applied outcomes |
| Visual or sound profile | Tag bindings, anchors, material cues, buses and reduced effects | Playback, mix, emitter lifetime and culling |

Separate four identities. `item.gauge_pike` denotes a definition. An acquired copy has a unique instance within a save. `sump.pike_cache` denotes its one-time source. `sump.west_landing` denotes a safe spatial anchor. These identifiers are examples. Use durable authored IDs for world objects and unique generated IDs for runtime instances. Do not serialize NodePaths, instance IDs from the engine, localized names, array offsets, scene filenames or Godot import UIDs as gameplay identity. A display rename leaves the ID intact. Duplicating a placed pickup requires a new placement ID.

Validate global uniqueness, known definitions, bidirectional exit pairing where intended, allowed one-way declarations, legal spawn surfaces, gate reachability and migration aliases. Flag an unexpected dangling reference before shipping a content build.

## Loading and travel

1. **Resolve.** Check the exit ID, player state and linked conditions against a snapshot. A sealed crossing leaves the player in control. One transition token guards against simultaneous contacts. A valid downward exit wins over accidental fall logic.
2. **Prepare.** Select one likely neighbor by approach. Start with a short masked doorway and bounded synchronous load for the fixture. Profile before adding threaded prefetch. With asynchronous loading, stage resources off the active path and attach scene nodes on the main thread. Ignore stale completions after cancellation.
3. **Stage.** Keep the current room valid. Instantiate the destination with simulation and input disabled. Apply water level, gates, claimed loot and encounter outcomes before exposing a frame. Resolve the arrival marker, facing and collision clearance. If the marker is invalid, cancel safely or select an authored dry fallback.
4. **Commit.** Move the existing knight once. Clear stale attack, input, transient hit targets and unsafe velocity. Carry momentum across explicitly marked continuous shafts only. Apply camera bounds, reset smoothing on discontinuous transfers, update ambience and discovery, then enable the destination. Suppress return triggers until the player clears the arrival zone.
5. **Retire.** Freeze the old room, release subscriptions, transient effects, timers and node references. Retain only durable facts. Allow saving the new safe location after success. On load failure, roll back to the origin with input restored. Never persist a half-transfer.

Initially cap residency at one simulated room plus one staging neighbor. Split very long shafts into connecting segments if measured load or camera needs justify it. Avoid loads on blind falls without a prepared landing. Distant regions can represent roaming bosses or tides as facts evaluated on entry. No continuous offscreen simulation is required.

**Camera rules.** Define bounds on four sides, landing look-ahead, a vertical dead zone and optional shaft or arena guides. Center rooms smaller than the viewport with authored padding. Support negative world positions and viewport expansion at other aspect ratios. Show the landing before a committed drop. Keep jump steadiness from the prototype. Restore the previous profile on retreat, death or exit.

## Persistence and recovery

Plan a small versioned record before building doors. Ship an in-memory trial first, then test a real disk round trip well before content expansion. Keep settings separate from characters. Support one slot through the slice and multiple isolated slots with previews, play time and cycle identity later. Use the engine's user data area for future game saves. Never store live progress inside a tracked project file.

| Snapshot section | Record | Restoration rule |
|---|---|---|
| Header | Schema version, content revision, slot ID, cycle and monotonic revision | Validate structure first. Preserve unknown newer data and refuse unsafe writes. |
| Character | Permanent attributes, health policy, wallet and cache, earned point sources, purchased node IDs, inventory, equipment and traversal flags | Verify counts, ownership, compatibility and connectivity. Recalculate derived stats. |
| Location | Last bound font, last safe room and entry marker | Load at a safe marker. No suspended attacks, transient lift positions or mid-boss restores. |
| World | Visited rooms and edges, used fonts, opened gates, lift availability, paired tide state, pickups and victories | Store sparse deviations from authored defaults. Shared gates have one record for both faces. |
| Narrative | Quest stages, chosen outcomes, NPC services, ending and issued rewards | Apply outcomes before spawning NPCs. Never replay the reward during restoration. |

Use explicit world transactions for a pickup and its inventory grant, death and cache debit, boss clear and material, or skill refund and stat rebuild. Repeating the same claim must be harmless. Record the result once. Rest and lethal respawn restore ordinary enemies. Define room re-entry separately so crossing a doorway cannot repeatedly award a one-time reward. Keep ordinary kills in session memory until rest or lethal respawn. Restore ordinary enemies on a cold load and protect the safe spawn. Preserve the saved wallet and cache.

Queue saves after binding, stable room changes and significant transactions. Serialize a consistent snapshot, write a temporary sibling, read and validate it, then promote it with a known-good backup. Test the target platform's replace behavior under interruption. Keep the prior good file if validation or storage fails and notify the player. Serialize writes so an old asynchronous completion cannot overwrite a newer snapshot. On load, try the newest valid revision, offer backup recovery, and never silently reset a character.

Migrate a copy one schema step at a time. Preserve the original, alias retired IDs, refund removed passives, and relocate removed anchors to named fallback fonts. Keep fixtures for every supported version. Test malformed data, future versions, orphan gear, unknown flags, interrupted writes and slot isolation. Save format, timing, recovery and NG+ carryover need review before public saves become a compatibility promise.

## Gameplay boundaries

- **Player and combat.** Separate device events from action requests, movement integration and attack resolution. Use a compact locomotion state plus one exclusive committed action. Keep temporary protections as timers. Define event priority and an interruption table before adding more states. The [combat document](COMBAT_DESIGN.md) owns timing and defense.
- **AI and bosses.** Use sensors, last-known-position memory, local states and shared attack definitions. Only introduce group reservations for actual multi-enemy overlap. Phase logic changes move eligibility, arena rules and telegraphs without owning health calculation. Unload cleans up every summoned entity.
- **Inventory, skills and quests.** Commands validate preconditions against draft state and publish one accepted change. Recompute stats from purchased IDs and equipped instances. Quest conditions read stable world facts. Merchants, smiths and dialogue invoke the same grant and spending operations.
- **Animation and effects.** Map an action to a sprite tag, pose anchor and facing. Validate contact alignment against game time. Never use an animation ending as the only way to unlock movement. Reuse light, sound and particle scenes with independent density settings. Cull by camera and active room.
- **Audio.** Let a session mixer own music, ambience, effects, interface and possible voice buses. Crossfade region beds after committed transfer, prioritize warning cues over music and release local emitters on exit. Avoid a separate sound manager for each enemy.

## Validation procedure

These commands are reference procedures for future implementation sessions on the current Windows setup. The documentation pass did not execute them. Run from the project root. A headless import updates generated files, so use it only when the task permits. Substitute the local console path if it has moved.

```powershell
$godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --import
& $godot --headless --path . --fixed-fps 60 --script res://tests/integration.gd
& $godot --headless --path . --fixed-fps 60 --script res://tests/torch_art.gd
& $godot --headless --path . --quit-after 180
```

Inspect each exit status, parse and resource errors, runtime log and final test summary. Stop and diagnose a failure before relying on later results. A forced timeout or engine exit alone is insufficient evidence. The [art pipeline](ART_DIRECTION.md) also needs an export repeat, source inspection and a rendered pass when art changes. Controller mapping checks do not simulate a physical controller.

### Future regression layers

| Layer | Smallest useful proof |
|---|---|
| Definition validation | No duplicate IDs, missing destinations, illegal recipes or unreachable branches. Check both states of every shared gate. |
| Isolated fixtures | Boundary ticks for grace, buffered jump, roll and contact. Simultaneous hits, one-time purchases, refund connectivity and stat round trips. |
| Room and save | Traverse in reverse, cancel a pending load, die at an exit, reload both tide states and recover an older slot. |
| Journey | Walk each route from a fresh character without teleporting. Withdraw from Antler, improve, return and verify a persistent shortcut. |
| Release | Smoke-test an exported build without development tools installed. Verify dynamically referenced rooms, controls, settings, migration and clean startup. |

### Profiling plan

Choose minimum hardware with the owner first. As a proposed 60 fps target, use 16.7 ms as frame interval. Record CPU physics and scripts, GPU frame cost, draw calls, texture memory, peak resident memory, room count, load time and worst visible hitch on a fixed route in an exported build. Report frame percentiles and worst frames separately. Capture warm and cold transitions, a dense effect room, a busy boss and a large passive view. Repeat a loop 50 times after warm-up. Investigate retained rooms or monotonic growth before adding caches. Reduce offscreen work, overdraw and effect counts first. Add pooling or complex streaming only for measured bottlenecks.

**Migration order.** Preserve baseline behavior, characterize movement, prove a reversible two-room fixture, then add a vertical exit, world facts and an early save round trip. Move one real gameplay responsibility at a time behind those tested boundaries. The [roadmap](DEVELOPMENT_ROADMAP.md) gives exit criteria.
