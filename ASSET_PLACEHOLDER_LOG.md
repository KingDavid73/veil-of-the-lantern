# Asset Placeholder Log

This project is currently using rough placeholder art while mechanics are being proven out. Anything listed here must be replaced, relicensed, or explicitly cleared before a commercial build.

## Active Placeholders

Campaign environment pass: generated mountain (MT), furnace (AS), refuge (RF)
and Veil (VL) BLOCK, ROCK, METAL and PAVE tiles, plus FRIDGE, FASH,
FREFUGE and FVEIL panoramic skies in `src/textures`. Check repetition and
contrast in the full playthrough.

| File | Used For | Replacement Notes |
| --- | --- | --- |
| `art/bestiary/*.png` | 15 generated dark fantasy enemy animation sheets | Review silhouettes, mirrored handedness and animation transitions before release. Build outputs are derived from these masters. |
| Forge Maul and Rift Scepter sprites in `src/sprites` | Generated weapon pickups and first-person attacks | Review alongside the existing arsenal before release. |
| `src/textures/STNWALL.png` | Test wall and floor source texture | Replace with original environment material set. |
| `src/textures/PORTAL_A.png` | Hub/spoke portal marker A | Replace with original portal/door art. |
| `src/textures/PORTAL_B.png` | Hub/spoke portal marker B | Replace with original portal/door art. |
| `src/textures/PORTAL_C.png` | Hub/spoke portal marker C | Replace with original portal/door art. |
| `src/textures/SWITCH_GATE.png` | Third-gate wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_DOOR.png` | Hub-door wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_END.png` | End-level wall switch texture | Replace with original switch art. |
| `src/textures/SWITCH_SECRET.png` | Secret-door wall switch texture | Replace with original switch art. |
| `src/textures/HUBDOOR.png` | Physical hub sector door texture | Replace with original door/wall art. |
| `src/textures/CLDSKY.png` | Open-sky test ceiling | Replace with original skybox/sky texture. |
| `src/sprites/VKEYA0.png` | Hub key pickup | Replace with original key/item sprite. |
| `src/sprites/VBTNA0.png` | Inactive gate switch | Replace with original wall switch sprite. |
| `src/sprites/VBTNB0.png` | Active gate switch | Replace with original wall switch sprite. |
| `src/sprites/VFST[A-C]0.png` | AI-generated armored gauntlet | Review punch timing and silhouette. |
| `src/sprites/VPIS[A-B]0.png`, `src/sprites/VPGNA0.png` | AI-generated rune caster and crystal | Review crystal pickup readability. |
| `src/sounds/*.wav` | Eight synthesized effects in generate-assets.mjs | Review level balance in play. |
| `src/sprites/VAMOA0.png` | Test ammo icon | Replace with original ammo/item icon. |
| `src/sprites/VMLY*.png` | Melee enemy placeholder frames | Replace with original enemy art/model renders. |
| `src/sprites/VRNG*.png` | Ranged enemy placeholder frames | Replace with original enemy art/model renders. |
| `src/sprites/VORB*.png` | Ranged enemy projectile frames | Replace with original projectile/VFX art. |
| `src/graphics/*.png` | Temporary title, menu, cursor, and border graphics | Replace with original UI art and final menu/title treatment. |

## Cleared / Removed

| File | Notes |
| --- | --- |
| `src/sprites/VPORA0.png` | Removed from the build; portal actors are invisible interaction zones and portal art is now on map walls. |
| `src/sprites/VDRRA0.png` | Removed from the build; hub door is now a real tagged sector with `src/textures/HUBDOOR.png`. |
## CMP01 | The Fading Road

Dedicated AI-generated forest art: `sprites/VTRD[A-D]0.png` and terrain `textures/VR{DIRT,MOSS,LEAF,ASH,PATH,BANK}.png` plus VL/VE shoulder blends. These are source assets. Review for repetition and final art direction.

Dedicated AI-generated `sprites/VTRD[E-M]0.png` cover cloth, token, cart, bell, fern, mill, cartwright, lantern and rubble. Review for scale and repetition. The gutter, distant mill and village barrier are scale stand-ins. Replace procedural `textures/VR{WOOD,WATR}.png` before final art.

## CMP02 | Wayfarer's Rest

