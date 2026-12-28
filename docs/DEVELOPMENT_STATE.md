# Voluntary Exile — Current Development State

**Handoff snapshot:** 2026-12-28, America/New_York
**Resume at:** Step 33.4.1 — Capsule excavation algorithm design
**Status:** experimental; Step 33.1–33.3 are locally implemented and tested,
not yet committed.

This is the entry point for a new development conversation. Read this file,
[DEVELOPMENT_LOG.md](DEVELOPMENT_LOG.md) and [ROADMAP.md](ROADMAP.md) before
making changes. Reinspect the source and current local Git state; this
document describes a dated snapshot, not necessarily the latest working tree.

## 1. Repository and working environment

- Repository: <https://github.com/Voxel-World-Development/voluntary-exile>
- Development branch: `experimental/mc-geography`
- Latest source checkpoint: `a61d6842`
  (Steps 33.1–33.3: deterministic underground passage and chamber geometry).
- Previous verified remote code commit:
  `486a22eea8387bcdf5ee4e46aa4eb4a14423c8cb`
  (Step 32: deterministic networks and accelerated RNG initialization).
- Remote default branch: `master`; at this snapshot,
  `dcf153011985fcea57ab63593916a00fd0e65c80`.
  Do not push or merge experimental work into master prematurely.
- Local developer checkout:
  `C:\Users\Me\LuantiDevelopment\voluntary-exile`.
- Editor: Pulsar. Shell: PowerShell. All commands intended for interactive
  PowerShell execution must be supplied as single-line commands, including
  pipelines. Development edits are normally manual, with explanations.
- Luanti reference version: 5.18.1 (see committed GEOGRAPHY_REFERENCE).
  Game metadata requires Luanti 5.10+; minimum-version compatibility of
  experimental singlenode code is not independently established.
- Standard reference seed: decimal string `"0"`.
- Diagnostic world: **Voluntary Exile – Inactive Levelgen Test**.
  It runs the non-singlenode diagnostic branch of `exile_levelgen/init.lua`;
  live singlenode is separate. Use existing test worlds as intended by the
  developer and fresh disposable worlds for changed generation behavior.
- Windows log: `$env:APPDATA\Minetest\debug.txt`.
- GitHub is authoritative for committed code, not uncommitted local files.
  The assistant used read-only GitHub access to inspect the branch and
  relevant sources at the recorded commit; it did not access or modify the
  Windows checkout or run Luanti.
- Do not independently edit repositories, push commits, create pull
  requests, or publish software without explicit authorization.

### Latest source checkpoint

Steps 33.1–33.3 were reviewed and committed on December 28, 2026:

`a61d6842` — Implement and verify deterministic underground passage and chamber geometry

| File | Inserted lines |
|---|---:|
| bootstrap.lua | 24 |
| deep_chamber.lua | 45 |
| deep_chamber_probe.lua | 172 |
| deep_passage.lua | 123 |
| deep_passage_probe.lua | 221 |
| Total | 585 |

All five files are under `mods/exile_levelgen/adapter/`.

No deletions. The source diffs for both geometry modules, both diagnostic
modules and the bootstrap integration were reviewed against the intended
implementation. Runtime diagnostic tests passed. Both the working-tree
and staged whitespace checks passed, with a nonblocking line-ending
conversion warning for bootstrap.

All five source changes are now committed. The earlier working-tree
snapshot and protective patch instructions have been superseded by
this checkpoint.

Continuous capsule excavation, passage voxel connectivity, mapchunk
independence and live mapgen integration remain pending.

### Verification before resuming development

From the repository root, inspect the current state:

```powershell
git status --short --branch
git rev-parse HEAD
git log -5 --oneline
git diff --stat HEAD
git diff --check HEAD
```

Confirm that the source checkpoint is present in the current branch's
history:

```powershell
git merge-base --is-ancestor a61d6842 HEAD; $LASTEXITCODE
```

An exit code of zero confirms that the checkpoint is an ancestor of
the current commit or is the current commit itself.

The documentation commit may follow the source checkpoint, so HEAD
need not equal `a61d6842` exactly.

Inspect any subsequent changes rather than assuming that this dated
snapshot remains current. Resume at Step 33.4.1 unless later verified
development records establish a different continuation point.

