# Geographical Reference Verification

## Purpose

This document records the independent verification of geographical generation in Voluntary Exile against the native Mineclonia level generator developed principally by Po Lu (Halon).

The objective is to establish reproducible geographical correspondence before introducing Voluntary Exile-specific geological, ecological and gameplay adaptations.

## Reference Environment

- Verification date: 2026-12-27
- Luanti version: 5.18.1
- Mineclonia source revision: `b3eea695b3abf7bd1b145d969c700af10b90c855`
- Voluntary Exile branch: `experimental/mc-geography`
- Reference seed: `0`
- Preset: Overworld
- Large biomes: disabled
- Minimum preset elevation: -64
- Preset height: 384
- Preset sea level: 63

## Test Volume

The terrain generator was invoked with the following parameters:

- Generation arguments (X, Y, Z): (-32, 0, -32)
- Volume dimensions: 80 × 80 × 80
- Total volume: 512,000 blocks
- Biome sampling origin: (-2, -4, -3)
- Horizontal biome sampling extent argument: 5
- Vertical biome sampling extent argument: 24

## Material Composition

| Material identifier | Mineclonia | Voluntary Exile |
|---|---:|---:|
| `air` | 108206 | 108206 |
| `mcl_core:dirt` | 21769 | 21769 |
| `mcl_core:dirt_with_grass` | 4318 | 4318 |
| `mcl_core:stone` | 340204 | 340204 |
| `mcl_core:water_source` | 8837 | 8837 |
| `mcl_deepslate:deepslate` | 28666 | 28666 |
| **Total** | **512000** | **512000** |

## Geographical Fingerprint

The geographical fingerprint is calculated using SHA-1 over the ordered sequence of material identifiers and corresponding param2 values.

Mineclonia:

`60df8743ae45787eb7e7ef846520b526de29e672`

Voluntary Exile:

`60df8743ae45787eb7e7ef846520b526de29e672`

## Reproducibility

Voluntary Exile produced identical fingerprints across separate execution sessions.

Native Mineclonia independently produced the same fingerprint in all four asynchronous map generation environments:

- Emerge-0
- Emerge-1
- Emerge-2
- Emerge-3

All material counts and geographical fingerprints agreed.

## Initialization Requirements

The native Mineclonia diagnostic initially encountered an uninitialized aquifer lava content identifier.

Investigation established that the lava node was registered but its cached content identifier had not yet been initialized.

Deferring the diagnostic experiment through `core.register_on_mods_loaded` resolved the initialization-order problem.

## Conclusion

The isolated Voluntary Exile geographical generator successfully reproduced the native Mineclonia terrain generator's material sequence and param2 values for the specified reference volume.

This establishes an initial independently verified geographical correspondence.

Verification across additional seeds, geographical regions, generation stages and Minecraft Java Edition versions remains outstanding.

## Subsequent Development

Future development will investigate:

- Translation into Voluntary Exile's native geological materials.
- Integration with Luanti's map generation environments.
- Preservation of geographical correspondence.
- Adaptation of Exile's ecological and environmental systems.
- Broader geographical verification.
- Generation of playable terrain.