AI-generated village art: `sprites/VVIL[A-I]0.png` (well, stall, casks, grower, scout, tender, laundry, board, oven) and `textures/VWINDOW.png`, `VPLANK.png`, `VPAVING.png`, `VROOFS.png`. Review billboard rotation, roof profiles and village gate art. The gauntlet now uses a dorsal view for all three frames.

## CMP03 | The Fallen Orchard

AI-generated `sprites/VORC[A-D]0.png` are the Rootbound Beast's standing, windup, rush and fallen poses. `VORC[E-H]0.png` are the apple tree, sluice key, keeper's grave and supply basket. The mill landing previews CMP04. The grave's Lantern interaction is pending the mill.

## CMP04 | Mill and Root Channels

Dedicated AI-generated mill art: `sprites/VMIL[A-N]0.png` (Thorn Bearer, wheel frames, Witness Lantern, lens, lever, shutter and flour sacks) and `textures/MWATER.png`, `MMASON.png`, `MFLOUR.png`, `MGATE.png`. The test cup shares the grove cup sprite.

## CMP05 | Keeper's Grove

AI-generated `sprites/VGRV[A-D]0.png` cover the fragmented keeper's standing, striking, kneeling and fallen poses. `VGRV[E-M]0.png` cover the three reliefs, handprint, chipped cup, luminous fungi, arch, carving and listening face. Review the arch's billboard rotation and the reliefs at interaction distance. The rider's news currently appears as text at the village board.

## CMP06-CMP09 | Drowned Archive blockout

Dedicated AI-generated harbor art: textures HFRONT, HSLATE, HSTONE, HPLANK, HCOBBLE, HTIDE, HBOOKS, HBRASS, HGLASS and HSTORM. Sprites VPRT[A-P]0 cover four townsfolk, boats, crane, fish stall, pots, bollard, dock light, beacon, valve, bell, rope and cabinet. Synthesized effects: quay.wav and tide0-2.wav. Still shared: custodian, caster, landing ring, clamp, chart, spar, laundry and wheel. The ferry is a billboard behind a rising walkable deck.

## CMP10-CMP13 | Storm Crown

Generated VSTM[A-I]0 sprites: engineer, ore wagon, pennant, rod, broken ring, handle, bowl, cannon and sentinel. Terrain, sky, ironwork, switch sounds and inscriptions are shared blockout assets. The sentinel and engineer currently use single poses.

## CMP14-CMP17 | Ashen Plain

Generated VASH[A-I]0 sprites: wagon, cartwright, grain, Ember Vessel, pins, kiln, clinker, furnace warden and stone hand. Shared village buildings, storm sky, mill and copper materials. Convoy movement is represented by staged spawns, not animated wheels. Replace single-pose enemies and shared sound cues during the combat pass.

## CMP18-CMP20 | Still Refuge

Generated VSTL[A-I]0 sprites: bread host, standing and seated server, seated guest, clock, oath guard, tray seal, roof seal and desk. Shared furnace hand, tether, basin, lantern, sign, bells and architecture. Server relocation and guard combat currently use static poses.

## CMP21-CMP22 | Unfinished Threshold

Generated VEND[A-I]0 sprites for the war camp, ranks, commander, signals, winches and last watch. Static poses for the charge and recovery. Shared harbor masonry, road trees, well, supplies and sound cues.

## Campaign art and audio pass

Generated title painting and credits backdrop (TITLEPIC and CREDIT); generated
FDAY, FRIDGE, FASH and FVEIL skies supersede the shared skies noted above.
The harbor retains HSTORM. Generated sprite families VSGP/VSGN and VXBP/VXBW
are the scattergun and crossbow pickups and recoil frames. VEBR and VEIC
are single-pose enemies. VMAL, VSEA and VARC are the apparition, ward and
ruined arches. Review silhouettes, animation and visibility at other FOVs.

Audio in src/sounds, copied as Ogg files from
[Godot Open RPG, pinned source](https://github.com/gdquest-demos/godot-open-rpg/tree/d59f2f71bc046ac53239a4e590861269e7100a36/assets/sfx).
The [source credits](https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/CREDITS.md)
list Kenney's [Impact Sounds](https://kenney.nl/assets/impact-sounds)
and [RPG Audio](https://kenney.nl/assets/rpg-audio) as CC0.
impactWood_light_002 and impactWood_light_003: granary and farewell knocks.
doorOpen_2: winch. doorClose_4: chamber and seal. chop: crossbow.
Review the mix and confirm file-level provenance before release.
