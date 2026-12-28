# Voluntary Exile — Development Roadmap

**Planning snapshot:** 2026-12-28 · **Status:** experimental development, not a survival release

Read [DEVELOPMENT_STATE.md](DEVELOPMENT_STATE.md) for the exact handoff and
[DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) for the evidence and history.
This is a living roadmap, not a promise of release dates.

## 1. Purpose

Voluntary Exile is an independently maintained development fork of the
open-source Luanti game Exile (Dokimi and the Exile Team). Our immediate goal is
a playable world that combines:

- **Geographical correspondence:** the geographical generator developed
  principally by Po Lu (Halon) for Mineclonia, used as the basis of a
  Minecraft-corresponding Overworld.
- **Experiential fidelity:** Exile's own characteristic wilderness survival,
  environmental hazards, resources, simple technologies, ecological
  relationships and progression toward habitation.

The first objective is not a Minecraft game made with Exile textures, nor a
simulation of every Minecraft structure. It is an Exile experience situated
within a new geographical framework. The demonstrated correspondence is to the
specified Mineclonia generator and reference case; equivalence to every
Minecraft Java version, seed or generation stage has not been established.

See the project's [README](../README.md), the inherited
[Exile Master Design Guide](../doc/Exile_Master_Design_Guide.md), and
[geographical reference verification](../mods/exile_levelgen/GEOGRAPHY_REFERENCE.md).

## 2. Architectural principles

- Separate imported geographical mathematics from Voluntary Exile adapters,
  and preserve attribution, source history and component-specific licensing.
- Keep the ordinary Exile mapgen path functioning while experimenting with
  singlenode; do not assume that native mapgen behavior also works with
  singlenode.
- Keep existing, verified Overworld geography stable when extending indigenous
  Exile geology or creating original deeper geography. A reference fingerprint
  for the raw generator is not a fingerprint of translated, decorated live
  terrain.
- Use reproducible world seeds with exact 64-bit representation. Derive
  new subsystems from separately named positional random streams. Avoid
  global random state and generation-order-dependent decisions.
- Generate an extended subterranean environment from original density
  mathematics, supplemented by deterministic connected networks. Natural
  caverns and network excavation should complement one another, rather than
  one replacing the other.
- Keep continuous geometry, voxel rasterization, world insertion, and
  player traversability as distinct levels of verification.
- Use separate experimental worlds; do not assume any world-format or
  regeneration compatibility through changes to generation.
- Prefer manageable, atomic commits and incremental manual implementation by
  the developer, with tests and review before proposing a stable merge.

## 3. Near-term development priorities

| Milestone | What constitutes completion | State at this snapshot |
|---|---|---|
| A. Geographical investigation | Isolate the generator, verify provenance, reproduce the reference terrain volume and seed behavior. | Established for the tested reference case. |
| B. Experimental terrain | Generate and explore new singlenode worlds with translated Exile terrain, selected native geology and extended caverns. | Implemented; live correspondence and broad compatibility still need testing. |
| C. Basic underground excavation | Rasterize deterministic paths and chambers, verify connectivity and mapchunk independence, integrate without damaging natural caverns or the Overworld. | In progress: Step 33.3 verified mathematical passages and spherical chambers. Step 33.4 next. |
| D. Playable survival alpha | Spawn appropriately, survive and progress with native Exile resources and systems in the new geography. | Not yet established. |
| E. Faithful survival alpha | Repeated actual gameplay across several regions/seeds confirms the characteristic Exile survival and ecological experience. | Not yet established. |
| F. Expanded geographical world | Vertical connections, deeper geology, Undercity and other original Exile geographical systems, with appropriate adaptation. | Planned; details and priority subject to review. |

### C — Finish the immediate underground work

1. Step 33.4: design and implement deterministic continuous capsule
   excavation along cubic Bézier segments. Bound approximation error;
   compute reliable integer bounds; clip work to relevant mapchunk voxels.
2. Step 33.5: verify face-connected passage volumes and passage-to-chamber
   connectivity, including adversarial geometries.
3. Step 33.6: verify mapchunk partition/order independence, before any
   unqualified claim of live-world continuity.
4. Step 33.7: profile real terrain excavation, not only startup mathematics,
   and test isolated live integration in fresh experimental worlds.
5. Step 33.8: inspect source, record results, commit and preserve.
   The exact subdivisions and integration step order may be adjusted during
   technical review.

At this stage, horizontal graph connectivity and chamber connectivity are
already verified, but playable passage excavation, slopes, and connections
between vertical layers are not.

### D — Restore essential Exile survival

After completing the current minimal network excavation, prioritize a
practical survival loop instead of perfecting every aspect of deep geography.

