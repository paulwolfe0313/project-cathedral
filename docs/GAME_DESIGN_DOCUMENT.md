# Project Cathedral | Game design document

> **Current campaign** · [The Second Count](SECOND_COUNT.md) extends the Ninth Intake. Follow its save, discovery and physical traversal rules for the playable prison. The two original district bosses retain their existing AI.

> **Current slice** · [The Held Sea combat and interface guide](VESPER.md) describes the implemented 15 attack forms, posture, the redesigned HUD and journal, the 15-pane Rose Window and eight-location map. [Playtest](PLAYTEST.md) lists active inputs.

> **Phase 2 implementation** · The Held Sea demo is now the default scene. All eight district rooms, two bosses, two fonts, equipment, six attributes, a 15-node Rose Window and a single local slot are playable. The single-room Nave remains a regression fixture. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Design brief** · Owner direction is recorded below. The setting, named characters, rules and scope that follow are proposals for review. For the actual build, see [Project status](PROJECT_STATUS.md).

## Approved creative direction

Build a premium, original 2D side-scrolling dark fantasy action RPG. The player should have the freedom to choose a dangerous route, learn why it is dangerous, leave with a useful discovery and return better prepared. Deliberate Soulslike combat, Metroidvania traversal and deep build choices should reward the same curiosity. The cathedral prototype sets the initial visual direction.

Draw lessons from the route design and encounter commitments of *Dark Souls*, the vertical pixel staging of *Blasphemous* 1 and 2, the mechanical variety of *Black Myth: Wukong*, the freedom to walk away in *Elden Ring* and the build experimentation of *Path of Exile*. Create original maps, characters, silhouettes, enemies, passive layouts, language, animation, audio and music. A reference is a question about player experience. Keep its identifiable content out of the game.

## Proposed identity | The Held Sea

A fishing town built its cathedral below a sea that hangs in the sky. Bells hold the water up. For generations, each district has paid for dry streets by letting someone else's streets drown. Now a bell has fallen through the nave. A school of fish hangs motionless in the scaffolding. Someone has nailed the names of the missing to the rungs of the flood ladder.

Play a former sluice keeper returning in the riveted funeral armor once used to walk the seabed. The first mystery is practical. Why do the flood marks on both sides of the same gate show the same date? The larger question is who should decide where the water goes. Let the player answer by moving through the town, helping its inhabitants and operating its machinery.

**Signature interaction.** Strike a tide bell at a dry landing to transfer water between two linked passages. A brass gauge shows which will drain. Watch the routed water arrive through windows in the next shaft. One way opens as another closes. The player can always reverse a local change from dry ground. Permanent story decisions use a separate, explicit confirmation. This rule gives bells a function in navigation, a rhythm in combat and a consequence in the fiction.

### A first visit

1. At the Hollow Nave font, see a locked east gate, a market sign pointing west, wet steps down and a ladder moving in a draft above. Through the grille a lift is visible on the wrong side.
2. Follow the market sign for a key, or climb down and work out why a chain rises as the water falls. A third route leads up to a loft where an engraved wall sounds hollow.
3. Below the steps, an antler moves in a reflection before anything moves on the bank. Retreat with no penalty for declining that encounter. The market still has a route forward.
4. Reach the Countercourt by key or drainage. Release the lift from this side. From its platform recognize the broken rose window seen from the start.
5. Learn to cut a burning wick in the Kiln Chapel. Bring the reward to a font, change a build, and decide whether to follow the antler back into the weir.

Use this sequence as one playtest route through the proposed eight-room slice. The current Nave remains the separate one-room reference.

## Experience criteria

| Promise | Design consequence | Test during play |
|---|---|---|
| A place that fits together | Reuse a landmark at different elevations. Give a difficult outbound route a shorter return. | Can a player predict the lift destination before riding it? |
| Danger with an exit | Signal threat before commitment. Keep regional power fixed, offer scouting and safe retreat. | Can a player decline the weir, improve elsewhere and find it again without a guide? |
| Failures teach something | Give each damaging move a recognizable commitment cue and a viable answer with basic gear. | After a death can the player describe a different response? |
| Builds change behavior | Make equipment change reach and timing. Give powerful passives an explicit opportunity cost. | Do two builds solve the same attack differently? |
| Beauty supports play | Reserve the clearest value edges for the knight, surfaces and imminent hits. | Is a low sweep still readable in amber light, fog or grayscale? |

### Play loops

- **Seconds.** Read a posture, choose range, spend stamina, punish or disengage. A short recovery is an invitation to decide how much risk to take.
- **Excursion.** Choose an unvisited exit, read clues, risk loose brass, find equipment or a route and return to a font. Let a shortcut be a worthwhile reward even with an empty purse.
- **Region.** Learn the local environmental rule, change access, meet its inhabitants, challenge a keeper or pursue a different objective. Reveal more distant connections as capabilities grow.
- **Campaign.** Assemble enough independent witnesses to challenge the source of the Held Sea. A candidate structure needs three of five district testimonies, each attainable by a confrontation or a local resolution. Prototype no campaign quota until the slice demonstrates real route choice.

## Systems and scope

