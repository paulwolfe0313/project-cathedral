# Equipment and inventory | Discoveries that change a route

> **Phase 4A** · The [inventory](../ui/journal.gd) illustrates all 12 items. There are three actual equipment slots. Rings share the relic slot. [Live comparison rules](VESPER.md) use the equipped build, including the unarmed fallback. Presentation rarity has no effect on damage.

> **Phase 3B** · Live armor and weapons map existing save IDs onto [the animated kit](MOTION.md). [Character Studio](CHARACTER_STUDIO.md) retains ten independently changeable slots. Its mixed loadouts, shields and jewelry tests remain disposable.

> **Phase 2 implementation** · The playable inventory has a weapon slot, armor slot, relic slot, key and two consumables. Drops equip directly. Crafting and upgrade tiers remain proposals. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Proposal** · The existing sword is drawn and resolved by the knight scripts. It is not an inventory item. Introduce a small number of mechanically distinct items before expanding the catalogue.

## Ownership, slots and comparison

One inventory owns each item instance. An equipped slot references its instance ID. Never create a second copy by equipping. Separate durable equipment, stackable consumables, materials, key items and lore records. A quest key has no weight and cannot be sold. Count only worn and wielded items toward load. Let surplus stackable materials enter storage at a font and give a clear receipt if a pickup overflows. Preserve a unique ground item until confirmed delivery.

| Slot family | Proposed rules |
|---|---|
| Main and off hand | Either hand may carry an eligible one-handed weapon, catalyst or shield. Two-handing reserves both hands, remembers the previous off hand and prevents double counting. Treat paired blades as one instance. |
| Helmet, chest, gloves, legs, boots and cloak | Separate physical and elemental profiles, poise, weight, visual attachment and set membership. The cloak must not obscure a strike. |
| Two rings, one amulet and one relic | Rings support small adjustments. An amulet is a stronger condition. A relic changes a rule. Enforce unique-effect groups independently of slot count. |
| Quick access | One dedicated heal and a short consumable belt. Changing a selection does not activate it. Preview count, use time and restock source. |

Show usable requirements, damage by channel, attack reach, recovery, stamina price, critical multiplier, guard absorption, defenses, buildup tolerance, poise, load tier and effects that would be lost. Preview both hands together. Offer category tabs, sort, favorite lock, comparison, readable lore and reversible selection by controller. Never hide a new item because the player arrived with a full bag.

## Weapon families

| Family | Signature action | Constraint and reason to switch |
|---|---|---|
| Straight sword | Short cut into thrust with an early stop | Reliable, modest posture damage |
| Greatsword | Held descending arc through a guard | Long startup needs a clear opening |
| Daggers | Flank step and rapid critical follow-up | Very short reach and weak frontal pressure |
| Spears | Set the point against a charge | Low coverage behind and above |
| Halberds | Hook a shield, then sweep with the head | Weak inside the arc |
| Axes | Pull down a braced weapon | Short range and recovery on a miss |
| Hammers | Committed overhead armor crush | Costly to redirect |
| Scythes | Reap behind a guard at the tip | Narrow ideal distance |
| Whips | Curved lash through hanging hazards | Little stagger against plate |
| Twin blades | Alternating cuts while advancing | Both hands occupied, costly finish |
| Bows | Variable draw with high and low aim | Reduced movement and arrow supply |
| Crossbows | Store a loaded shot for an opening | Exposed reload, limited bolts |
| Magical staffs | Channel a bolt, line or placed spell | Requires Focus and concentration |
| Shields | Brace, bash or deflect with a defined face | Weight, stamina and directional coverage |
| Unique boss arms | Mirror Tine branches a thrust on a precise hit, Depth Spindle returns a spell along its path | Conditional moves with authored effects and specific crafting parts |

Each family owns a timing and pose specification. An item inherits the family and overrides only the moves that differ. Keep damage geometry in gameplay data and tag contact poses in the animation brief. Include wall, slope and backward-facing tests before accepting a new reach profile.

## Slice inventory and route rewards

