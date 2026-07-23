# Veil of the Lantern

A GZDoom total-conversion starter project aimed at a Hexen-like exploration FPS:
hub-and-spoke maps, persistent discoveries, lore-forward spaces, and fewer but
more meaningful fights.

This repository is structured as a standalone `.ipk3` project from the start.
It does not include Doom, Hexen, Heretic, Freedoom, or other third-party game
assets.

## Build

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

