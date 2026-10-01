# Gameplay Design Specification

Proposed values for greyboxing, not implemented behavior or final balance.
Read with [campaign plan](campaign-plan.md), [research](design-research.md), and
[map atlas](map-atlas.md). New names remain provisional.

## Two Routes Through the Same Game

The required route tells a complete story: protect communities, break invasion
anchors, cross into the Veil, and sustain the resistance. Exploration reveals
who built the systems, how people adapted them, and what the champion cannot
know. Critical clues are repeated in architecture and concise objective text.

Per full spoke, initially budget 3-5 observations on the ordinary route, 2-3
optional rooms or loops, and 1 deeper discovery involving multiple clues.
Per hub, budget 3 optional NPC threads, 2 local secrets, and one optional regional
discovery chain. Count meaningful discoveries, not drawers or collectible scraps.
These are scope targets; cut repetitive content during playtesting.

No secret percentage is required to finish. Optional discoveries never supply
the sole solution to a main puzzle. The default journal distinguishes Objectives,
Observed Evidence, and Accounts; unknown secrets are not checklist spoilers.

## Player and Combat Baseline

One protagonist, no class selection or skill tree initially. Walk, run, strafe,
mouse look, use, weapon slots, artifact selection/use, and journal. Allow jumping
for optional exploration; all required routes use ordinary walking, stairs, and
lifts. No mandatory crouch tunnels, dash, stamina bar, or precision platforming.

Start tuning around 100 health and modest armor. Start with 10 ranged charges,
but provision later encounters from their expected resource cost. Health and ammo
on the required route cover mistakes; optional rewards provide reserve capacity.
Checkpoint before major encounters and region transitions; retain manual saves.
Deaths reload a save rather than adding a corpse-run economy.

## Weapons

| Slot / Weapon | Role | Initial Prototype Target | Acquisition |
| --- | --- | --- | --- |
| 1: Warden's blade | Reliable close attack, no ammo | 20 fixed damage; 80-unit reach; about 0.65 s cycle | Village entrance, required |
| 2: Rune caster | Accurate ranged attack with visible fast bolt | 30 fixed damage; one charge; about 0.8 s cycle | Scout's station, required |
| 3: Breaker staff | Optional short-range cone and interruption | Three 15-damage traces; two charges; about 1.1 s cycle | Storm hub required route if retained after slice |

The caster gives a dependable answer to distant threats. The staff provides a
different spacing decision, not an upgrade that makes the caster obsolete.
Keep two weapons for the first hub. The existing fist/pistol demonstrate systems;
they are not final setting equipment. Shared ammo initially limits UI complexity.
No random damage for initial tuning. Confirm whether an attack hit through
animation, impact sound, pain state, and a persistent corpse or release result.

An optional blade technique can interrupt one telegraphed melee windup after
cooldown; a caster lens can improve charge capacity slightly. Neither is required
for a main encounter. Do not make lore-reading a prerequisite for damage.

## Artifacts and Abilities

| Artifact | Required Ability | Optional Exploration Use | Safety Rule |
| --- | --- | --- | --- |
| Witness Lantern | Activate marked overlaps; recognize a damaged anchor | Read old repairs, find a witness niche, interpret personal objects | No resource cost; localized effects; never reveals all secrets |
| Tide Bell | Make a marked fog passage stable | Call a memory witness at a named mooring | No arbitrary musical input; visual rhythm repeats the clue |
| Grounding Rod | Link marked terminals and interrupt discharges | Power an abandoned lift or release a bound sentinel | Valid connection previews before commitment |
| Ember Vessel | Carry one unit of heat between fixed sockets | Thaw a sealed record niche or light a memorial | Does not damage the player for taking time; always recoverable |

Artifacts are kept and used at clear targets. Regional activation is taught once
and remembered in the journal. They need no ammunition. Optional discoveries may
expand where a tool works, not increase a required puzzle's complexity secretly.
No global "veil vision" filter that makes every room require a second inspection.

## Enemy Specifications

Common state contract: idle -> notice -> pursue/position -> telegraph -> attack ->
recovery, with pain and death/release transitions. Attack sounds precede damage;
silhouettes differ by role. Values below are starting points at normal difficulty.

| Enemy | HP | Attack / Timing | Positioning and Counter | Introduction |
| --- | --- | --- | --- | --- |
| Rootbound beast | 60 | 12 melee; 0.7 s windup, 0.8 s recovery | Short committed rush; sidestep; cannot turn sharply mid-rush | Orchard, alone |
| Thorn bearer | 90 | Two slow 8-damage bolts; 0.9 s tell | Fires from perch; reposition between volleys; cover breaks line | Mill, alone then with beast |
| Memory-struck pilgrim | 60 | 8 melee; long hesitant tell | Approaches in bursts; marked recognition can end specific fights | Harbor |
| Undertow stalker | 60 | 10 melee on emergence | Ripples reveal attack point; dry paths provide safety | Pump basin, optional first |
| Bound sentinel | 120 | 16 strike; shield no longer than 1.2 s | Exposed after strike; rod interrupts; anchor release alternative | Grounding Yard |
| Cinder servant | 90 | 10 bolt; brief marked heat patch | Coolant removes patch; audible tell; no unavoidable floor damage | Aqueduct |
| Still warden | 120 | 12 straight lance; 1 s tell | Temporary barrier always leaves a route; attack exposes flank | Hall of Assignments |
| Veil remnant | 90 | Alternates known melee/bolt behavior | Visible/sounded form cue; no invisible damage or random teleport hit | Veil frontier |

