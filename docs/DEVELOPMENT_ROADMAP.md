# Development roadmap | Earn the next expansion

> **4D.3 checkpoint** · The prison routes and [Weigh Yard](RUSK.md) are playable. Next verify the [human playtest questions](PLAYTEST.md), finish the protected audio pass, review frame-level legibility and smooth room entries. Keep the caster, Severin’s strand and expansion below the lift deferred.

> **Phase 3D and 4A** · [Combat and interface implementation](VESPER.md) adds six balance drills, continuous projectile obstruction and the illustrated journal. Review the [current status](PROJECT_STATUS.md) for outstanding hardware, content and balance work.

> **Phase 3B** · The approved 56 px soldier and Fallen Sentinel are live. [Motion review](MOTION.md) records M07 progress and the proposed remaining sprite order. Human evaluation, guard design and a dedicated audio pass remain open.

> **Phase 2 implementation** · The playable demo exercises M02 through M06 and selected later features. The scope includes two continuous automated routes. Physical controller checks, human difficulty tuning and production art gates remain open. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Planning proposal.** The owner requested an early playable vertical slice before wider production. The current build is the [prototype and standalone art workflow](PROJECT_STATUS.md). These milestones describe future work and acceptance tests. The documentation package is the only deliverable of this phase. No engineering milestone is marked complete.

## Planning assumptions

Plan for a small independent team, an offline PC build first and one playable knight. Staffing, calendar, target hardware, platform commitments, voice production, audience, languages and budget remain open. Each milestone ends when its exit criteria are met. Split any row that cannot be demonstrated and reviewed on its own. Capture actual hours for design, code, art, sound, testing and revision during the slice. Use that evidence for production estimates instead of assigning a speculative launch date.

Keep a playable reference build throughout development. Each future change should preserve the relevant existing suites, add a focused test, include a manual review where feel or presentation matters and record any intended change to baseline behavior. Test with real controls early. Start measuring performance and practicing saves before there is a large amount of content to migrate.

## A · Protect the prototype and prove routes

| ID | Deliverable and dependencies | Demonstrable exit criteria |
|---|---|---|
| M01 | Documentation, baseline and open decisions · current review | Twelve requested Markdown files reviewed. Source status, untracked art dependencies, evidence boundaries and open decisions recorded. Owner chooses next scope before implementation. |
| M02 | Movement and input baseline · M01 | Record start, stop, reversal, short ledge, late jump, buffered landing, sprint exhaustion, attack and roll on a reproducible fixture. Run both existing suites. Compare 30, 60 and 120 render rates at the same physics rate. With identical injected inputs, investigate differences beyond one physics tick or one pixel. Manually check keyboard and a physical Xbox controller, including disconnect and reconnect. Log deviations before changing feel. |
| M03 | Two connected rooms · M02 | Reuse one character and HUD across two named exits. Traverse 50 round trips with no duplicate player, stale attack or extra simulated room. Cancel an invalid destination safely. Include a room left of origin. |
| M04 | Vertical movement and interaction · M03 | Traverse one shaft above and below the old camera range. Descend past y=400 through an exit without dying. Test a real pit, ladders, a deliberate drop-through and a stable landing. No blind mandatory drop or accidental interaction. |
| M05 | Smallest world state and save trial · M03–04 | Use a stable key, gate, font and shared tide state. Round-trip a single test slot across restart. An interrupted write leaves a valid prior state. A duplicate object ID is caught before play. |
| M06 | Eight-room playable blockout · M04–05 | Build the [district graph](WORLD_DESIGN.md) in a separate test path. Walk both court routes, break the hidden seal, operate gauges at both ends, release the lift from E, bind both fonts and return. Both boss thresholds allow retreat even with encounters disabled. |

**Review A.** Hand a new player the controls without a route script. Ask them to find two ways to reach the same court, explain the gauge and identify the lift destination. If they cannot, revise landmarks, recovery and transitions before decorating more rooms.

## B · Prove the complete game loop in one district

| ID | Deliverable and dependencies | Demonstrable exit criteria |
|---|---|---|
| M07 | Production knight and material sample · M02 and existing art pipeline | Export original idle, run, jump, roll, guard, light attack and hurt samples. Check foot anchor, mirroring, one weapon, one lit room and a repeat export with unchanged master. Profile a room at intended scale. |
| M08 | First combat rules · M02, M07 contact poses | Compare old and new sword timing. Support light, heavy, roll, directional guard, perfect block, a punish, healing and stagger. Demonstrate one hit per target, no damage through the test wall and a predictable trade. Compare heavy and light responses on a fixture. |
| M09 | Two mobile enemy types · M06, M08 | Wax porter and quill thrower patrol or hold a perch, detect, attack, lose sight and reset. Demonstrate a mixed encounter with one remaining safe answer. Preserve the ward as a comparison. |
| M10 | First complete boss · M09 | Pell has two readable phases, a severable wick, reliable retreat, reset, one-time clear and a reward receipt. Beat with starter gear on both input methods. Re-enter after death and victory. |
| M11 | Leveling and recovery · M05, M08 | Earn and spend brass, change two derived statistics, recover one dropped cache and replace it on second death. Reach level 3 before a boss without farming. Display current and maximum values accurately. |
| M12 | Inventory and equipment · M11 | Find the pike, buckler and Lens. Compare, equip, unequip, reinforce once, check both hands and reload. A duplicate claim and unaffordable upgrade leave state intact. |
| M13 | Rose Window starter graph · M11–12 | Fifteen purchasable nodes, five attainable points, two legal five-point routes and one confirmed dependent refund. Navigate and compare paths with keyboard and controller. Verify an effect actually changes combat. |
| M14 | Durable slice progression · M10–13 | Persist player, loadout, points, world changes, loot, discoveries, font and boss receipts together. Recover a backup and migrate a prior fixture. Restart halfway through both routes without duplicate rewards or lost access. |
| M15 | Hard optional boss · M09, M12, M14 | Meet Antler before leveling, leave, gain equipment, return and win. Validate reflection fallback, both phases, safe cache, accessible withdrawal and one-time reward. Its defeat is never required to reach Pell. |
| M16 | Playable vertical slice · M06–15 | Package a local build. Complete the checklist below. Include first-pass audio, captions, map, prompts, settings, water and lighting. Record costs, observed route choices, difficulty and frame timings. Hold a scope review before funding more districts. |

