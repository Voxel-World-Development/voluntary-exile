# Third-Party Licensing

This directory contains supplementary licensing documents for
source incorporated into Voluntary Exile's geographical generator.

## Batteries

- Project: https://github.com/1bardesign/batteries
- Copyright: 2021 Max Cahill
- General library license: Zlib
- License document: Batteries.txt
- Verified historical revision: `2c76b7dde0e4d704ca1b35e7245b719064e2675c`
- Original source file: `sort.lua`
- Mineclonia integration commit: `54df93dbf`
- Mineclonia integration author: Po Lu
- Integration date: 2025-06-24
- Imported component: stable sorting implementation in
  `upstream/mods/CORE/mcl_util/table.lua`

The sorting implementation incorporates MIT-licensed work by
Dirk Laurie and Steve Fisher, copyright 2013, with modifications
by Max Cahill in 2018 and 2020.

The original MIT notice is preserved in `Laurie-Fisher-MIT.txt`.

The implementation was adapted by Mineclonia from Batteries.
The inherited attribution is retained.

## Luanti

- Project: https://github.com/luanti-org/luanti
- Copyright: Perttu Ahola and contributors
- General source license: LGPL-2.1-or-later
- License document: LGPL-2.1.txt
- Original licensing document: Luanti-5.11.0-LICENSE.txt
- Verified historical version: 5.11.0
- Original source file: `builtin/common/misc_helpers.lua`
- Original function: `string.split`
- Mineclonia integration commit: `d13337647`
- Mineclonia integration author: Po Lu
- Integration date: 2025-05-24
- Attribution commit: `2dc74fb6e`
- Imported component: string splitting implementation in
  `upstream/mods/MAPGEN/mcl_levelgen/features.lua`

The inherited attribution to Luanti is retained.

## MD5 and SHA-2

The imported md5.lua and sha2.lua implementations retain
their original MIT license notices within their source files.

## Mineclonia

The original Mineclonia licensing and attribution documents
are preserved in the upstream directory.

## Verification Status

Historical source matches for the Batteries-derived and
Luanti-derived implementations were verified on 2026-12-27.

The exact upstream revisions originally consulted by the
Mineclonia developer remain unconfirmed.

This document supplements, rather than replaces, the
original licensing and attribution statements.