Reserve health-heavy enemies for named encounters. Usually 1-3 enemies active;
larger fights are finite and introduced later. Difficulty adjusts damage, supply,
and pressure, not puzzle solutions or the number of hidden mandatory switches.

Enemy factions may fight each other in explicitly staged encounters. Do not rely
on default infighting as a universal solution. Recoverable characters have
specific authored anchors; the lantern is not a universal mind-control tool.
Implement custom positioning for casters only when its benefit is demonstrated.

## Required Puzzle Cards

Each card lists clue -> action -> feedback -> consequence. No combat interrupts
the first teaching example of a new mechanism.

| ID | Place | Clue and Action | Feedback / Persistent Result | Failure Protection |
| --- | --- | --- | --- | --- |
| P01 | Orchard | Sluice emblem matches shelter key; use key at mill gate | Gate opens, key remains in quest inventory | Key reachable without combat or secrets |
| P02 | Mill | Visible split channel feeds well or grove; open bypass then both valves | Water moves; hub well fills and grove access clears | Both valves toggle; bypass cannot permanently close |
| P03 | Grove | Three reliefs show name, relationship, offering; lantern reveals matching sites | Three seals light; guardian briefly recognizes community | Order-independent sockets; wrong use explains mismatch |
| P04 | Pump House | Gauge shows low/service/high levels; lower to access mechanism, raise to bridge quay | Waterline and hub dock visibly change | Return ladder/lift at every level; no breath timer on main route |
| P05 | Archive | Two public plaques identify a disputed vessel; match its seal to ledger cabinet | Recover bell mount; optional testimony complicates story | Main clue repeated near cabinet; no random combination |
| P06 | Sanctuary | Three bells marked harbor, refuge, departure; repeat demonstrated order | Fog route stabilizes and hub lighthouse sounds | Sequence replay available; reset without punishment |
| P07 | Grounding Yard | Conduit diagrams match three terminals; redirect discharge to empty pit | Safe machine powers, rod acquired | Preview active route; switches accessible from safety |
| P08 | Pilgrim Stair | Each landing shows next step; power three sequential lift relays | Stairs rise; shortcut lift returns directly to hub | No timed jumping; movers stop at authored heights |
| P09 | Observatory | Align three sighting rings with marked storm anchors | Corridor opens; control construct loses binding | Rings latch independently, no three-switch sprint |
| P10 | Aqueduct | Pipes identify cold reservoir and furnace sockets; move heat to repair flow | Coolant clears refuge route | Heat unit can be recalled at source socket |
| P11 | Granary | Refuge map names two barricades; open route and defend finite evacuation | Civilians reach safety; return gate opens | Civilians safe from incidental shots; retry from checkpoint |
| P12 | Shrine | Existing communal rite identifies vessel's owner and use; place at convergence | Enemy retreat path becomes accessible | Optional sacrifice history enriches context, not solution |
| P13 | Still Refuge | Assigned names fix roles; inhabitant asks to revise theirs | Release one rule while other anchors sustain refuge | Explicit affected rule; cannot destroy all supports accidentally |
| P14 | Veil Stronghold | Four familiar anchor symbols connect invasion paths | Disable paths, then bind threshold while defending it | Each objective latches; bounded waves; replenishment on main route |

## Optional Discovery Chains

| Chain | Evidence Trail | Hidden Action and Reward | Meaning |
| --- | --- | --- | --- |
| D01: The missing orchard keeper | Road token -> village account -> orchard grave | Return token with lantern; witness scene and supply cache | Personal loss behind infrastructure failure |
| D02: The older root channel | Mill repair seam -> grove carving -> village cellar plan | Open service hatch; old workshop and caster capacity lens | Makers adapted older magic rather than inventing it |
| D03: The disputed voyage | Quay mooring -> survivor testimony -> sealed archive shelf | Bell at abandoned berth; preserved witness account | Memory and official history differ |
| D04: The unnamed pilgrim | Stair offerings -> observatory tally -> quiet landing | Rod powers side lift; release sentinel and gain blade technique | Guardian relationship was maintained by ordinary people |
| D05: The borrowed fire | Granary family crest -> shrine record -> refuge hearth | Vessel lights memorial; rescued family responds | A relic's power retains an old decision |
| D06: The inhabitant who changed | Refuge room -> assignment record -> released passage | Optional dialogue route preserves a voluntary enclave | Continuity can accommodate choice |
| D07: The world continuing | Familiar material-world symbols in Veil fragments | Find observation chambers; later inhabited landscapes | Resistance buys lives and time, not a final cosmic explanation |

Secrets also include small navigational rewards: overlooked balconies, safe
flanks, a listening room, a hidden spring. Vary clues; do not make every secret
a cracked wall. Keep all regional chains completable before its exit and warn
before irreversible travel. No optional discovery changes the book's established
history or identifies the champion as Eldrin/Xavrett.

## Production and Validation

First build P01-P03 and D01-D02, two weapons, two enemies, one recoverable actor,
three NPC roles, and four map states. Everything else is a content proposal.
Test required-only play, exploratory play, save/load mid-puzzle, wrong order,
returning through each portal, zero ammo, leaving during dialogue, and death during
an encounter. Confirm quest states and geometry agree after every revisit.

Measure a first-hub required path at roughly 30-45 minutes and exploratory play
at 60-90 minutes initially. These are hypotheses, not promised duration. Required
route completion should never depend on finding D01 or D02. Cut a mechanic if it
adds controls or repetitive travel without an interesting decision.
