# Doom / Hexen Design Research

Research date: 2026-09-30. This document separates source observations from our
design recommendations. It is a focused document/code study, not a claim that
every original map has been played or measured during this pass.

## Sources and Findings

### The design bible is a proposal, not the shipped rulebook

Tom Hall's [Doom Bible, revision .02](https://gheja.github.io/game-design-documents/doombible.pdf)
describes episodes through story, actors, distinctive features, locations,
puzzles, traps, and discoveries. Its early concept includes spreading invasion
and crossing into the attackers' territory. Treat it as a useful example of
organizing a design document, not a specification of released Doom. For this
project, each map gets a practical objective, encounter role, observation,
optional discovery, and payoff. Architectural purpose helps the lore feel lived in.

### Romero: spatial variety and iteration

In a [direct Romero interview](https://gamesbeat.com/john-romero-isnt-done-with-the-first-person-shooter-genre-he-co-created/),
he describes establishing Doom's spatial style and avoiding areas that resembled
Wolfenstein's limitations. Our application: use elevation, changing sightlines,
loops, and distinctive spaces instead of a succession of flat rectangular rooms.
The commonly circulated eight-rule list is useful, but this pass did not verify
its exact wording against an original Romero publication. Do not present it as
a binding or universally applicable design bible.

Our mapping rules: align textures; frame material transitions; contrast spacious
and enclosed areas; make landmarks recognizable; preview reachable destinations;
loop back through understood spaces; and reward observation. Changes in floor
material may use a border rather than a mandatory height change when accessibility
or traversal would suffer. Distant scenery need not all be traversable, but a
prominent playable-looking reward should have an actual route.

### Hexen hubs: persistent architecture as progress feedback

[Reconstructed Seven Portals scripts](https://github.com/fragglet/hexen-acs-reconstructed/blob/trunk/map02.acs)
provide inspectable evidence of world-state checks, doors, delayed actions, and
hub progression. Reconstructed code is not the original authored script source.
The [original Raven development files](https://github.com/svkaiser/hexen-development-files)
also provide a map/script reference corpus for later implementation study.

Our application: each spoke repairs a visibly distinct part of the hub landmark.
Avoid a distant switch whose only feedback is an unexplained message. Make return
trips reveal a new route, changed inhabitants, or altered architecture. Limit
critical cross-map dependencies to one clear regional chain, with independent
optional branches. These are our adaptations, not claims that Hexen followed them.

### Doom threats: movement roles matter more than health

The [original Doom enemy implementation](https://github.com/id-Software/DOOM/blob/master/linuxdoom-1.10/p_enemy.c)
distinguishes melee checks, projectile attacks, line attacks, chase behavior, and
pain responses. The imp can attack at range or close up; the demon's attack is
melee. Their combination creates different movement demands. For our game,
pair a pursuer with a slow projectile caster, provide flanking space, and avoid
enemy hitscan attacks during the introductory chapter. Standard chase behavior
does not inherently mean a ranged enemy keeps its distance: a retreating caster
needs explicit behavior and geometry that supports it.

### Hexen threats: readable states and bounded defenses

GZDoom's [Ettin implementation](https://raw.githubusercontent.com/ZDoom/gzdoom/master/wadsrc/static/zscript/actors/hexen/ettin.zs)
provides a straightforward chase/melee/pain/death reference. Its
[Centaur implementation](https://raw.githubusercontent.com/ZDoom/gzdoom/master/wadsrc/static/zscript/actors/hexen/centaur.zs)
uses a defensive pain sequence that becomes reflective and invulnerable, then
returns to normal behavior. The [stalker implementation](https://raw.githubusercontent.com/ZDoom/gzdoom/master/wadsrc/static/zscript/actors/hexen/serpent.zs)
provides a reference for terrain-linked emergence and attacks.

Our application: shield enemies expose a short, obvious vulnerability; water
ambushers announce themselves with ripples. Avoid long invulnerable waiting
periods, unreadable reflections, or enemies that disappear indefinitely. Native
engine state patterns are implementation references, not permission to ship the
original games' artwork or assume our proposed AI already exists.

## Coherence Rules for This Game

1. Required progress is easier to read than optional discovery. A first-time
   player should finish without a walkthrough or exhaustive wall searching.
2. One new mechanism per teaching space. Recombine learned mechanisms later.
3. Give every required action a clue, confirmation, persistent result, and route
   forward. Symbols repeat between controls and their affected architecture.
4. Offer shortcuts when objectives complete. No automatic repopulation tax for
   revisiting safe places. Scripted escalation must have a story cause.
5. A combat room needs movement choices: lateral space, cover, retreat, or an
   alternate approach. Do not hide attacks behind the player's arrival point.
6. A puzzle must remain solvable in every reachable state. Quest tools cannot be
   spent, destroyed, or dropped; required resources cannot run out.
7. Hidden content has an authored clue. A crack, sound, view, repeated symbol, or
   testimony earns discovery; an arbitrary unmarked wall does not.
8. Lore distinguishes evidence from interpretation. NPCs can disagree; the journal
   records observations without resolving every cosmic question.
9. Optional power is convenience or a new approach. Baseline weapons and supplies
   support the entire required route, including the finale.
10. Changes in the Veil have consequences, but the player learns local rules.
    Metaphysical uncertainty must not become arbitrary controls or damage.

## Mapping Review Card

Before detailing a map, walk the greybox and answer: Where is the landmark?
What does the player want? Where is the next clue? Which gate is affected?
What changes after completion? Where is the shortcut? Can the required route
be completed with no secrets and no optional lore? Can an explorer find at
least three distinct rewards without repeating the same interaction?

Test with a new player. Record wrong turns, unclear interactions, softlocks,
repeated travel, combat damage, resource starvation, and missed visual payoffs.
Tune from observation rather than assuming that a diagram proves good pacing.

## Campaign review: the player sees the consequence

Use these tests for the next detailing passes. They are design interpretations,
not quotations or a claim that the prototype passes a blind playtest.

- **Can I recognize the route from the other direction?** Apply
  [Romero's landmark advice](https://www.helldoradoteam.com/2018/12/19/john-romeros-level-design-tips/)
  at the scale of the town: apple trees, wheel, dead trunks and north bell.
  Ask a first-time player to point out each route from the well.
- **Did I learn a rule or just press two adjacent objects?** Following
  [Ron Gilbert's puzzle design essay](https://grumpygamer.com/why_adventure_games_suck/),
  let the player reverse the divider and observe the west trough before
  committing. The optional workshop crank operates the same machinery.
  Both solutions must restore the water, light the lantern and open the grove.
- **Can I recover a clue I missed?** The automap recalls observations by
  region. On a return to the village, the scout and cart gather at the board.
  Test the quiet route too: missing the cart signal must never lock the road.
- **Does fighting change where I stand?** Use the questions raised by
  [DOOM's push-forward combat talk](https://www.gdcvault.com/play/1024940/Embracing-Push-Forward-Combat-in)
  without adopting mandatory aggression. Check the mill's covered caster
  pickup, the orchard's sidestep lane, and the final shelter's exposed flank.
  The current campaign gauntlet and caster both hit for 15 before modifiers;
  the gauntlet has 80 reach, the caster spends one charge. Compare first-time
  clear rates before changing enemy health or adding more ammunition.

Remaining checks: recognition of the three grove sites without compass
directions, alternate approaches to repeated ranged encounters, and whether
players recall the shelter during the second wave without a verbal hint.