Do not apply the patch to an already modified checkout. If restoring to a
clean checkout at the original baseline, first use `git apply --check`
against the patch, then apply only after confirming the target state.

## 2. Source architecture at the verified code baseline

All paths in this section are relative to the repository. Main module:
`mods/exile_levelgen/`. Imported source is under `upstream/`.
Read `UPSTREAM.md`, `GEOGRAPHY_REFERENCE.md` and
`licenses/README.md` there; do not overwrite inherited upstream files to
implement experimental features if an adapter will suffice.

| Path under exile_levelgen | Responsibility |
|---|---|
| init.lua | Select singlenode asynchronous live mapgen; otherwise run diagnostics. |
| adapter/generator.lua | Construct isolated Po Lu/Mineclonia generator, exact seed parsing, load components and Overworld preset; returns levelgen, preset, terrain, materials, env. |
| adapter/environment.lua | Lua execution environment, material-backed core shim, isolated table, namespace-prefixed IPC. |
| adapter/materials.lua / material_groups.lua | Stable-by-name internal registry, native-like material group definitions; IDs are not actual Luanti content IDs. |
| adapter/md5_acceleration.lua | Load imported MD5 with available bitwise library; preserve equivalent digests and original source. |
| adapter/bootstrap.lua | Inactive-world diagnostics; fixed seed zero; no live terrain insertion by the diagnostic modules. |
| adapter/mapgen.lua | Live engine mapgen callback, configured world seed, translated node placement, geological ore stage, lighting and liquids. |
| adapter/translation.lua | Cache native Exile content ID translations; fail on unknown or unregistered material rather than hiding an error. |
| adapter/deep_density.lua | Original seed-derived cavern/tunnel density function. |
| adapter/deep_transition.lua | Common upper/lower boundary blending for live generation and probe. |
| adapter/deep_sampler.lua | Globally aligned four-node trilinear interpolation grid. |
| adapter/deep_probe.lua / deep_volume_probe.lua / deep_sampler_probe.lua | Noise, volume and sampler tests. |
| adapter/deep_connectivity.lua | Generic six-face voxel connectivity analyzer. |
| adapter/deep_connectivity_test.lua / deep_connectivity_probe.lua | Fixture tests and expanded baseline across 72 volumes. |
| adapter/deep_network.lua | Deterministic junctions, canonical edges, local edge enumeration. |
| adapter/deep_network_profile.lua / deep_network_probe.lua / deep_network_seed_test.lua | Profiling, graph verification, enumeration and seed precision. |
| adapter/deep_passage.lua / deep_passage_probe.lua | **Local Step 33** deterministic cubic Bézier geometry and diagnostics. |
| adapter/deep_chamber.lua / deep_chamber_probe.lua | **Local Step 33** spherical chamber occupancy and diagnostics. |

### 2.1 Geography and coordinates

The generator uses the Mineclonia revision
`b3eea695b3abf7bd1b145d969c700af10b90c855`, Overworld,
large biomes false, `use_ffi=false`. World-selected seed is read from
`core.get_mapgen_setting("seed")` as an unsigned decimal string,
converted via `levelgen.stringtoull`, and round-tripped exactly.
Do not convert the full seed through `tonumber`.

Current coordinate transform for generated Overworld:

| Quantity | Generator/Minecraft frame | Luanti frame |
|---|---|---|
| X | x | x |
| Y | y | y−64 |
| Z | z | −z−1 |
| Base/upper preset nodes | −64 through 319 | −128 through 255 |
| Preset sea level | 63 | −1 |

Live terrain invocation:
`terrain:generate(minp.x, minp.y + 64, -maxp.z - 1, ...)`;
its index function writes z at `maxp.z - z`. Chunk size is 80^3;
the callback asserts this shape. Above Y=255 is air; below Y=-2048 is
granite foundation.

The mapgen translation maps, for example, stone to limestone, deepslate
and bedrock to granite, dirt to silt, grass-covered dirt to forest soil,
water to freshwater, and clay variants to Exile clay. Limestone at world
Y≥51 becomes coquina. Exile ore registrations are applied after
translation and limited to the overlap with Y=-128..255, via
`core.generate_ores`. The current callback resets param2 to 0, calculates
lighting and updates liquids.

