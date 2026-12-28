# Campaign Map Atlas

See the [act outlines](act-outlines.md) for the scenes behind these diagrams.
for progression. The forest teaches a sequence, the harbor allows either
lead first, and either mountain approach reaches the relay.

Conceptual layouts, not final geometry or playable maps. Room boxes describe
spaces, not scale. Solid connections are ordinary routes; dotted connections
are optional exploration. Links between map groups are travel transitions;
inside a group they are physical connections. Return shortcuts open from the
far side. P/D IDs refer to [gameplay design](gameplay-design.md).

Legend: E encounter; N NPC; A artifact/weapon; O observation; S small secret.
Reserve the existing playground map IDs until campaign packaging is deliberate.
Proposed campaign IDs CMP01-CMP22 are planning identifiers only.

## Opening and First Hub: Spatial Sketch

See the [five annotated floor plans](first-hub/README.md) or open the
[printable atlas](first-hub/rootbound-march.pdf) for individual placements.

```text
                       NORTH / next region
                         [GROVE ARCH]
                      opens after P03
                              |
                     [Guardian court O]
                              |
 [Orchard CMP03] --- [Village CMP02] --- [Mill CMP04]
  P01 shelter key     well landmark      P02 channels
  E beast; D01        N keeper/family     E thorn; A lantern
  side overlook       N scout; A weapons D02 service hatch
                              |
 [Grove CMP05] -------+       |
  P03 rite            +-------+
                              |
                        [Road entrance]
                              |
                      CMP01 straight road
                  living -> thinning -> dead
                              |
                         PLAYER START
```

Grove access turns around the village perimeter to a separate map; completion
opens the northern hub arch. It does not require traversing the grove again.

## I: Rootbound March / CMP01-CMP05

```mermaid
flowchart TB
 R["CMP01 Road: canopy -> tracks -> decay -> N barricade"] --> H["CMP02 Hub: well / N keeper, family, scout / A blade and caster"]
 R -.-> RS["D01 roadside token / S shrine"]
 H --> O1["CMP03 Orchard: shelter vista -> trunk fork / O root channels"]
 O3 --> O2["Divert signal / corridor clears"] --> OR["Descent lift"] --> H
 O1 -.-> OS["Overlook bypass / S supplies"] -.-> O2
 O2 -.-> OD["D01 grave / lantern witness"]
 O2 --> OR["Wicket shortcut"] --> H
 H --> M1["CMP04 Mill: P01 gate -> channel overlook -> safe valve lesson"]
 M1 --> M2["E thorn caster / machinery cover -> P02 bypass and valves / A lantern"]
 M2 -.-> MS["D02 repair seam / service workshop / capacity lens"]
 M2 --> MR["Footbridge shortcut"] --> H
 H --> G1["CMP05 Grove: P02 root gate -> P03 three reliefs"]
 G1 --> G2["Name / relationship / offering sites / three overlaps"]
 G2 -.-> GS["S witness niche / dissenting account"]
 G2 --> G3["E fragmented keeper / recognition or fight -> P03 rite"]
 G3 --> GR["Return gate"] --> H
 H -.-> HS["D02 cellar plan / N changed testimony"]
 H --> X["Northern arch after P03 -> CMP06"]
```

Village well court: initially 768-1024 units across; main passages 128-192 wide;
combat courts 512-768 across; doors 96-128 wide. These are proposed greybox
metrics for our player, not historic Doom measurements. Show destinations before
access; keep vegetation collision away from paths. Give the caster's perch a
reasonable aiming angle and the beast an unobstructed lateral dodge lane.

States: dry/orchard open -> key/mill available -> water/grove available ->
recognition/northern exit open. Well water, turning wheel, and opened arch show
the changes. D01 and D02 flags only affect optional rewards and testimony.

## II: Drowned Archive / CMP06-CMP09

```mermaid
flowchart TB
 H["CMP06 Tide Court: lighthouse / gauge / N ferryman and archivist"]
 H --> P1["CMP07 Pump: gauge lesson -> service basin / E pilgrim"]
 P1 --> P2["P04 low-water relay -> service-level bridge"] --> PR["Maintenance lift shortcut"] --> H
 P1 -.-> PS["S submerged chapel / E rippled stalker"]
 H --> A1["CMP08 Upper archive / P05 split-oar plaques"]
 A1 --> A2["Ledger gallery / E two pilgrims, columns -> bell mount"] --> AR["Street gate shortcut"] --> H
 A2 -.-> AS["D03 sealed shelf / survivor account"]
 H --> Q["Lower quay / P04 pontoon"] --> B1["CMP09 Sanctuary / P05 mount socket"]
 B1 --> B2["A Tide Bell / P06 call / ferry arrives"] --> BR["E custodian / remove clamp"] --> H
 B1 -.-> BS["D03 abandoned mooring / memory witness"]
 H -.-> HS["S net loft / ordinary harbor household"]
 H --> X["Ferry safe and clamp removed -> CMP10"]
```

Use two quay elevations and three discrete water states, with a ladder or lift
available in every state. Required traversal has no breath timer. Preview the
archive dock from the hub. Lighthouse sound and opened fog channel are the payoff.