M07 can begin alongside the spatial work after movement comparison. M10 can use a simple reward record until full inventory exists. M11 can progress alongside enemy work. The early save trial protects authored IDs before more objects depend on them. A build with an incomplete dependency remains a test build.

### Slice acceptance checklist

- [ ] Start at a central cathedral font with visible left, right, up and down possibilities. Visit all eight rooms across test journeys without debug relocation.
- [ ] Reach the court by the discovered Foundry Key and independently by the lower passage. Reopen the lift from the far side. Demonstrate a shorter return, secret room, discoverable checkpoint and map recall.
- [ ] Fight at least two distinct mobile enemies. Defeat Pell. Discover Antler early, withdraw, improve and return. Confirm a successful route without the optional kill.
- [ ] Spend brass on a level and an equipment upgrade. Show how a weapon swap changes reach. Compare two passive paths and refund a disconnected branch safely.
- [ ] Exit, restart and recover the font, gates, lift, tide, map, character, equipment, passive choices and one-time rewards. No critical progression depends on an unclaimed boss drop.
- [ ] Complete an uninterrupted keyboard and mouse run and a physical Xbox controller run, including menus and recovery. Test muted audio and reduced effects. Record regressions, technical captures and build revision.
- [ ] Run a formative session with at least five unfamiliar players. Aim for four to find a return route without prompting. Compare attempts and self-reported readiness for the two bosses. Investigate any inescapable state or unreadable lethal cue. Small samples guide revisions and do not establish market demand.

## C · Learn production costs before expanding

| ID | Deliverable and dependencies | Demonstrable exit criteria |
|---|---|---|
| M17 | Second biome and effect budget · M16 approval | Ship one internal cross-region loop with two entrances, a new traversal rule and an optional dungeon. Measure hours per finished room, unique tiles, actors, sound and revisions. Confirm full and reduced effects preserve tells and safe edges. |
| M18 | NPCs, dialogue and services · M14, M17 | One merchant, one smith, a branching conversation and a quest with two visible outcomes plus a discoverable alternative. Reload each outcome. Prove essential services remain accessible. |
| M19 | RPG, traversal and slot expansion · M13–18 | Validate three isolated characters, one older schema migration and a synthetic 300-node window. Trial a ranged and a magic build alongside melee. Demonstrate one advanced traversal unlock that makes a previously seen return possible without a required passive. |
| M20 | Audio and music production · M16, M17 | Deliver two original region beds, two boss transitions, material families and ducked warnings. Confirm independent volume controls, captions and room changes without orphan sounds. Establish reusable authoring costs. |
| M21 | UI and accessibility pass · M16, M18–20 | Walk boot, save selection, world, equipment, dialogue, shop, map, skill search and credits using controller alone and keyboard alone. Verify rebinding, focus recovery, scalable text, high contrast, reduced motion, captions, flash controls and persistent settings. |
| M22 | Additional districts, bosses and story outcomes · M17–21 plus scope review | Build in small batches. Every approved district has a return connection, identity, encounter, authored discovery and route test. Every boss has retreat, reset and reward tests. Demonstrate at least two final outcomes and an optional next cycle if approved. Complete a full critical path without optional encounters. |

**Commercial scope gate.** Estimate remaining effort from measured room, animation, encounter and revision ranges, then add platform, testing, localization, marketing and support work. Compare against available person-weeks and funding. If over budget, reduce candidate districts, bespoke armor variants, transformations and cinematic volume first. Preserve legibility, connected returns, a complete ending and reliable saves. Do not turn the region catalogue into a release promise.

## D · Stabilize and release

| ID | Deliverable and dependencies | Demonstrable exit criteria |
|---|---|---|
| M23 | Optimization and compatibility · M22, ongoing profiles | On approved minimum hardware, run a 30-minute worst-case route and 50 transfers. Proposed target is 60 fps with p95 frame time at or below 16.7 ms during play. Report worst hitches separately, retained rooms and peak RAM/VRAM. No unexplained monotonic growth or missing dynamic assets. |
| M24 | Playtesting, economy and balance · M22–23 | Test novice, practiced and accessibility-focused cohorts over two revision rounds. Compare routes, viable builds, currency loss, boss attempts and abandonment. Resolve all known blockers, save-loss defects and mandatory attacks with no viable response. Verify fixes against a regression build. |
| M25 | Release candidate and launch · M24 and owner release sign-off | Test clean install, update, backup restore, offline boot, credits, ending and uninstall behavior on supported systems. Review original asset rights, credits, content disclosures, platform requirements, localization overflow and store materials. Archive build provenance, release notes, rollback and hotfix plan. No known release blockers. |

After release, prioritize save compatibility, input failures and progression blockers. Obtain player consent before collecting diagnostic data. Reproduce a report locally before altering balance or invalidating saved builds.

## Recommended next implementation milestone

**M02 only, after approval.** Start by capturing current input and movement behavior. Propose any changes to acceleration, jump, neutral dodge or Menu separately with before-and-after evidence. Leave world streaming, artwork replacement and combat expansion for their own milestones. The immediate decision is which test hardware and controller feel should define the baseline.