**Important distinction:** the diagnostic's raw Mineclonia material/param2
fingerprint is not a proof that live translated/mirrored terrain has
identical per-voxel geography everywhere. Rotation/reflection, biome
sample origin, high/low boundary chunks, param2, and additional
seeds/regions require direct live verification. In particular check the
Z frame of the live biome-generation call relative to the reversed
terrain Z call before claiming full live correspondence. This is a review
item, not a demonstrated defect.

### 2.2 Original deep geography

The active experimental deep terrain occupies Y=-2048..-129 inclusive.
The raw density takes the minimum of

- cavern density: 0.28 − chamber noise;
- tunnel density: max(abs(tunnel_a), abs(tunnel_b)) − 0.07.

The separately named noise streams are
`exile_levelgen:deep_chamber_v1`,
`exile_levelgen:deep_tunnel_a_v1`, and
`exile_levelgen:deep_tunnel_b_v1`. Raw chamber noise uses first octave
-6 and amplitudes {1,1,0.5}; tunnel fields use -5 and {1,0.5}.
Negative density is air, nonnegative granite.

Boundary blending uses the lesser of two clamped weights:
upper = (−128 − y)/64, lower = (y+2048)/64, both clamped to [0,1];
blend density with solid density 1.0. Full natural-density intensity is
Y=-1984..-192 inclusive. The globally aligned sampler evaluates a four-node
lattice with trilinear interpolation rather than separate per-chunk
coordinate origins. The network covers Y=-1984..-193 inclusive, within
this full-strength region.

Do not confuse the current original cavern density's "chamber" noise
stream with the later spherical junction chamber geometry.

Six-face connectivity diagnostics use integer-centered voxel masks:
`analyze(void, nx, ny, nz)`. Mask index =
`z * nx * ny + y * nx + x + 1` for zero-based local coordinates.
Result fields: volume, void, components, largest, enclosed,
small_enclosed (≤64), boundary_components.

The baseline across 72 volumes showed natural connectivity varies
substantially; the deterministic network supplements natural caverns.
See the measured baseline in DEVELOPMENT_LOG.

### 2.3 Deterministic network (Step 32, committed)

```lua
local network = dofile(modpath .. "/adapter/deep_network.lua")(preset)
local j = network.junction(cx, cy, cz)
local edge = network.connection(ax, cy, az, bx, bz)
local edges = network.connections(cx, cy, cz)
```

- `cell_size=128`, `min_y=-1984`, `layers=14`,
  `max_y=-193`, `cy=0..13`.
- Cell minima: (cx×128, −1984+cy×128, cz×128). Junction coordinates
  are cell origin + [32,96] per axis, radius 6–10.
- Junction record: `id,cx,cy,cz,x,y,z,radius`; ID is
  comma-separated integer cell coordinates.
- RNG namespace `exile_levelgen:deep_network_v1`; positional factory
  and stable names `junction:<id>`, `group:<id>`, and
  `bridge:<axis>:<id>`.
- `connection` accepts face-adjacent horizontal cells in the same
  layer. Returns nil for omitted edges, otherwise `{id,a,b}` with
  lexicographically canonical coordinate endpoints (sort X then Z), ID
  `a.id .. "|" .. b.id`.
- 2×2 groups: keep either three internal edges or all four (35%
  threshold); exactly one edge across each inter-group boundary.
- Enumerate four local horizontal neighbors with no shared mutable
  random sequence. Handle negative coordinates via floor division and
  modulo as in the source.
- Sampled 8×8 grid per layer: 896 junctions, 1,085 edges, 224 groups,
  77 internal group loops, 336 bridges. All 14 sampled layers connected
  individually; no vertical graph paths yet.

### 2.4 Step 33 passage and chamber geometry (local only)

In addition to Step 32's bootstrap calls, the local bootstrap appends:

```lua
-- Verify deterministic underground passage geometry.

local passage_geometry = dofile(
    modpath .. "/adapter/deep_passage.lua"
)(preset, network)

dofile(
    modpath .. "/adapter/deep_passage_probe.lua"
)(network, passage_geometry)

-- Verify underground junction chamber geometry.

local chamber_geometry = dofile(
    modpath .. "/adapter/deep_chamber.lua"
)

dofile(
    modpath .. "/adapter/deep_chamber_probe.lua"
)(
    network,
    chamber_geometry,
    analyze_connectivity
)
```