## III: Storm Crown / CMP10-CMP13

```mermaid
flowchart TB
 H["CMP10 Understation: mast landmark / observatory view / N engineer and pilgrim"]
 H --> G1["CMP11 Yard: safe terminal lesson -> P07 conduit court"]
 G1 --> G2["P07 service lift / lower approach"] --> O1
 G1 -.-> GS["S abandoned generator / supplies"]
 H --> P1["CMP12 Stair: P08 relay -> raised steps / E thorn perch"]
 P1 --> P2["P08 offerings landing / upper approach"] --> O1
 P2 -.-> PS["D04 side lift / unnamed pilgrim / blade technique"]
 O1["CMP13 Common landing / A Rod / safety screen"] --> O3["P09 gun and sentinel feeds in either order"]
 O3 --> O2["Divert signal / corridor clears"] --> OR["Descent lift"] --> H
 O1 -.-> OS["S summit niche / maintainers' record"]
 H -.-> HS["S builders' alcove / O reused machinery"]
 H --> X["P09 safe storm corridor -> CMP14"]
```

Three terraced elevations; a mid-climb view back to the mast anchors orientation.
Hazards have marked lanes and safe waiting space. No timed jumping or simultaneous
three-switch sprint. Weather must not conceal combat tells or projectiles.

## IV: Ashen Plain / CMP14-CMP17

```mermaid
flowchart TB
 H["CMP14 Hearth Refuge: chimney / evacuation map / N keeper and family"]
 H --> A1["CMP15 Aqueduct: pipe clue -> heat exchange / A Ember Vessel"]
 A1 --> A2["P10 sockets / E cinder, safe side aisle -> coolant"] --> AR["Canal bridge shortcut"] --> H
 A2 -.-> AS["S thawed record niche / older repairs"]
 H --> G1["CMP16 Granary: evacuation overlook -> P11 two barricades"]
 G1 --> GR["Ramp and breastwork ready"] --> H
 H --> EV["Signal after coolant and barricades / E two pushes"] --> SAFE["Convoy safe"] --> H
 G1 -.-> GS["D05 family home / crest and testimony"]
 H --> S1["CMP17 After convoy / P12 furnace clamps"]
 S1 --> S2["E prepared agent / two invasion anchors -> retreat route exposed"] --> SR["Return arch"] --> H
 S1 -.-> SS["D05 memorial / old sacrifice history"]
 H -.-> HS["S seed store / N family hearth payoff"]
 H --> X["P12 convergence / announced departure -> CMP18"]
```

No global countdown. Rescue waves begin on deliberate initiation. Granary streets
provide flanks; refuge gains inhabitants visibly. Complete optional discoveries
before the announced Veil transition.

## V: Still Refuge / CMP18-CMP20

```mermaid
flowchart TB
 V["CMP18 Pursuit / break operator tether / ford changes"] --> H["Kitchen / N host / server repeats crossing"]
 H -.-> HS["D06 private room / repeated-day evidence"]
 H --> A1["CMP19 Assignments: public rule display -> P13 role archive"]
 A1 --> A2["E warden / barrier with exit -> revise one binding"] --> AR["Return bridge"] --> H
 A1 -.-> AS["D06 voluntary oath / conflicting account"]
 H --> R1["CMP20 Released Passage: P13 opened route -> E oath construct or release"]
 R1 -.-> RS["D06 willing enclave preserved"]
 R1 --> R2["Enemy supply path / frontier exit -> CMP21"]
```

The refuge is helpful before its restrictions emerge. Repetition is thematic,
but entrances and landmarks remain identifiable. Change geometry once through
an authored, tested state; retain voluntary inhabitants and safe retreat.

## VI: Unfinished Threshold / CMP21-CMP22

```mermaid
flowchart TB
 W1["CMP21 Gatehouse / scout / supplies"] --> M["Mustering ground / Bell diverts reserves"]
 W1 --> L["Listening gallery / Rod disables tracking"]
 M --> W1
 L --> W1
 W1 -.-> WS["D07 observation chamber / later inhabited world"]
 L -.-> WF["S attendant account / flank"]
 W1 --> W3["Both raids complete / quiet dispatch lane"]
 W3 --> C1["CMP22 Malakar overlap / E commander / free attendants"]
 C1 --> C2["P14 Still Refuge binding / test full protection"]
 C2 -.-> CS["D07 quiet witness chamber / incomplete history"]
 C2 --> C3["Open bypass / bind deep branch / E final defense"]
 C3 --> C4["Road across centuries / optional reply / credits"]
```

Final court loops around the two branches with a raised return walk,
cover and main-route resupply. No secret power required.
The player attacks invasion infrastructure and defends the result. A later-world
glimpse supports ongoing survival without resolving the champion's identity.

## Handoff and Review

For each room sketch next, mark elevation, sightlines, P/D IDs, enemy wake trigger,
supplies, required flags, entrance facing, shortcuts, and visible state changes.
Test walking and combat scale before detailing. Keep each required route solvable
with no secret rewards. Finish the forest cluster before expanding the campaign.
