# Voluntary Exile — Development Log

**Reconstructed:** 2026-12-28, America/New_York
**Repository:** [Voxel-World-Development/voluntary-exile](https://github.com/Voxel-World-Development/voluntary-exile)
**Experimental branch:** `experimental/mc-geography`
**Latest source checkpoint:** `a61d6842` (Step 33.1–33.3)

This record combines the committed Git history, the repository's existing
reference/provenance documents, and reported runtime diagnostics. The Step 33
source additions were initially local and uncommitted at reconstruction,
but were subsequently reviewed and committed as `a61d6842`.
The full earlier conversation was not available verbatim; the chronological
record uses actual Git commits rather than inventing a one-to-one mapping
between earlier numbered chat steps and commits. Timestamps below use UTC
as recorded by Git; local December 27–28 timestamps can differ by five hours.

For the precise current handoff, see [DEVELOPMENT_STATE.md](DEVELOPMENT_STATE.md).
For remaining objectives, see [ROADMAP.md](ROADMAP.md).

## 1. Establish the independent fork (December 27)

The project preserves upstream Exile history and existing licenses and
concentrates new development within Voxel World Development. Exile is
originally by Dokimi and developed by the Exile Team, upstream at
<https://codeberg.org/Mantar/Exile>. The GitHub repository is an independently
maintained copy; GitHub reports it as a standalone repository, not a
GitHub-network fork. This does not change its relationship to upstream.

| Commit (UTC) | Recorded development |
|---|---|
| [5ae3e6e](https://github.com/Voxel-World-Development/voluntary-exile/commit/5ae3e6e) · Dec 27 16:32 | Redirect submodules to Voxel-World-Development preservation mirrors. |
| [29d5d39](https://github.com/Voxel-World-Development/voluntary-exile/commit/29d5d39) · 17:23 | Establish Voluntary Exile game identity. |
| [67242ab](https://github.com/Voxel-World-Development/voluntary-exile/commit/67242ab) · 17:38 | Document identity, objectives and licensing. |
| [dcf1530](https://github.com/Voxel-World-Development/voluntary-exile/commit/dcf1530) · 17:50 | Establish contribution guidelines. At this reconstruction, remote `master` still points here. |

Four mirrored Git submodules are recorded in `.gitmodules`:
`mods/naturalslopeslib`, `utilities/minetest_schemedit`,
`mods/mapchunk_shepherd`, and `mods/events_api`.

The initial contribution guidelines establish a seed-zero development
reference, separate test worlds, preservation of attribution and licenses, and
feature branches for experimental changes. See
[CONTRIBUTING.md](../CONTRIBUTING.md).

## 2. Import and isolate geographical mathematics

| Commit (UTC) | Recorded development |
|---|---|
| [03f254c](https://github.com/Voxel-World-Development/voluntary-exile/commit/03f254c) · Dec 27 22:24 | Import Mineclonia geographical source with provenance and licensing. |
| [65e6f4a](https://github.com/Voxel-World-Development/voluntary-exile/commit/65e6f4a) · 22:51 | Initialize Mineclonia geographical preset within Voluntary Exile. |
| [68eb1f6](https://github.com/Voxel-World-Development/voluntary-exile/commit/68eb1f6) · 23:18 | Initialize isolated Overworld terrain generator with material registry and IPC adapter. |
| [2657197](https://github.com/Voxel-World-Development/voluntary-exile/commit/2657197) · Dec 28 00:02 | Verify reproducible geographical elevation sampling with seed zero. |
| [fe0b665](https://github.com/Voxel-World-Development/voluntary-exile/commit/fe0b665) · 00:06 | Verify vertical geographical material sampling with seed zero. |
| [5a0cc2e](https://github.com/Voxel-World-Development/voluntary-exile/commit/5a0cc2e) · 00:14 | Enable isolated three-dimensional biome generation. |
| [2d13fb5](https://github.com/Voxel-World-Development/voluntary-exile/commit/2d13fb5) · 00:24 | Establish Mineclonia-derived geographical material group registry. |
| [e5489d0](https://github.com/Voxel-World-Development/voluntary-exile/commit/e5489d0) · 00:26 | Initialize Mineclonia geographical cave and ravine carvers. |
| [bae869b](https://github.com/Voxel-World-Development/voluntary-exile/commit/bae869b) · 00:29 | Verify reproducible three-dimensional geographical terrain generation. |
| [828e5cc](https://github.com/Voxel-World-Development/voluntary-exile/commit/828e5cc) · 01:03 | Document independently verified geographical correspondence with Mineclonia. |
| [d36b5d5](https://github.com/Voxel-World-Development/voluntary-exile/commit/d36b5d5) · 02:59 | Verify third-party geographical generator provenance and preserve original copyright notices. |

### Provenance (repository documentation)

Source project: Mineclonia, principally Po Lu (Halon)'s level generator.
Revision: `b3eea695b3abf7bd1b145d969c700af10b90c855`.
Upstream: <https://codeberg.org/mineclonia/mineclonia>.
Preservation mirror: <https://github.com/Voxel-World-Development/mineclonia>.

The import on December 27 contains 57 Lua levelgen files, levelgen text
documentation, `mcl_util/table.lua`, and original licensing/credit
documents. All 63 initially imported files were SHA-256-compared to the
source working tree with no differences. Textures, schematics, structure
templates, translation resources and optional native acceleration code were
excluded. Original relative paths are under
`mods/exile_levelgen/upstream/`; integration code is separately in
`adapter/`.

Main project licensing is GPLv3; imported Mineclonia source generally uses
GPL-3.0-or-later, subject to component exceptions. Supplementary license
records identify the Batteries stable-sort lineage (Zlib and embedded
Laurie/Fisher MIT attribution), Luanti's string splitting (LGPL-2.1-or-later),
and MD5/SHA-2 MIT notices. Historical source matches were verified, but
the exact revisions originally consulted by Mineclonia for the
Batteries/Luanti snippets remain unconfirmed. Do not treat this as a legal
opinion or completed release audit.

Authoritative references:
[UPSTREAM.md](../mods/exile_levelgen/UPSTREAM.md) and
[licenses/README.md](../mods/exile_levelgen/licenses/README.md).

### Reference geography (committed verification)

The independent Mineclonia/Voluntary Exile test used Luanti 5.18.1, seed
`0`, Overworld, large biomes off, preset min Y=-64, height=384 and
preset sea level=63. The sample generated arguments (-32, 0, -32),
80×80×80 nodes, 512,000 total; biome sampling origin (-2, -4, -3),
horizontal extent argument 5, vertical extent argument 24.

| Material ID | Nodes in each generator |
|---|---:|
| air | 108,206 |
| mcl_core:dirt | 21,769 |
| mcl_core:dirt_with_grass | 4,318 |
| mcl_core:stone | 340,204 |
| mcl_core:water_source | 8,837 |
| mcl_deepslate:deepslate | 28,666 |
| Total | 512,000 |

SHA-1 of the ordered names and param2:
`60df8743ae45787eb7e7ef846520b526de29e672`.

All counts and fingerprints matched between isolated Voluntary Exile and
native Mineclonia. Mineclonia independently reproduced the same fingerprint
in Emerge-0 through Emerge-3. Initial Mineclonia aquifer lava initialization
was corrected for the diagnostic by deferring through
`core.register_on_mods_loaded`.

This proves correspondence for the documented pre-translation test, not
every live mapchunk, other seeds, actual Minecraft editions or gameplay
systems. Full evidence: [GEOGRAPHY_REFERENCE.md](../mods/exile_levelgen/GEOGRAPHY_REFERENCE.md).

## 3. Extend the original geography beneath the Overworld

| Commit (UTC) | Recorded development |
|---|---|
| [d29de8f](https://github.com/Voxel-World-Development/voluntary-exile/commit/d29de8f) · Dec 28 04:05 | Fix invalid position passed to lava eruption node replacement. |
| [e394da2](https://github.com/Voxel-World-Development/voluntary-exile/commit/e394da2) · 04:08 | Verify continued three-dimensional noise variation beneath Overworld boundary. |
| [e751284](https://github.com/Voxel-World-Development/voluntary-exile/commit/e751284) · 04:18 | Establish original extended underground terrain density mathematics. |

The lava fix is localized in `mods/nodes_nature/liquids.lua`: use the
first returned scoria position (`scpos[1]`), not the whole result list, in
`core.set_node`.

Deep raw noise sampling demonstrated continued variation outside the normal
preset range, motivating original independent subterranean density rather
than simply extending the upstream bounded terrain generator. The density
combines a cavern field and a two-field tunnel intersection with separately
named deterministic noise streams. Positive density is solid; negative is
void. This work initially ran only in diagnostics.

## 4. Introduce live experimental geography (December 28)

| Commit (UTC) | Recorded development |
|---|---|
| [ee99ec5](https://github.com/Voxel-World-Development/voluntary-exile/commit/ee99ec5) · 13:03 | Enable singlenode selection and separate reusable geographical generator initialization. |
| [e8d8e68](https://github.com/Voxel-World-Development/voluntary-exile/commit/e8d8e68) · 13:26 | Support Mapchunk Shepherd with custom geographical generation; update its submodule to `34616a212f293b543552ee0211426b5834453a69`. |
| [9b77a6e](https://github.com/Voxel-World-Development/voluntary-exile/commit/9b77a6e) · 13:45 | Implement first playable asynchronous geographical terrain generation. |
| [0036239](https://github.com/Voxel-World-Development/voluntary-exile/commit/0036239) · 14:44 | Support world-selected 64-bit geographical seeds without precision loss. |
| [475b909](https://github.com/Voxel-World-Development/voluntary-exile/commit/475b909) · 15:28 | Integrate Exile native geological strata and mineral generation with geographical terrain. |
| [b8b2a12](https://github.com/Voxel-World-Development/voluntary-exile/commit/b8b2a12) · 15:45 | Restore upland coquina geology and constrain geological generation to Overworld boundaries. |
| [99ccabb](https://github.com/Voxel-World-Development/voluntary-exile/commit/99ccabb) · 15:57 | Implement and verify continuous interpolated deep terrain density sampling. |
| [c402428](https://github.com/Voxel-World-Development/voluntary-exile/commit/c402428) · 16:38 | Implement first experimental extended underground geography with interpolated cavern density. |

The singlenode path registers a separate asynchronous mapgen script, while
non-singlenode runs the isolated diagnostics. The generator uses its own
material ID registry, an isolated Lua environment, and namespace-prefixed
IPC; translation maps generated materials to registered native Exile nodes.
Unmapped names assert instead of being invisibly replaced. The active
adapter uses 80-node cubic mapchunks, an exact unsigned-decimal seed
round-trip, the Y offset 64 and reversed Z mapping. See state document.

Native mineral deposits are applied through `core.generate_ores` after
material translation, clipped to the Overworld. Limestone at Y≥51 is
translated to coquina. New deeper terrain is granite and air, bounded at
Y=-2048 with 64-node solid-density transition bands. Four-node globally
aligned trilinear sampling permits efficient cavern density evaluation.
The sampler checks identical independent samples, exactness at grid points
and equal values in overlapping regions.

Rings/Mt Meru and volcano mapgen scripts are gated off in singlenode
(commit 9b77a6e). This is an intentional temporary compatibility decision;
it is not evidence that those systems have been integrated. Native flora,
spawning and the survival loop still need an audit.

## 5. Step 29–31: Quantify natural underground connectivity

| Commit (UTC) | Recorded development |
|---|---|
| [34f274a](https://github.com/Voxel-World-Development/voluntary-exile/commit/34f274a) · 18:34 | Implement and verify three-dimensional underground connectivity diagnostics. |
| [307b8fd](https://github.com/Voxel-World-Development/voluntary-exile/commit/307b8fd) · 18:52 | Consolidate deep terrain transition mathematics without changing geographical behavior. |
| [c0890b2](https://github.com/Voxel-World-Development/voluntary-exile/commit/c0890b2) · 19:04 | Expand underground connectivity baseline across nine horizontal sampling locations. |

The connectivity analyzer is a six-neighbor flood-fill over a boolean
voxel mask with x-fastest, then y, then z indexing. It distinguishes largest
component, enclosed components (including enclosed ≤64-node components)
and boundary-touching components. Its independent fixtures provide a
basis for later chamber and passage tests.

The Step 31 natural cavern baseline sampled X and Z centers independently
at -512, 0, and 512, across eight depths, each volume 80³. Total:
72 volumes, 36,864,000 nodes. Recovered historical user-reported summary:

| Center Y | Mean void % | Mean largest-component % of void |
|---:|---:|---:|
| -160 | 3.2595 | 80.8748 |
| -256 | 18.1789 | 75.1084 |
| -512 | 15.4887 | 78.3907 |
| -768 | 19.9668 | 77.7640 |
| -1024 | 22.1169 | 89.7827 |
| -1536 | 20.6207 | 73.0365 |
| -1920 | 18.9072 | 74.3774 |
| -2016 | 5.1487 | 88.7735 |

Reported elapsed time: 2147.57 ms. Connectivity means apply to nonempty
samples, per the committed probe. These figures were recovered from an
earlier contextual summary of user logs, not rerun in this reconstruction.
If exact raw evidence is required, re-execute
`deep_connectivity_probe.lua` through the inactive test world or retrieve
the original local debug log.

The results motivated a coherent, guaranteed graph of tunnels and chambers
in addition to—not instead of—naturally occurring cavern volumes.
A large component within a sampled cube does not establish worldwide or
vertical connectivity.

## 6. Step 32: Deterministic underground networks

[486a22ee](https://github.com/Voxel-World-Development/voluntary-exile/commit/486a22eea8387bcdf5ee4e46aa4eb4a14423c8cb)
· 2026-12-28 21:48 UTC: **Implement deterministic underground networks and
accelerate geographical RNG initialization.** Remote experimental branch
head confirmed at reconstruction.

The network occupies a full-strength underground band with 128-node cells,
14 horizontal layers (`cy=0..13`), Y=-1984 through -193 inclusive. Each
cell has a deterministic, centrally displaced junction (coordinate offsets
32–96 from cell origin), radius 6–10. A canonical edge joins adjacent
horizontal cells only. In each 2×2 group, either retain all four sides
(35% selection threshold) or remove one, preserving group connectivity.
Each shared boundary between neighboring groups has exactly one selected
bridge. No vertical connections yet.

The seed-zero probe covers cx,cz=-4..3, i.e. 8×8 cells per layer.
Recovered historical totals:

| Metric | Result |
|---|---:|
| Layers | 14 |
| Junctions | 896 (64 per layer) |
| Edges | 1,085 |
| 2×2 groups | 224 |
| Internal group loops | 77 |
| Inter-group bridges | 336 |

Each sampled layer is connected; 224×3 + 77 + 336 = 1,085.
Network fingerprint:
`799343d1dcb427182f8ccb7b354677be659faef5`.
This exact fingerprint was also confirmed by the user's later Step 33.2
runtime log.

The independent seed enumeration test uses 224 junctions for each of the
decimal seed strings `0`, `1`, `9007199254740992`,
`9007199254740993`. The source asserts repeatability, exact parsing,
distinct fingerprints, and correct edge enumeration. It tests seeds above
the range where a Lua floating-point number represents every integer
exactly. Recovered test fingerprints (different sample from the main
network fingerprint):

- Seed 0: `64d49cdab546ca4300540d7d49711eab7029ad62`
- Seed 1: `5d6d2c249398b0eb20bfebd41d873dbb6875da3a`
- The exact two high-seed hashes were not recovered; rerun or obtain the
  original local log rather than guess.

Named RNG construction was accelerated by letting the imported MD5
implementation use Luanti's bitwise arithmetic library through the adapter,
without changes to the imported source. Bootstrap verifies known MD5 values
for the empty string and "abc", and 131 original-vs-accelerated binary
digests (lengths 0–130). Profiling measures named RNG creation, junction
generation, connection selection and enumeration; exact historical profile
timings are not available in this reconstruction. The reference geography
and network fingerprints remain the regression checks.

## 7. Step 33 — Passage and chamber geometry

[a61d6842](https://github.com/Voxel-World-Development/voluntary-exile/commit/a61d6842)
· 2026-12-28: **Implement and verify deterministic underground passage and
chamber geometry.**

This checkpoint preserves Steps 33.1–33.3 in five source files,
with 585 insertions and no deletions. The staged whitespace check passed.
Continuous capsule excavation and live mapgen integration remain pending.
The next development step is 33.4.1.

### 33.1–33.2: Deterministic passage curves

`deep_passage.lua` derives a cubic Bézier curve from a canonical edge.
The positional stream is `exile_levelgen:deep_passage_v1`, independently
of the network RNG. Endpoints are the two junctions; the two control points
are at one-third and two-thirds linear progress with up to 20 nodes of
displacement **per coordinate axis**, clipped to the associated two-cell
bounding box inset by passage radius. Radius is an integer 3–5 nodes.

`deep_passage_probe.lua` verifies repeated generation, reverse edge
requests, endpoint exactness, radius, convex-hull and sampled containment.
The diagnostic uses 32 equal parameter subdivisions: 33 samples per edge,
not a final excavation resolution. Length is a polyline approximation;
deviation is distance from the straight connection at the same parameter,
not perpendicular distance from the connection.

Actual user logs, Dec 28 Eastern time:

| Metric | 17:01:17 | 17:02:35 |
|---|---:|---:|
| Passages | 1,085 | 1,085 |
| Curved | 1,085 | 1,085 |
| Samples | 35,805 | 35,805 |
| Polyline length | 147,975.78 m | 147,975.78 m |
| Direct length | 145,099.23 m | 145,099.23 m |
| Length ratio | 1.019825 | 1.019825 |
| Maximum parameter-relative deviation | 21.6268 m | 21.6268 m |
| Elapsed | 129.30 ms | 116.11 ms |

Both sessions yielded the passage fingerprint
`3495d0ddf8d7b6821fb26fb0bcf256a5756af080`, and the first printed the
unchanged reference Overworld and network fingerprints.

At this point retain current geometry and displacement parameters; visual
naturalness, actual voxel excavation and walkability are not verified.

### 33.3: Spherical junction chambers

`deep_chamber.lua` uses the existing junction's integer radius and center,
an inclusive integer voxel bounding box, and squared-distance containment.
It introduces no new randomization. `deep_chamber_probe.lua` rasterizes
five representative radii and runs the existing face-connectivity
analyzer. Integer translation preserves their lattice geometry; the test
also verifies bounds for all 896 sampled junctions.

Actual user log, Dec 28 17:08:07 Eastern time:

| Radius | Included voxels | Components | Largest component |
|---:|---:|---:|---:|
| 6 | 925 | 1 | 925 |
| 7 | 1,419 | 1 | 1,419 |
| 8 | 2,109 | 1 | 2,109 |
| 9 | 3,071 | 1 | 3,071 |
| 10 | 4,169 | 1 | 4,169 |

896 chambers, sum of representative translated voxel counts 2,196,698,
elapsed 14.17 ms. Chamber fingerprint:
`ac76b69df47ae615e5ce314412ec63251c330140`.
Passage fingerprint unchanged. No live terrain modified by these modules.

The 896 individual voxel sets were not all rasterized; their counts
follow from the representative radii and integer translations. Passage
union, player traversability and actual world insertion still need testing.

Local status at the last report: five files, 585 inserted lines, no
deletions; module diffs for passage and chamber were inspected, and the
bootstrap integration inspected. Complete probe diffs should still be
reviewed before committing. A familiar LF-to-CRLF Git warning appeared for
bootstrap, but no diff-check errors were reported.

## 8. Next entry

Step 33.4.1 — Capsule excavation algorithm design. Review before writing
production code. See [DEVELOPMENT_STATE.md](DEVELOPMENT_STATE.md) for exact
current files, verification procedure, open risks and restart checklist.

When a new checkpoint is reached, append its date, code commit(s), concrete
test evidence, deliberate design choices, limitations and next action here.