`passage_geometry.passage(edge)` returns
`{id,a,b,c1,c2,radius}`. Separate named positional RNG factory
`exile_levelgen:deep_passage_v1`, keyed `passage:<edge.id>`.
Radius 3–5. Control points displaced by up to 20 nodes per axis,
around one-third and two-thirds linear progress, clamped to the
two adjacent cells' bounds minus the radius. Endpoints are sufficiently
inset by the network junction placement. `evaluate(curve,t)` evaluates
the standard cubic Bézier polynomial over 0≤t≤1.

`chamber_geometry.chamber(junction)` returns compact shape
`{id,x,y,z,radius,radius_squared,min,max}`. Bounds are inclusive integer
ceil(center−radius) through floor(center+radius).
`chamber_geometry.contains(shape,x,y,z)` tests squared distance ≤ r².
No extra random state; a junction chamber's radius 6–10 exceeds all passage
radii 3–5. Potential continuous overlap is not yet a voxel-level test of
the complete passage/chamber union.

## 3. Regression evidence and how to repeat it

| Subsystem | Seed-zero SHA-1 reference | Verified scope |
|---|---|---|
| Raw isolated Overworld | `60df8743ae45787eb7e7ef846520b526de29e672` | Ordered material names and param2 in reference 80³ volume; independently matches native Mineclonia. |
| Underground network | `799343d1dcb427182f8ccb7b354677be659faef5` | 14 sampled connected horizontal layers; canonical graph and junction properties. |
| Step 33 passage geometry | `3495d0ddf8d7b6821fb26fb0bcf256a5756af080` | 1,085 curves, repeated/reversed requests, sampled/convex-hull containment, two independent sessions. |
| Step 33 chamber geometry | `ac76b69df47ae615e5ce314412ec63251c330140` | Five representative lattice spheres face-connected; 896 translated chamber bounds. |

Run the inactive diagnostic world, let startup complete, exit, and extract
recent entries. The following is PowerShell, one command per line:

```powershell
Select-String -Path "$env:APPDATA\Minetest\debug.txt" -Pattern "Geographical fingerprint:|\[exile_deep_network\] Fingerprint=|\[exile_deep_passage\]|\[exile_deep_chamber\]" | Select-Object -Last 12
```

Confirm timestamps correspond to the new session; old logs can otherwise
give misleading results. Use more lines if the log format changes.

Expected passage summary: 1,085 passages and curved passages, 35,805
samples, lengths 147,975.78 / 145,099.23 m, ratio 1.019825, maximum
parameter-relative deviation 21.6268 m. Two sessions reproduced these
and the hash (129.30 / 116.11 ms; timing may vary).

Expected chamber summary: 896 chambers, 2,196,698 included voxels
summed over translated individual chamber shapes. At radii 6,7,8,9,10,
voxel counts 925,1419,2109,3071,4169 and one 6-connected component each.
First observed elapsed 14.17 ms; an independent chamber run can reconfirm
its hash. All these results were user-reported runtime log output, not
new tests performed by the assistant.

Do not change reference fingerprints silently. If a deliberate versioned
change alters a reference, document why, what changed and which other
invariants remain. Keep requested configuration and local logs private.

## 4. Resume at Step 33.4.1 — capsule excavation design

Continue the existing Step 33 effort; no implementation of curve
excavation was performed at the snapshot. Prefer Medium temporarily for
this design/review (the higher-level architecture is already set), and
return to Instant after reviewing the algorithm and test contract.

### Design requirements

1. Approximate each cubic Bézier with a deterministic sequence of short,
   connected line segments. Choose and justify a bounded geometric
   approximation error; the existing 32-subdivision measurement is a
   diagnostic, **not** an excavation guarantee. Adaptive de Casteljau
   subdivision with a proven flatness criterion or a conservative fixed
   subdivision rule are candidates, not established choices.
2. Treat each segment as a capsule: voxel center included if squared
   distance to its closest point on the finite segment is ≤ radius².
   Consider clamped projection, zero-length segments, integer-inclusive
   AABBs, numerical precision and endpoint inclusion.
