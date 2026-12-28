# Veil of the Lantern

A GZDoom total-conversion starter project aimed at a Hexen-like exploration FPS:
hub-and-spoke maps, persistent discoveries, lore-forward spaces, and fewer but
more meaningful fights.

This repository is structured as a standalone `.ipk3` project from the start.
It does not include Doom, Hexen, Heretic, Freedoom, or other third-party game
assets.

## Build

Install Node.js 22 LTS or newer and run `npm ci` once from the repository root.
The build slices the transparent sheets in `art/bestiary` into GZDoom sprites.
Each sheet uses five columns (ready, two steps, windup, strike) and five
views (front through back, facing right). Three mirrored views complete
the eight directions. The last row is a shared hit-to-corpse sequence.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build.ps1
```

The package is written to:

```text
dist\veil-of-the-lantern.ipk3
```

## Run

```powershell
powershell -ExecutionPolicy Bypass -File scripts\run.ps1
```

The run script expects the local test runtime at:

```text
tools\gzdoom-4-14-2\gzdoom.exe
```

The default start is CMP01. Use `-Map MAP01` for the mechanics playground.
Direct chapter starts such as `-Map CMP20` supply earlier quest items.
When an open game holds the main package, the launcher selects the latest preview.

## Campaign checks

Run `powershell -ExecutionPolicy Bypass -File scripts/test-campaign.ps1`
with the local runtime installed. This builds the game and checks terrain,
then runs an isolated test add-on. For just the geometry check after a build,
run `node scripts/check-campaign.mjs`.

The terrain pass models walking without jumping, in the initial and solved
states, ignoring actor collisions. The engine pass crosses actual exit lines
with one inventory, uses puzzle actors directly and deals scripted damage to
clear required encounters. It ends at the last rail. It does not measure
navigation clarity, aim, combat difficulty or the final fade.

## Layout

```text
src/                 Source files that become the .ipk3
src/mapinfo/         Game, hub, and map definitions
src/zscript/         Player, weapon, monster, and gameplay classes
src/maps/            Generated map WADs
src/textures/        Original wall textures
src/flats/           Original floor/ceiling textures
src/graphics/        Original menu/title graphics
src/sprites/         Original sprite placeholders
scripts/             Build, run, and asset-generation scripts
docs/                Design and production notes
```

## Commercial Safety Baseline

See [docs/commercial-readiness.md](docs/commercial-readiness.md). The short
version: keep all game content original or properly licensed, keep GZDoom
runtime files separate from source, and handle GPL/source-license obligations
when distributing the engine.