| Design owner | Slice proof | Future goal |
|---|---|---|
| [World](WORLD_DESIGN.md) | Four exits, two routes to the court, a key, paired channels, loft lift, secret and two fonts | Connected regions, optional dungeons, travel network and ability returns |
| [Combat](COMBAT_DESIGN.md) | Precise movement, light and heavy timing, roll, guard, two mobile foes and a ward | Full traversal, weapon arts, counters, spells, summons and coordinated enemies |
| [Bosses](BOSS_DESIGN.md) | Pell and the optional Antler Below | Story, hidden, roaming and endgame encounters |
| [Progression](CHARACTER_PROGRESSION.md) | Spend brass, level, recover a loss and try two builds | More archetypes, respecialization and replay |
| [Rose Window](SKILL_TREE_DESIGN.md) | Fifteen purchasable nodes, two routes between specialties and reversible commitments | Hundreds of choices, secret panes and navigation tools |
| [Equipment](EQUIPMENT_DESIGN.md) | Find and equip contrasting weapons and a relic | Full armor, forging, elemental choices, boss crafts and visible loadouts |
| [Art](ART_DIRECTION.md) | Production knight action sample, readable water, architectural scale and original boss cues | Full biome art, environmental motion and coordinated audio |
| [Architecture](TECHNICAL_ARCHITECTURE.md) | Bounded room loading, safe transfers, stable identifiers, one durable save path | Multiple characters, migrations, larger state and performance tools |
| [Roadmap](DEVELOPMENT_ROADMAP.md) | One end-to-end route and a harder optional branch | Evidence-based content budget through release |

### Rest, death and return

Fonts are dry stone basins where the player can bind a checkpoint, restore resources, refill a limited healing vessel, spend brass and review discoveries. Show what will reset before rest. Leave doors, lifts, defeated bosses, equipment and named decisions intact. A pit returns the player to a safe ledge, a lethal hit returns them to a bound font. Detailed loss and recovery rules live in [character progression](CHARACTER_PROGRESSION.md). Always give a stranded character a route to a known font.

### People, quests and endings

**Future example — The Last Inventory.** Iven, a market recorder, asks for seven lead nameplates. A smith recognizes three as ballast seals. A merchant offers to buy the whole lot. Before spending them, compare the list with empty beds in the upper refuge. Giving the plates back to families opens a shelter and an eyewitness account. Delivering the seals to the smith repairs a freight platform and changes where the merchant trades. A hidden third resolution uses rubbings from the sealed cell to expose the false register. Give each route a comparable service and an observable change on return.

Use short conditional exchanges, a log in the speaker's own words and optional item lore. Record what the player saw, what they promised and which mutually exclusive result they chose. Missing a hidden step may change a reward. It must leave a viable story route and access to essential services. Resolve each quest outcome and reward once. Telegraph any permanent world change, preview affected routes and provide a last opportunity to back out.

Proposed endings let the player maintain the unequal dry districts, release the sea after evacuating reachable communities, or share control between rebuilt bell stations. Revisit the same few streets to show the outcome through waterlines, occupants and music. Keep the final act explicit. Collectible records deepen understanding. Achievements can recognize discoveries, alternate solutions and mastery without gating progression. Offer New Game Plus after a clear save and confirmation. Preserve the completed slot and support postponing the next cycle.

### Interaction, access and presentation

Target full keyboard and mouse and Xbox parity from boot to credits. Use action-based prompts, configurable bindings, analog dead zones, hold or toggle options and an explicit cancel path. Never rely on hover. Map, inventory, dialogue, tree and save selection need predictable focus and a route back. Surface health, stamina, healing and relevant magic in play. Keep long comparisons in menus. For a proposed offline single-player game, pause gameplay during inspection.

Pair danger cues with motion, shape and sound. Plan scalable text independent of world pixels, contrast options, captions with source direction, reduced motion and flashes, vibration and shake sliders, configurable timing assistance and remappable inputs. Expose separate music, effects, ambience and dialogue levels, display mode, integer scaling choices, effects density and brightness calibration. Save preferences independently of the character. Test muted, seated at a distance, keyboard-only and controller-only.

## Owner decisions

These recommendations give the documents a common example. They are open for revision. The approved ambitions do not imply approval of a particular story, count or budget.

| Decision | Recommended starting point | Decide before |
|---|---|---|
| A. Identity | The Held Sea, a sluice keeper and reversible local tide bells | Narrative lock and the first art commission |
| B. Slice scope | Eight rooms, Pell as an approachable objective, Antler as optional, no mandatory boss chain | Room production |
| C. Feel and inputs | Preserve current jump and roll as the comparison, evaluate a separate run speed and replace immediate Menu quit with pause in a future build | Movement changes |
| D. Stakes and progression | Recoverable brass, forgiving pits, fixed encounter strength, inexpensive refunds and no permanent class | Economy or save schema lock |
| E. Production | Start with offline single-player Windows PC and the existing 640 × 360 baseline. Select minimum hardware, target frame rate, audience, accessibility options, platforms, staffing and budget. | Performance sign-off and production estimates |
| F. Campaign | Multiple district solutions, divergent endings and optional NG+. Review regional count and the amount of equipment art against measured production costs. | Expansion beyond the slice |

No new gameplay work starts from this document alone. Agree on the next milestone and its scope with the owner first.