3. Keep results independent of mapchunk processing order, clipping and
   iteration order. Use canonical global geometry and local chunk bounds;
   never re-segment differently for each chunk. Enumerate the relevant
   cells/edges, including crossing edges whose junctions or endpoints
   lie outside the target mapchunk; deduplicate canonical edge IDs.
   Negative coordinates and boundary cells matter.
4. Use the existing chamber occupancy and additive union of natural void,
   chamber void and passage void. Do not fill naturally excavated air or
   mutate the raw Overworld generator; restrict excavation to its
   intended depth region and preserve the existing transition boundaries.
5. Verify face-connected standalone passage volumes and a passage-to-
   chamber union, not merely geometrical overlap. Include extreme radii,
   horizontal/vertical tilt, boundary offsets, and endpoint cases. A
   finite graph path is not an assurance that players can walk it safely.
6. Test identical voxel occupancy when evaluating a region as one volume
   versus arbitrary adjacent chunks (including negative coordinates and
   changed processing order). Verify stitching of actual live mapchunks.
7. Measure computational cost and allocations in generation. Retain
   pure-function geometry and bounds; evaluate only intersecting shapes
   and only candidate voxels. Avoid rerunning the entire diagnostic
   suite on each live chunk.

### Development order

- 33.4: capsule algorithm design and pure rasterization module.
- 33.5: verify voxel connectivity and chamber overlap.
- 33.6: verify boundary independence in multiple partitions/orders.
- 33.7: profile and integrate cautiously with disposable live singlenode
  worlds, compare against preserved Overworld & natural cavern behavior.
- 33.8: complete source review, record test evidence and preserve the code.
  Use incremental commits if warranted; do not treat the step numbers as
  rigid requirements if a safer sequence emerges.

After the minimum viable underground experience, reprioritize Exile
spawn/ecology/resource survival work. Vertical connections, full Undercity
and other deeper structures may follow the first survival alpha.

## 5. Outstanding issues that a new conversation must not forget

- The geometry modules are not connected to live `mapgen.lua`; the
  playable world still has natural extended caverns, not the Step 33
  chamber/passage network.
- Only horizontal network connectivity is verified. Vertical
  connectivity, connections to ordinary caves and the surface, safe
  routes, slope/step clearance and world-scale playability are not proven.
- Native `spawnex` relies on engine spawn-level/biome APIs. Native
  Exile mapgen/decorations, salt vs fresh water, soils, vegetation/
  animals, climate/health, and resource progression need an explicit
  singlenode compatibility audit and ordinary-player tests.
- Rings/Mt Meru and volcano mapgen scripts are disabled in singlenode.
  Later integrate intentionally, not by removing guards blindly.
- The current deep extent is experimental; it does not implement the
  entire original Exile underground/deep underground/mantle or Undercity.
- Check live geographical correspondence at chunk boundaries, reversed Z,
  altitudes, multiple seeds and biomes, independently of the raw
  generator reference.
- Current verbosity and inactive startup probes are development aids.
  Later separate/appropriately gate performance-heavy diagnostics and
  record changed policy. Do not remove baseline tests silently.
- Broad license compatibility/release verification and world revision
  compatibility remain open. Do not overwrite established saves.
- Keep default native gameplay path intact, and test it after changes.

## 6. Restart prompt and update policy

A new conversation within the Voxel World Development Project can begin:

> We are continuing Voluntary Exile. Read docs/DEVELOPMENT_STATE.md,
> docs/DEVELOPMENT_LOG.md and docs/ROADMAP.md from the experimental
> branch or my supplied copies. Check the current Git status and committed
> baseline against those records. Steps 33.1–33.3 passed their diagnostic
> tests and were committed as `a61d6842` on December 28, 2026.
> Resume at Step 33.4.1 after verifying the source checkpoint.
> Guide me through incremental implementation and tests; provide
> single-line PowerShell commands.

If the GitHub repository has no `docs/` yet, attach these three draft
documents in the new conversation. If the Step 33 source exists only
locally, supply a short Git status and the relevant diffs on request.
Do not ask the developer to recreate verified work simply because the
conversational context changed.

Future update routine: append a dated development log entry at each
significant tested checkpoint, update this state with exact commit/dirty
files, fingerprints and next action, and revise the roadmap only when
priorities change. Where a claim depends on a missing earlier conversation,
label it as such or verify against committed code and runtime evidence.