Audit mapgen dependencies and adapt existing Exile systems rather than
reimplementing them unnecessarily:

- Native spawn gates and safe spawning: `mods/spawnex/init.lua` currently
  uses engine spawn-level and biome queries, which must be tested under
  singlenode; verify suitable ground, headroom, climate and recovery behavior.
- Geology and resources: verify rock/sediment distribution, native ore
  generation and required crafting materials. Distinguish freshwater,
  saltwater, coastal soils and other biome-dependent materials.
- Ecology: audit `mods/mapgen/`, `mods/nodes_nature/` and `mods/animals/`
  for biome/decorations assumptions; restore appropriate plants, trees,
  food and usable resources in Po Lu's geographical setting.
- Climate and survival: verify weather, seasons, water, health, rest, clothing
  and shelter under the transformed altitude/biome geography.
- Game progression: exercise gathering, tools, fire, shelter, food, water,
  basic clothing, pottery and early farming through ordinary play.
- Keep the native valleys/carpathian paths as regression targets.
- Document any intentionally disabled or deferred features.

A player should be able to enter a newly generated experimental world as an
ordinary survival player, obtain essential materials without developer
commands or creative inventory, and pursue the recognizable progression from
exposure to a functioning habitation. Test new characters and multiple
seeds/regions so one favorable starting location does not mask deficiencies.

The existing `mods/mapgen/` registrations do not by themselves establish
that native biome placement/decorations execute in a custom singlenode mapgen.
That distinction is a high-priority integration question.

### E — Play, observe, improve

Use sustained gameplay, both as enjoyment and as voluntary investigation,
to identify failures and balance problems. A technically connected cave is not
necessarily walkable; a technically generated plant is not necessarily
accessible where a starting player needs it. Compare the experience with
ordinary upstream Exile behavior without requiring identical terrain.

### F — Deeper integration and longer-term features

The inherited Exile design includes underground, deep underground, mantle,
Undercity, artifacts, volcanic geography and related lore. The current
experimental deep region ends at Y=-2048 and is not a replacement for the
whole native depth range. The original Exile volcanic and rings mapgen scripts
are deliberately not registered when singlenode is selected. Adapt them only
with explicit boundary and compatibility decisions.

Vertical network connections, access from the surface, advanced underground
geology, special structures and other subsystems remain design work, not
implemented promises. Some can follow the first playable survival alpha.

## 4. Broader project vision

Voluntary Exile's README establishes longer-term objectives beyond the
present terrain experiment:

- More intentional character creation, customization and development.
- The transition from wilderness survival toward a durable home, habitation,
  settlement and participation in civilization.
- A comprehensive player manual and systematic world documentation.
- Semantic and museal description, including investigation of CIDOC CRM.
- Long-term preservation of source, attribution and development continuity.

The wider Voxel World Development project seeks thematic consistency across
voxel software. The related Multiscale Civilization concept explores
relationships among individual/player-scale voxel worlds, settlement-scale
economies, and civilization-scale environments. These are wider research
directions, not prerequisites for a playable Voluntary Exile alpha or
commitments to reproduce proprietary games.

## 5. Sustainable planning

The unusually extended development effort on December 28 should not be our
daily expectation. We want development to support actual enjoyment of
voxel worlds, not indefinitely postpone it.

Previous conversational planning estimates were roughly:

- Geographical exploration with new passages: another 4–8 active hours.
- Basic survival alpha: another 10–25 active hours.
- Reasonably faithful survival alpha: another 20–40 active hours, or more.

These were provisional cumulative estimates made before a full integration
audit, not independently validated forecasts. Native mapgen dependencies and
the results of play-testing are material uncertainties. Re-estimate after
the Step 33.4 review and survival-system audit. No fixed working-day
commitment is implied.

Use Instant for routine implementation and straightforward tests, Medium for
complex algorithms or troubleshooting, and High for consequential design,
comprehensive review and continuity reconstruction. Return to Instant when
the higher-reasoning task is complete.

## 6. Durable continuity

The repository is authoritative for committed code. Maintain these three
downstream documents in `docs/`, separate from the inherited `doc/`
design documentation:

- `ROADMAP.md`: objectives, priorities and milestone criteria.
- `DEVELOPMENT_LOG.md`: append milestones, commit links and test evidence.
- `DEVELOPMENT_STATE.md`: update the current branch, dirty files, verified
  fingerprints, limitations and next action.

Keep private world saves, player data, full debug logs and local settings out
of the public repository. Record only necessary, sanitized diagnostic facts.
At major checkpoints, preserve the code as well as the record of it. A
conversation can be replaced; a repository with a reliable handoff makes
development independent of any particular AI conversation.
