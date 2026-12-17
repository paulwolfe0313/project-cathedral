# Character progression | What survives a failed expedition

> **Phase 4A** · At a font, choose an attribute and confirm its brass cost. The [character page](../ui/journal.gd) forecasts the same derived values as combat. There is no spare attribute bank. See [progression and compatibility](VESPER.md).

> **Phase 2 implementation** · The demo awards brass. One level buys one attribute increase and a Rose point. Binding the second font grants one extra point. Death keeps carried brass. Loss and recovery systems remain proposals. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Proposal for review** · The current [knight](../scripts/player/knight.gd) has fixed HP and stamina. The economy, levels, Focus, attributes and builds below are design experiments. No new currency or progression exists in the current game.

## Two kinds of progress

Knowledge, opened routes and permanent traversal abilities make the world easier to navigate. Character investment makes earlier threats easier to survive or dispatch. Do not let an enemy quietly gain levels to cancel either gain. Dangerous regions signal their danger through behavior, wreckage, sightlines and sound. A skilled visitor may enter early, salvage an item and leave.

### Brass, levels and skill points

**Loose brass** consists of numbered tabs once issued to flood crews. Earn it from exploration caches, encounters and completed work. Spend it at a font to level or with artisans on gear. Keep named materials, equipment, key items and invested power safe on death. Use one wallet for spending. Do not require conversion between XP and money.

| Slice test value | Rule and rationale |
|---|---|
| Level 1 start, provisional ceiling 5 | Four purchases let testers feel growth without making a long grind. The ceiling is a slice constraint. |
| Next level costs 60 + 20 × (current level − 1) brass | Prices 60, 80, 100 and 120. Total 360. Show exact price and remainder before confirmation. |
| Each level grants one attribute increase and one passive point | Keep raw stat changes distinct from abilities. Award a fifth passive point at the Countercourt font on first binding. Never award it on repeated rest. |
| Example income | 8–12 per ordinary foe, 30–50 for a one-time cache, 90 for Pell and 150 for the Antler. Tune cache placement to support two levels without either boss or farming. |
| Example sinks | 35 for the first reinforcement, 15 for a consumable refill pack. A basic heal refills free at a font. Do not charge to recover from an empty wallet. |

**Worked excursion.** Collect two 45-brass caches and defeat five porters worth 10 each. Spend 60 and 80 at a font to reach level 3 with two attribute increases, two passive points and zero brass. Alternatively buy one level and a 35-brass reinforcement, retaining 45 at risk. Binding the court adds a point in either case. Neither route requires the optional boss. Put at least that much reachable income on the non-boss circuit. Track missed caches in tests.

## Attributes and derived values

For comparison, start each attribute at 5. The examples show **per-point increments above that baseline** for the first four purchases. Keep base values in one definition. Show before and after values, including equipment eligibility, before committing a level. Replace the test slopes with measured soft caps before a longer campaign.

| Attribute | First effect per point | Secondary role |
|---|---|---|
| Vitality | +8 max HP from 100 | Venom tolerance and recovery margin |
| Endurance | +5 max stamina from 100 | +2 carrying capacity from 40 |
| Strength | +2 physical attack on a reference heavy weapon | Requirements, guard stability and crush affinities |
| Dexterity | +2 physical attack on a reference finesse weapon | Precision, handling and critical opportunities |
| Intelligence | +2 potency for a reference arcane focus and +4 max Focus from 40 | Elemental control and spell requirements |
| Conviction | +2 potency for a reference seal and +4 max Focus | Sacred wards and summon durability |

One weapon uses its own coefficients, so the example +2 is never applied to every weapon. Stamina refills after a delay. Focus restores at fonts and through explicit actions such as a successful ward. Healing and spell charges remain separate. Build defensive profiles out of physical armor, magic ward, specific elemental resistance, status tolerance, poise and load. Leave the starter roll and the current 100/100 resources available as a control case.

### Stat order

