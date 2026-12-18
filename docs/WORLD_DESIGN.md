# World design | Routes through the Held Sea

> **Current prison topology** · The [two approaches and return loops](COUNT_PLACES.md) meet at the common freight landing. The handwheel only changes local water. The old district passage remains reversible. See [The Second Count](SECOND_COUNT.md) for the path from New Game.

> **Phase 4A** · The [district chart](../ui/chart.gd) uses actual room links, fog by horizontal sixths and a marker per discovered room. The sealed cell stays hidden until the plaster falls. [Chart comparison](../reviews/phase_4a/index.html#map) shows the fully revealed layout.

> **Phase 2 implementation** · All eight locations in the first district are accessible. HIGH connects the Sump and court. LOW connects the Market and Loft. The Countercourt brake unlocks the two-way lift. Named chests and the two bosses persist across sessions. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Approved direction** · Nonlinear exploration in four directions, meaningful shortcuts, early danger, reasons to return and a large world with bounded residency. **Proposal** · All geography, gate rules, names and rewards below. The current [Nave](PROJECT_STATUS.md) is one course.

## First playable district

Use an eight-room crossing to test the whole experience. These letters are diagram shorthand. Author stable identifiers separately from display names. A double arrow denotes two-way travel, with conditions in the edge labels. Both boss rooms have an accessible entrance landing and a retreat route.

```mermaid
flowchart TB
    S["S · Saintless Cell · secret relic"]
    U["U · Rope Loft · high channel"]
    W["W · Wax Market · Foundry Key"]
    N["N · Hollow Nave · starting font"]
    E["E · Countercourt · second font"]
    B["B · Kiln Chapel · Pell"]
    D["D · Sump Stairs · tide controls"]
    C["C · Mirror Weir · optional Antler"]
    U <-->|"breakable seal"| S
    W <-->|"LOW · upper walk dry"| U
    U <-->|"ladder"| N
    U <-->|"lift after E brake release"| E
    W <-->|"west aisle"| N
    N <-->|"east gate · Foundry Key"| E
    N <-->|"lower stair"| D
    D <-->|"HIGH · culvert dry"| E
    E <-->|"kiln forecourt"| B
    D <-->|"warning landing"| C
```

The player starts facing the east gate. The bell rope continues above the frame. Candle wax leads left. Water beads fall *up* from the lower stair. Each exit communicates a destination before the map has any ink.

### Room briefs

| Place | Why enter | What changes the next visit |
|---|---|---|
| N · Hollow Nave | Rest at the first font, inspect the gate, reach W to the left, U above and D below. See the lift through its grille. | The east keyway and brass gauge display state at a glance. The font recalls the last confirmed tide. |
| W · Wax Market | Find the Foundry Key hanging from an abandoned till, beyond a shield carrier. A torn invoice sketches the east gate. Allow evasion. | The empty hook remains. In LOW, the channel behind the stall climbs to U. |
| U · Rope Loft | Climb past a dart thrower. A draft disturbs only one section of plaster. See the Nave from above. | Break the plaster with the starter sword to expose S. The lift becomes callable after a visit to E. |
| S · Saintless Cell | Optional hidden chamber. Read the false burial register and find the Surveyor's Lens. | The breach stays open. A chalk cross on the map records the found room without revealing other secrets. |
| D · Sump Stairs | Learn the paired gauges and expose the low culvert. A wet hoofprint crosses the warning landing toward C. | Return dry via D–N in either tide. A sheltered alcove holds the Gauge Pike, a spear that can stop a porter's charge. |
| E · Countercourt | Bind a second font. Release the brake from this side. Approach Pell or examine the reverse of the gate. | The lift links straight to U, even after another tide change. The east gate still needs the key from either face. |
| B · Kiln Chapel | Read wax tracks before committing to Pell. Test deliberate spacing and a destructible hazard. | A cold mould and a one-time reward replace the fight. Leave by the entrance. |
| C · Mirror Weir | Find a much harder optional encounter within two transitions of spawn. The threshold shows its reflection rule from safety. | A cleared pool reveals a crafting component and part of a submerged mural. No mandatory route crosses the arena. |

### The water puzzle

`HIGH` means the held water occupies the **upper** channel. Start here. W–U is submerged, D–E is dry. `LOW` floods D–E and drains W–U. Gauges show the filled vessel, actual water and an arrow toward the passage about to open. Dry landings at N, D, E, U and W offer the same reversible control. A short preview highlights both affected channels before the strike. Never replace the player's choice with a timed reset.

Only the crossings flood. Both landings stay dry. No switch activates during transit, combat commitment or a save restore. A jammed lift can always be recalled to either served floor after release. Losing a fight, reloading or entering from the other side must never silently invert the water.

**Route proofs**

- With no items or boss kills, visit N–D–C, observe the danger and backtrack. Set HIGH at D and take D–E–B. Return via the newly released E–U lift and U–N ladder. No key is required.
- In LOW take N–U–W, pick up the key, return W–N and unlock N–E. Leave the water low. B is available without visiting D or C.
- From E in LOW with no key and a locked lift, set HIGH and leave via D or release the brake. From the secret room, always return to U. Every critical landing has a way out using baseline movement.
- Walk the graph after each gate change. Test both tides, key absent or held, gate shut or open, brake locked or released and both fonts. Reject unreachable legal saves, key-behind-own-lock cases, unsafe falls and required damage boosts. Measure travel times before and after the lift. Revise if it removes no risk or distance.

## Building outward

Make each district approachable from two neighbors where practical. A major loop should alter how a familiar landmark reads. A minor loop should remove one costly obstacle from a return trip. Avoid putting a mandatory sequence of bosses between the player and the next meaningful choice.

From the market, a flooded bell road runs west through the village and forest to the marsh. Roots lift a buried temple back into the upper stacks of the library. From the court, a castle freight line connects volcanic works to the underground city beneath the weir. From U climb the bell towers to a frozen ridge and celestial wreckage. From D descend into crypts, then branch to either the city or the abyss. The library's return lift overlooks the original Nave. These are future connections, separate from the eight-room graph.

### Region studies

These ten studies group the requested environments into production candidates. Only the central district is in the slice. Each has a landmark, a local activity, enemies, a regional encounter hook and a find. The [five boss briefs](BOSS_DESIGN.md) are the only named encounters under review. Other hooks describe possible roles for later production.

| Region, palette and evidence of earlier life | Traversal, threat and weather | Population and encounter hook | Hidden reward and sound |
|---|---|---|---|
| Hollow Nave and belfries · midnight blue, wax red, old gold. Rope grooves cut through carved saints. | Ladders, lift, paired channels, swinging clappers, dust and embers. | Wax porters, quill throwers and wards. Pell tests the kiln. | A false wall hides the Lens. Breathing pipes, rope strain and isolated brass notes. |
| Reedwake village and drowned ruins · slate, verdigris, pearl. Fishing nets span upstairs rooms. | Dive through shutters, ride a sluice, avoid surge jets. Rain, ripples and broken reflections. | Netters and stranded eel riders. The Antler patrols the weir at the district border. | A submerged pantry holds a netted buckler. Bowed glass and hull knocks. |
| Ash Orchard and root temple · black jade, copper leaves, pale bark. Branches grow through wedding arches. | Swing vines, brace in wind and spot thorn traps in leaf fall. | Bark mimics and moth swarms. A roaming canopy hunter can be tracked by its shed skin. | Swing behind the canopy for a resin grip. Reed flutes, branches and wingbeats. |
| Alum Fen · bruised violet, sulfur green, bone. Abandoned dye vats line a stilt road. | Pivot reed rafts between poison plumes. Low fog and bubble bursts show safe intervals. | Masked dyers and gas bladders. An optional distillery dungeon pits the player against a vent controller. | Drain a vat for a filter amulet. Glass taps and a low pump rhythm. |
| Salt Archive · ink, chalk and copper. Library shelves are stacked on book presses above flood lines. | Counterweighted platforms, rope climbs, falling type and paper dust. | Indexers and animated folios. A sealed reading room tests the player's memory of routes. | Align marginal glyphs for a hidden magic branch. Prepared strings, quills and turning gears. |
| Sable Keep and Rime Stair · lead blue, snow white and rust. Castle siege engines now pull pilgrims up a mountain. | Wall jumps between turrets, gusts and ice shelves. Snow reveals wind direction. | Kite guards and lance infantry. The Unhoused Regiment crosses the pass. | A doubled-back rampart holds a kite cloak. Drum signals, chain rattle and thin wind. |
| Emberworks · basalt, sulfur orange and iron oxide. Foundry moulds hang above volcanic caverns. | Time ore skips and cooling beds. Read heat cracks under smoke, fire and floating slag. | Ladle keepers and slag hounds. A forge trial uses redirectable pours. | A cold chimney hides an infusion die. Hammer polyrhythms and furnace draw. |
| The Lower Borough · dusty indigo, limewash and ochre. An underground city uses tomb doors as shop counters. | Hidden crypt stairs and catacomb doors bolted from inside. Dust reveals pressure waves. | Bell thieves and grave porters. A debt collector locks routes during its hunt. | Tap a hollow lintel for a merchant ledger. Footfall echoes and muted street songs. |
| Inverted Choir · blue-black, sun gold and opal. A corrupted sanctuary hangs among celestial hulls. | Air dash between drifting ribs. Lightning outlines landing edges, with a static alternative. | Sailcloth fliers and mirror guards. The Noon Engine changes the arena's shadow. | A broken window leads to a radiance focus. Divided voices, thunder and long silence. |
| Anchorless Deep · near black, cold teal and blood coral. Anchor chains vanish upward from an abyssal prison. | Buoyancy wells, breath pockets, crushing currents and falling curtains of water. | Blind trawlers and lantern decoys. Mother of Soundings waits behind a hidden descent. | Follow bubbles against the flow for an echo relic. Submerged drum, sonar knocks and muffled currents. |

### Traversal and discovery rules

- **Baseline proposal.** Walk, run, sprint, jump, roll, backstep, crouch and drop deliberately through designated platforms. Test ledge grab and climb with clear handholds, buffered release and a headroom check. A climbable ladder or rope can be left at either end. Never bind a drop and an interaction to the same ambiguous input.
- **Beyond the slice.** Introduce wall jumping on paired scarred walls, then unlock double jump and air dash through independent excursions. Show an enticing out-of-reach balcony before granting each. Add swinging vines and ropes, surface swimming and diving with readable air pockets. Mark capability checks by permanent traversal flags independent of gear, carry load or refundable passives.
- **Locks.** Label a key's matching motif on both faces and its inventory entry. An opposite-side bolt shows the bar from the near side. A breakable wall carries two clues such as moving dust and a hollow tap. Avoid critical secrets requiring attack spam. Puzzle resets return props to usable positions without relocking solved doors.
- **Map.** Reveal visited room outlines, elevation, used lifts, known blocked exits and directional gates. Distinguish a sighted doorway from a visited room. Allow pins and filters with a controller. Draw stacked spaces with floor isolation. A route preview must account for current water and discovered connections only.
- **Fonts and travel.** Unlock travel later between visited, linked fonts after restoring a relay. Keep the first route and its return meaningful before enabling travel. Reject travel during danger or a transfer. Confirm destination safety under current decisions.

### Runtime and presentation

Load the current room and prepare at most one plausible neighbor initially. Preserve doors, switches, map, loot and decisions outside the scene. Use authored safe arrival points and separate lethal volumes from ordinary drops. See [room and persistence contracts](TECHNICAL_ARCHITECTURE.md).

Use distant silhouettes, playable walls and sparse near foreground on separate parallax planes. Keep moving trees, wind, water, falls, lit fog, lightning and particles subordinate to contact edges. Moving platforms own their collision motion. The [art guide](ART_DIRECTION.md) defines reduced-effects variants. Test each room in both traversal directions, both tide states where applicable, lighting off and audio muted.
