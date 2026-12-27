# Upstream Source Provenance

## Original project

- Project: Mineclonia

- Upstream repository: https://codeberg.org/mineclonia/mineclonia

- Preservation mirror: https://github.com/Voxel-World-Development/mineclonia

- Source revision: `b3eea695b3abf7bd1b145d969c700af10b90c855`

- Import date: 2026-12-27

- Principal level generator developer: Po Lu

## Purpose

Voluntary Exile incorporates selected Mineclonia source components to investigate and implement geographical correspondence between Minecraft, Mineclonia and Voluntary Exile.

The objective is to preserve geographical correspondence while retaining Exile's distinctive geological, ecological, survival and civilizational systems.

## Imported components

The initial import includes:

- All 57 Lua source files from `mods/MAPGEN/mcl_levelgen`.

- The level generator's text documentation.

- `mods/CORE/mcl_util/table.lua`.

- The original `LICENSE.txt`, `LEGAL.md` and `CREDITS.md`.

The original relative directory structure is retained under `upstream/`.

All 63 imported files were verified against the source working tree using SHA-256 hashes. No differences were detected.

## Licensing and attribution

Mineclonia's general source license is GPL-3.0-or-later, subject to component-specific licensing terms.

Original licensing documents, copyright notices and attribution statements are retained. Third-party components remain subject to their respective licenses.

Additional component-specific licensing verification is ongoing.

## Import exclusions

The initial import excludes textures, schematics, structure templates, translation resources and optional native acceleration code.

These resources may be incorporated subsequently where necessary and appropriately licensed.

## Modification policy

The initial imported source is unmodified.

Voluntary Exile-specific integration should be implemented separately under `adapter/` wherever practical.

Subsequent modifications to imported source should be documented and traceable through Git history.

## Implementation status

This initial import does not constitute an operational geographical generator. Integration, dependency resolution, geographical verification and gameplay testing remain necessary.