| Find | Access | First comparison values | Reason to return |
|---|---|---|---|
| Keeper's Blade | Starting gear | 18 cut, 16 stamina, weight 4 | Baseline recovery and close defense |
| Gauge Pike | D, sheltered alcove before the Antler | 16 thrust, 19 stamina, weight 6 | Stops a porter outside shove range. No boss required. |
| Toll Buckler | W, behind the market stall | Weight 3, 70% frontal physical absorption while guarding | Provides a safe first block against Pell. |
| Foundry Key | W, abandoned till | Key record, never consumed on a failed use | Opens N–E permanently. It is separate from equipment. |
| Surveyor's Lens | S, behind the cracked plaster | Relic, weight 0. Emphasizes disturbed dust and moving water gauges. | Makes secondary clues easier to spot without revealing unexplored rooms. |
| Kiln Heart and Wick Shears pattern | Pell, first clear | Material and blueprint, one claim | Reserve the special craft for the forge milestone. |
| Mirror Tine | Antler, first clear | Boss component, one claim | Later exchange for a branching spear. No progression lock. |

*Proposed item text for the Gauge Pike* — “The last three inches are marked in a child's hand. By then the adults had stopped keeping count.”

Guard and reach should both make sense on the non-boss circuit. Store keys and rewards by stable object ID. If the player takes the culvert first, the market key remains useful on the way home. For the slice, equip a main hand, off hand and relic, compare the first weapons, and prove one reinforcement. Expand visible armor after the attachment budget is known.

### Weight and rarity

At a test capacity of 40, try light at up to 30%, standard above 30% through 70%, heavy above 70% through 100%. Preview a swap at exactly each boundary. Reject a new overload before applying the change. If a respec reduces capacity, offer removal to inventory before confirmation. Change guard stability, stamina recovery and dodge recovery by tier. Keep mandatory jump distances feasible at maximum legal weight.

Use common crew tools, worked variants with one specialty, rare pieces with unusual combinations and legendary artifacts with bespoke moves. A unique item has one authored identity. Hidden describes its acquisition route. These properties are independent. Show quality with a named mark and shape as well as color. Protect distinct roles so that a late discovery can be a sidegrade.

## Forging economy

1. **Reinforce** a weapon at a smith with common stock and brass. A slice test spends 35 brass and one rivet for +2 base physical damage on the Keeper's Blade. Show the resulting total. Return capacity for an alternate weapon early so experimentation is affordable.
2. **Enhance** one handling trait at a later tier, for example guard stability versus lower swing cost. Give it an explicit replacement price. Avoid accelerating an attack independently of its contact poses.
3. **Infuse** by reallocating part of the physical budget, for example 20 physical into 12 physical and 8 heat before scaling. **Enchant** temporarily with a compatible oil, ward or status. Disallow conflicting channels or show which existing effect will end. Pay once at confirmation.
4. **Assemble** a partial set for a small utility effect and a larger set for a conditional rule. A two-piece riveter set can resist shove at a standstill. Four pieces can vent heat on a perfect block. Compare against mixing sets and keep bonus ownership explicit.
5. Use named boss materials for authored recipes. Preview the alternative outcomes before a unique component is consumed. Offer a reclaim path for mutually exclusive crafts. Avoid locking an ending behind a spent component.

### Item records and fairness

A shared definition supplies stable ID, name and lore keys, equip mask, family, requirements, channels, scaling coefficients, weight, visuals, effect references, rarity, price and recipes. A saved instance stores its own ID, definition ID, reinforcement, chosen enhancement, infusion and acquired modifiers. A stack stores a definition and count. A drop or chest has its own separate claim ID.

Prefer authored placements for first-of-kind tools, major gear and puzzle rewards. Use repeatable enemy drops for materials and consumables. Merchants sell fallback ammunition and common equipment. A hidden route offers lore plus an interesting decision. Avoid requiring random drops or a specific outfit for a mandatory gate. Test reload while looting, duplicate unique grants, full stacks, two-hand swaps, illegal respec, insufficient materials and interruption between charge and delivery. See [progression](CHARACTER_PROGRESSION.md) and [persistence](TECHNICAL_ARCHITECTURE.md).
