# Combat design | A hit the player can explain

> **4D.3 accepted** · [Rusk](RUSK.md) holds the lane while planted. The same dodge becomes a low slide only with room beneath a raised officer and a valid exit. The [shared drink and fall rules](COUNT_HERO.md) let a fresh legal roll cancel through tick 41. Tick 42 heals and spends together. Keep the 140 ms attack buffer and the promoted 22-tick roll. Use the original comparison for earlier behavior.

> **4D.2** · Version 4 is the campaign baseline. Its 367 ms roll changes sides through one eligible foe only when the remaining distance, support and clearance allow it. Body contact alone is harmless. See [collision and interruptions](WATCHMAN.md#collision-rules), [weapon contacts](LOT_47.md) and the archived [comparison ledger](COMBAT_REVIEW_4D1.md).

> **Implemented in Phase 3D** · [Strike table and test drills](VESPER.md) cover the live 15 forms, 140 ms single buffer, reciprocal cover, posture recovery and deliberate Q or R3 critical attacks. See [the combat recordings](../reviews/phase_4a/index.html#combat). Earlier design targets below remain proposals where they differ.

> **Phase 3C** · The Wanderer retains the 30–63% directional strike interval and per-target hit history. Enemy attacks use four marked release frames inside 16-cel actions. The [Vial and combat guide](ENEMY_STUDIO.md) covers the interruptible 700 ms sip, pose-based regions, stagger, coordination and effects. F7 shows geometry. K toggles cosmetic feedback.

> **Phase 2 implementation** · The demo supports a three-hit chain, charged and directional strikes, rolling, stagger, damage, flasks and two bosses. Dedicated guard, parry and perfect block are future work. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Approved direction** · Deliberate, responsive combat with readable counterplay. **Proposal** · All new moves, timings, effects and tuning rules below. Preserve the [current controller](../scripts/player/knight.gd) as the initial comparison.

## Baseline in the repository

At full input the controller targets 143 px/s and 230 px/s sprint, with 1,400 px/s² horizontal acceleration, a −441 px/s launch and 1,130 px/s² gravity. Coyote time is 90 ms, jump buffering 120 ms. These figures describe a feel to test. Do not decide production gap widths from a formula alone. Record running starts, neutral jumps, late takeoffs, interrupted acceleration and landing margins.

| Current action | Timing and price | Consequence for design |
|---|---|---|
| Sword | 330 ms total, 16 stamina. Emits one 62 × 48 bounds check when remaining time crosses 220 ms, about 110 ms into the swing. | This is a single sample. Measure whether the active pose actually coincides with contact. |
| Ground roll | 320 ms, at least 270 ms of protection from roll start, 24 stamina. | The final recovery is vulnerable. Preserve this comparison before testing shorter windows or load effects. |
| Sprint | 21 stamina/s on ground. After spending, regeneration waits 580 ms then restores 33/s. | Depleting stamina locks sprint until above 20. Do not silently change exhaustion while adding other actions. |
| Damage | Current hit takes 25 of 100 HP, applies knockback, 230 ms hurt and 1.1 s invulnerability. | Four unprotected hits are lethal. Use the ward to compare timing. Tune each new foe for its own role. |

## Player action model

Read intent every physics tick. Distinguish locomotion, one committed action and transient conditions such as hit protection. A successful action spends its cost once. Invalid input cannot consume a charge or energy. Buffer one next attack during the eligible late recovery window. Discard stale input on death, room transfer and menu entry. Give a simultaneous lethal hit priority over input and define a consistent trade rule for hits already active on the same tick.

| Situation | Proposed rule | Playtest concern |
|---|---|---|
| Free movement | Analog walk and full-tilt run. Offer a walk modifier on keyboard. Sprint needs explicit input. Permit jump grace and a buffered landing jump. | Short steps at edges and direction reversals should feel predictable at different display rates. |
| Defense | Direction plus dodge rolls. Neutral dodge can backstep with less travel. Guard faces the threat. Crouch reduces profile only with physical clearance to stand. | Neutral dodge and facing changes need a comparison against the current roll. Never leave the player embedded in a ceiling. |
| Traversal | Down plus jump drops through a marked one-way surface. Up engages ladders on alignment. Grab only valid ledges, then climb or release. | Prevent automatic grabs during a plunge. Keep failed drops and normal jumps distinguishable. |
| Air | Jump light keeps some momentum. Down plus heavy commits to a plunge until landing or interruption. Wall jumps, double jumps, dash and swinging require separate availability checks. | Never allow repeated weapon swaps to reset a spent air action. |
| Water and ropes | Later, use a restricted thrust or quick release while swimming or climbing. Diving and swinging have clear disengage prompts. | Keep an escape independent of magic, stamina build or equipped weapon. |
| Interaction | A deliberate contextual input selects a named door, lever, font or NPC. Require release before a second use. | Show the selected target before committing, including at a busy landing. |

Keep current bindings while testing. Future mapping should separate light, heavy, guard, dodge, jump, sprint, interact, skill, heal, aim and pause without requiring pointer hover. Try RB / RT for light / heavy, LB for guard, X for interact and a stick press or configurable hold for sprint. **This conflicts with current bindings.** Compare presets on real hardware and obtain owner approval before remapping. Provide toggle alternatives, rebinding, conflict resolution and device-specific prompts.

### Offensive commitments

An attack has a tell, commitment, active contact windows, recovery and allowed transitions. Once the tell commits, preserve facing unless a particular move pays for tracking. Author each window relative to gameplay time. Animators supply contact poses and frame durations. Validate at 60 physics ticks per second and slow render rates. The numbers below are initial experiments.

| Action | Startup / active / recovery | Cost | Tactical purpose |
|---|---|---|---|
| Straight sword light | 110 / 50 / 170 ms | 16 stamina | Compare a short swept arc against the current single sample. Allow a second cut on a fresh press. |
| Heavy cleave | 320 / 90 / 350 ms | 30 | Break posture during a long opening. Misses are punishable. |
| Held heavy | Add up to 550 ms before release | 30 plus up to 12 | Raise stagger and reach with an audible and visible ready cue. Holding forever gives no further bonus. |
| Rising cut | 140 / 70 / 220 ms | 18 | Up plus light contests a flier. Sacrifice forward range. |
| Counter thrust | 90 / 60 / 260 ms | 18 | Only after a deflection or a clearly exposed recovery. No guaranteed critical against armored bosses. |

Link two light cuts into a slower finisher or stop early to regain guard. Differentiate horizontal, raised and low lines using held direction. Reserve critical attacks for a visibly vulnerable target within reach. Check available landing space before a locked animation. Grant one hit per target per strike ID, unless explicitly authored as separate hits. A penetrating spear can strike two distinct targets without ticking twice on either.

### Defense, poise and damage

- **Block** trades frontal mitigated damage for stamina and pushback. The shield describes its coverage and channel absorption. A depleted guard breaks into a bounded recovery. A cracked shield cue warns before the next break.
- **Perfect block** rewards raising guard just before contact with a reduced cost and retained footing. **Parry** is an active, riskier deflection with its own whiff animation. Some heavy blows permit only block or dodge. A grasp has an open-hand silhouette and a different audio cue. Give every unblockable attack a baseline positional answer.
- **Poise** absorbs impact until depleted. Heavy actions may protect part of startup, with visible armor bracing. A stagger opens a short counter window. Recover poise after time without pressure, apply temporary stagger resistance after a break and cap stun chains on both sides.
- Resolve geometry and occlusion, invulnerability, deflection or guard, then mitigation, HP, poise and status. Apply counter or critical modifiers only to eligible hits. Emit a single resolved event for animation, sound, camera and UI. Avoid stacked bonuses multiplying one another without a stated rule. See [stat order](CHARACTER_PROGRESSION.md).
- Use cut, thrust and crush profiles against armor plus heat, frost, storm and brine channels. A soaked shield may conduct storm yet resist heat. Build status separately from immediate damage. Bleed bursts once, scorch ticks for a bounded interval, chill slows recovery, venom rewards antidote preparation. Decay buildup, cap refresh and signal immunity. No mandatory foe requires a single element.

### Weapons, magic and feedback

The [equipment matrix](EQUIPMENT_DESIGN.md) owns weapon differences. A weapon art should change a decision, such as hooking a guard with a polearm or driving a stake for one safe landing. Bows exchange movement for draw, crossbows exchange sustained fire for a stored shot. Telegraph hostile projectile origins. A target across one short gap should be contestable with a melee route.

Focus powers spells, sacred seals and summons. Offer a fast short bolt, a placed ward, a slower area rite and a temporary helper that competes with casting for Focus. Give casts line-of-sight rules, clear interrupt points and recovery. Cap allies and restrict collision blocking in doors. A summoned ally cannot operate a puzzle or bank a reward. Consider temporary mantle abilities that replace one move after a boss discovery. Defer full transformations until animation cost is known.

Try 30–50 ms local hit-stop on committed heavy impacts, a directional spark at contact, distinct material sounds and a small optional camera kick. Never pause menus, extend invulnerability unfairly or hide a second lethal cue. Give reduced flash, zero shake and short-stop alternatives. Check attacks silently, in grayscale and with effects minimized.

## Modular opponents

Start with a common sensor, a local state machine and authored attacks. Patrol, notice, investigate last stimulus, pursue, choose, commit, recover, search, return and resume are sufficient. Hurt, broken and death interrupt only permitted states. Remember last known position briefly. Break pursuit across forbidden boundaries. A returning enemy releases coordination rights and cannot heal under repeated player hits. Use authored platform links before considering a general pathfinder.

| Family | Distinct behavior | Counterplay |
|---|---|---|
| Existing ward | Stationary delayed pulse | Back out or interrupt with a cut. Preserve as a timing fixture. |
| Wax porter · slice | Patrols a short loop, shields on frontal detection, advances then pushes. Investigates a struck bell. | Bait the shove, jump behind or use a heavy break. |
| Quill thrower · slice | Holds a perch, aims at last seen ground, locks its arm and fires. Relocates on an authored route. | Move after lock or approach under cover. Never track through a wall. |
| Orchard mimic | Ambushes on branch vibration, sheds bark into an aggressive phase. | Notice falling leaves, provoke it from range or wait for its roots to loosen. |
| Sailcloth flier | Circles within a volume, signals a dive, catches briefly on scenery. | Rising cut or duck and punish. Keep the departure visible. |
| Kite marshal · elite | Grants a nearby ally one attack signal and takes a longer guard recovery. | Break the standard or separate the pair. Answerable without crowd control. |

For a small group, initially allow one committed melee attacker and one ranged threat. Hold a shot if its arrival would erase the last safe answer. Release reservations on death, interruption or unloading. Tune detection, hearing, persistence, spacing and simultaneous commitments per encounter. Use local variants and terrain for difficulty. Avoid matching every enemy to player level.

### Balance checks for future builds

Record first-hit cause, failed input, stamina at death, attack choice, missed recovery and camera visibility on repeatable encounters. Test a starter build, a slow guard build and a light mobile build at equivalent investment. Require one safe response and a legible recovery for every primary attack. Revisit unclear cues and unavoidable overlaps before changing HP. Test simultaneous trades, parries near ledges, hitting through doors, repeated projectiles, interrupting charge and controller-only recovery from death. These checks extend the current suite.
