# The Rose Window | Passive skill design

> **Phase 4A** · The [interactive glass](../ui/chart.gd) renders the same 15-node graph with three bridge nodes and one permitted pinnacle. Light adjacent panes after confirmation. A full refund requires a font. See the [comparison](../reviews/phase_4a/index.html#rose).

> **Phase 2 implementation** · The initial glass has 15 authored nodes, three cross-links and one allowed pinnacle. Buy a node adjacent to a lit neighbor or start at a root. Respecialize for free at a bound font. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Proposal** · A data-driven network for the approved goal of hundreds of interconnected passives. No passive graph or menu currently exists. Numbers below are test values. Players earn at most five points in the proposed slice, leaving most of its fifteen purchases unclaimed.

## Shape and navigation

Imagine the inside of a rose window after a storm. Intact ribs lead outward from a clear central pane. Short glass arcs connect neighboring ribs. An outer ring of fired glass holds choices that change a rule of play. Each added region can restore a side window that connects through two named sockets. This lets art and layout expand locally without moving a player's familiar route.

The central **Clear Pane** is always owned and costs nothing. Links permit travel in both directions. An explicit requirement is separate from a link. A paid node needs a purchased path to the center, sufficient points, any named prerequisites and no conflicting rule. Do not require every neighbor on a ring.

### First window

Each row runs from the center outward. The final three rows are short cross-links between the second nodes of two different ribs. A cross-link is itself one purchasable node. Purchasing it from either end exposes the other end for a normal purchase. Each minor, major and bridge costs one point, each keystone costs two. The slice allows one keystone at a time. The fourth node additionally requires the third on its rib.

| Rib | Minor | Major | Minor | Keystone |
|---|---|---|---|---|
| Bastion | B1 · Rivets, +5 guard stability | B2 · Brace, first frontal block after standing still costs 20% less stamina | B3 · Pier Foot, +6 poise during heavy startup | B4 · Bell Metal, a perfect block primes a counter with +30% stagger for 2 s, but ordinary blocks cost 15% more stamina |
| Edge | E1 · Honed Tip, +4% thrust damage | E2 · Return Cut, first light after a clean dodge gains +10% stagger | E3 · True Line, +8% critical damage | E4 · Last Inch, outer quarter of the blade deals +25% damage, inner half deals −15% |
| Passage | P1 · Longer Breath, +5 max stamina | P2 · Soft Landing, first roll within 0.5 s of landing costs 4 less stamina | P3 · Reed Step, +5% grounded acceleration | P4 · Skipping Stone, a second immediate roll is cheaper by 8 stamina but both rolls lose 60 ms of invulnerability |

| Bridge | Endpoints | Effect |
|---|---|---|
| BE · Crossguard | B2 and E2 | A guarded counter deals +8% poise damage. |
| EP · In Passing | E2 and P2 | A running opener costs 3 less stamina. |
| PB · Low Arch | P2 and B2 | Landing briefly steadies a raised shield. |

`Clear → B1 → B2 → B3 → B4` spends five points on a dedicated guard. `Clear → P1 → P2 → EP → E2 → E3` spends the same five on mobility and offense, entering Edge sideways without E1. A player can also purchase B1, B2, BE, E2 and E1, completing a circuit with the center. Refunding B1 in that circuit leaves a valid path via E1. Refunding EP in the second example would disconnect E2 and E3. Preview returning all three points or cancel with no change.

Keep the effects of Bell Metal and Skipping Stone bounded. The counter does not refresh itself, and the roll penalty applies whenever that keystone is equipped, even if the second roll never occurs. Last Inch uses distance along a melee strike sampled at first contact. Disable its bonus on spells, projectiles and non-blade moves. Show applicability before buying.

## Expansion plan

| Future pane | Specialization | Example choice with a cost |
|---|---|---|
| Foundry | Heavy weapon, stagger and weapon mastery | Store one charge through a step, lose charge on block. |
| Fletching | Aim, crossbow reload and ranged mastery | Piercing shots trade away close-range stagger. |
| Script | Arcane casting, Focus and status | A placed spell repeats for reduced damage but occupies a spell slot until spent. |
| Beacon | Conviction, wards and healing | Convert a draught into a short area ward, losing one direct heal. |
| Crucible | Heat, brine, frost and storm | Specialize one conversion channel and lower a paired resistance. |
| Retinue | Summons and command | Maintain a second helper at the cost of additional reserved Focus. |
| Unlettered glass | Secret sockets in the Salt Archive | Read faint environmental clues while a relic slot is reserved. Never gate mandatory traversal here. |

As a capacity test, twelve windows of twenty to thirty nodes yield 240–360 choices. Use that range to test the layout before making a content commitment. Set a campaign point budget only after counting quests, levels and alternatives. Require several attractive routes within a small budget. Avoid long chains of near-identical filler. Preserve a path to every critical exit with zero allocated passives.

## Proposed data and operations

| Record | Fields and invariant |
|---|---|
| Window definition | Stable ID, local origin, bounds, art key, navigation order and named edge sockets. An expansion claims sockets without rewriting existing node IDs. |
| Node definition | Immutable ID such as `rose.bastion.brace`, window, local coordinates, rank/type, max rank, cost, title and description keys, icon, search tags, prerequisite IDs, exclusion group, visibility flag and effect references. |
| Link | Two existing endpoint IDs, optional unlock condition and preferred navigation direction. Build a symmetric adjacency index once. Visual crossings by themselves do not connect. |
| Effect | Named operation, channel, amount, stacking group, condition and expiry. Reuse the [stat calculation](CHARACTER_PROGRESSION.md). Avoid embedding free-form executable expressions in content. |
| Character allocation | Earned point sources, purchased IDs and ranks, discovered window flags and content version. Derive available balance and resultant stats. Never persist a UI index or a calculated damage total. |

On purchase, validate a draft allocation against connectivity from Clear, prerequisites, discovery, mutual exclusions and total cost. On removal, recompute reachable nodes and repeat prerequisite checks until stable. Show the entire affected set, full cost returned, changed stats and invalid equipment before accepting. Apply once and publish one change. A full respec uses the same process with an empty draft. Treat new prices, removed IDs and renamed nodes as save migrations with aliases or refunds. Do not silently spend the player's points.

Validate duplicate IDs, asymmetric or dangling links, cost underflow, unreachable panes, mandatory prerequisite cycles and impossible exclusions. **Cycles in ordinary navigation links are desirable.** Test both refund examples, double-click spending, interruption before confirmation, legacy refunds and adding a pane to a save made before its discovery.

### Inspection and access

- Zoom under the cursor or centered focus. Drag or pan with the right stick. D-pad or left stick selects a linked node by direction, angle, distance and finally stable ID. Shoulder buttons change panes. Provide a center-on-focus command and a linear list alternative.
- Search by name, effect, weapon, element and condition. Filter by reachable, affordable, owned and planned. Do not reveal locked secret branches through search results. Keep focus visible on clearing a filter.
- A tooltip shows current rank, cost, exact before and after effect, trigger, exclusion, tradeoff and cheapest known legal route. Preview multiple purchases, then confirm as one transaction. Maintain a separate undoable plan until confirmation.
- Use shape plus border state for minor, major and keystone nodes. Distinguish purchased, queued, reachable and unaffordable without relying on hue. Scale text independently of the glass. Draw only visible art and labels at far zoom. Benchmark pan and search with a synthetic 300-node dataset before authoring that much content.