1. Read starting values, permanent attribute choices and cycle rules. Evaluate equipment prerequisites using permanent attributes so a ring cannot qualify itself. Invalid items remain owned and unequipped.
2. Apply legal gear base values and reinforcement, then weapon-specific scaling and conversions. Split an infusion's budget between channels. Never add the converted portion twice.
3. Add flats from passives, gear and sets, then sum percentage changes per named group. Apply each exceptional multiplier once in a documented order. Resolve mutually exclusive keystones before presenting a total.
4. Add timed states. Clamp meters to valid ranges, cap conventional resistances provisionally at 70% and retain explicit immunities as separate traits. Preview critical multiplier and load tier. Changing equipment cannot generate free healing or refresh an action.
5. For a hit, apply eligible critical or counter bonus once, then guard and per-channel defense. Prototype a positive armor curve of `100 / (100 + defense)` times incoming damage followed by the channel resistance. At 25 armor and 20% heat resistance a 50 heat hit using that defense yields 32 before any guard. Sum channels before final rounding. Resolve status independently.

## Rest, loss and recovery

- A discovered font can be inspected without resting. Binding makes it the return location. Rest restores HP, stamina, Focus and three proposed healing draughts. Ordinary enemies return on rest or lethal respawn. Persistent kills, keys, opened shortcuts and spent one-time caches remain.
- A heal has visible startup, one consume point and recovery. Try 40% maximum HP per draught with no overheal. Interrupting before the consume point preserves the charge. Limit purchased consumables per expedition so wealth cannot replace learning.
- On lethal defeat, deposit loose brass at the most recent reachable safe footing, outside boss locks, water gates, lifts and hazard volumes. Set the wallet to zero and respawn at the bound font. One active cache per slot. A second lethal defeat replaces the old cache, even with an empty wallet. Explain this rule before the first loss. Consider a retain-brass accessibility option.
- A nonlethal pit returns the knight to a same-room safe ledge with a proposed 10% max HP penalty. If lethal, perform exactly one normal death. A downward transition is never a pit. With no safe marker, use the font. If the tide or a quest invalidates the cache, relocate it to the closest guaranteed dry approach and update its marker.
- Persist wallet debit and cache creation together. Recover once by interaction. Relaunching after recovery cannot duplicate it. Buying a level, upgrading, refunding or resting should each have one durable outcome. See [save ownership](TECHNICAL_ARCHITECTURE.md).

## Build directions

| Style | Investment and equipment | What changes in play | Cost |
|---|---|---|---|
| Heavy defender | Endurance, Vitality, shield, plate | Absorbs frontal pressure and answers a guard break | Slower recovery and flank risk |
| Greatsword specialist | Strength, Endurance, long blade | Charges during known openings and breaks poise | Long misses |
| Agile swordsman | Dexterity, light coat, straight sword | Quick punish and spacing reset | Lower stagger resistance |
| Twin-knife assassin | Dexterity, paired daggers | Alternating cuts reward a flank | Must enter close range |
| Archer | Dexterity, bow, rope gloves | Holds a firing lane or interrupts a cast | Drawing reduces mobility |
| Spellcaster | Intelligence, staff, elemental pane | Places hazards and exploits a weakness | Focus recovery competes with offense |
| Holy warrior | Conviction, mace, seal | Uses deliberate blocks to fuel wards | Slower sustained damage |
| Summoner | Conviction, catalyst, binding relic | Directs temporary support toward an opening | Reserves part of maximum Focus |
| Hybrid | Split Strength and Intelligence, infused spear | Changes damage channel while controlling range | Delays high weapon requirements |

Start the slice with a guard and a mobility path. Let a player try both on one save. Future starting loadouts are suggestions, with free development thereafter.

## Respecialization and long-term checks

At a font, preview removing nodes and dependent effects before charging anything. Refunds and attribute reassignment are free in the slice. For the longer game test a modest service price for a full rebuild with a free first reset. Preserve earned levels, permanent traversal, unique discoveries and item ownership. Display any gear that will become illegal and require an explicit confirmation. Reapply effects from a clean base and clamp resources.

For a proposed New Game Plus, copy a cleared character into a new cycle after confirmation. Keep learned passives, levels and equipment. Reset local doors, keys, quest outcomes, boss claims and caches under a new cycle identifier. Do not farm first-binding points repeatedly. Decide which traversal abilities carry over only after route tests. Vary enemy formations and rewards. Preserve the strength of earlier investments.

Compare time to first level, brass carried at death, successful recoveries, proportion of upgrades versus levels and hit counts on a fixed enemy before and after investment. If every tester farms one patrol, move value to exploration. If an option dominates equally in every matchup, adjust its tradeoff before raising regional health.
