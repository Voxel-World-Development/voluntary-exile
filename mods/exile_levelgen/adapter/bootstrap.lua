-- Voluntary Exile geographical generator bootstrap.
-- Experimental integration of Mineclonia's mcl_levelgen.

local modpath = core.get_modpath("exile_levelgen")
local prefix = modpath .. "/upstream/mods/MAPGEN/mcl_levelgen"

local materials = dofile(modpath .. "/adapter/materials.lua")
local environment = dofile(modpath .. "/adapter/environment.lua")
local env = environment.create(materials)

local levelgen = {
    prefix = prefix,
    use_ffi = false,
    use_large_biomes = false,
    custom_liquids_enabled = false,
    lighting_disabled = false,
}

env.mcl_levelgen = levelgen

levelgen.report_consing = function()
end

levelgen.md5 = env.dofile(prefix .. "/md5.lua")
levelgen.sha = env.dofile(prefix .. "/sha2.lua")

env.dofile(modpath .. "/upstream/mods/CORE/mcl_util/table.lua")

env.dofile(prefix .. "/util.lua")
env.dofile(prefix .. "/random.lua")
env.dofile(prefix .. "/noise.lua")
env.dofile(prefix .. "/density_funcs.lua")
env.dofile(prefix .. "/biomes.lua")
env.dofile(prefix .. "/presets.lua")
env.dofile(prefix .. "/biomegen.lua")
env.dofile(prefix .. "/terrain.lua")
env.dofile(prefix .. "/aquifer.lua")
env.dofile(prefix .. "/surface_system.lua")
env.dofile(prefix .. "/surface_presets.lua")
env.dofile(prefix .. "/carvers.lua")
env.dofile(prefix .. "/schematics.lua")
env.dofile(prefix .. "/scripting.lua")
env.dofile(prefix .. "/features.lua")
env.dofile(prefix .. "/structures.lua")

core.log("action", "[exile_levelgen] Terrain components loaded")
core.log("action", "[exile_levelgen] Isolated geographical bootstrap loaded")

levelgen.assign_biome_ids({})

local seed = levelgen.ull(0, 0)
local preset = levelgen.make_overworld_preset(seed, false)

core.log("action", "[exile_levelgen] Isolated Overworld preset initialized")
core.log("action", "[exile_levelgen] Minimum Y: " .. preset.min_y)
core.log("action", "[exile_levelgen] Height: " .. preset.height)
core.log("action", "[exile_levelgen] Sea level: " .. preset.sea_level)

local terrain = levelgen.make_terrain_generator(preset, 80, 80)

assert(terrain)

core.log("action", "[exile_levelgen] Overworld terrain generator initialized")

local samples = {
    {0, 0},
    {100, 100},
    {-100, -100},
    {1000, 1000},
    {-1000, -1000},
    {10000, 10000},
    {-10000, -10000},
}

for _, pos in ipairs(samples) do
    local x = pos[1]
    local z = pos[2]

    local height = terrain:get_one_height(x, z)

    assert(height >= preset.min_y)
    assert(height <= preset.min_y + preset.height)

    core.log("action", string.format(
        "[exile_levelgen] Sample: MC (%d, %d, %d); Luanti (%d, %d, %d)",
        x, height, z,
        x, height - 64, -z - 1
    ))
end

core.log("action", "[exile_levelgen] Geographical height sampling completed")

for _, pos in ipairs(samples) do
    local x = pos[1]
    local z = pos[2]

    local column = terrain:get_one_column(x, z, {})
    local counts = {}

    assert(#column == preset.height)

    core.log("action", string.format(
        "[exile_levelgen] Column: MC X=%d Z=%d",
        x, z
    ))

    local previous_name
    local range_start

    for i = 1, preset.height do
        local cid, param2 = levelgen.decode_node(column[i])
        local name = materials.get_name_from_content_id(cid)

        assert(name, "Unknown material ID: " .. tostring(cid))

        local y = preset.min_y + i - 1

        counts[name] = (counts[name] or 0) + 1

        if name ~= previous_name then
            if previous_name then
                core.log("action", string.format(
                    "[exile_levelgen] Y %d to %d: %s",
                    range_start, y - 1, previous_name
                ))
            end

            previous_name = name
            range_start = y
        end
    end

    core.log("action", string.format(
        "[exile_levelgen] Y %d to %d: %s",
        range_start,
        preset.min_y + preset.height - 1,
        previous_name
    ))

    local names = {}

    for name in pairs(counts) do
        table.insert(names, name)
    end

    table.sort(names)

    for _, name in ipairs(names) do
        core.log("action", string.format(
            "[exile_levelgen] Material total: %s = %d",
            name, counts[name]
        ))
    end
end

core.log("action", "[exile_levelgen] Vertical column sampling completed")

assert(type(levelgen.generate_biomes) == "function")
assert(type(levelgen.generate_biomes_at_block) == "function")

local biomes = {}

levelgen.generate_biomes_at_block(
    preset,
    biomes,
    -2,
    preset.min_y / 16,
    -3,
    5,
    preset.height / 16
)

local biome_counts = {}
local biome_total = 0

for _, name in pairs(biomes) do
    biome_counts[name] = (biome_counts[name] or 0) + 1
    biome_total = biome_total + 1
end

assert(biome_total == 22 * 98 * 22)

local biome_names = {}

for name in pairs(biome_counts) do
    table.insert(biome_names, name)
end

table.sort(biome_names)

for _, name in ipairs(biome_names) do
    core.log("action", string.format(
        "[exile_levelgen] Biome: %s = %d",
        name, biome_counts[name]
    ))
end

core.log("action", string.format(
    "[exile_levelgen] Biome samples: %d",
    biome_total
))

local material_group_count = 0

for name, def in pairs(env.core.registered_nodes) do
    assert(type(name) == "string")
    assert(type(def.groups) == "table")
    material_group_count = material_group_count + 1
end

assert(material_group_count == 46)

core.log("action", string.format(
    "[exile_levelgen] Material group definitions: %d",
    material_group_count
))

assert(type(levelgen.load_carvers) == "function")

local carver_start = core.get_us_time()

levelgen.load_carvers()

local carver_elapsed =
    (core.get_us_time() - carver_start) / 1000

core.log("action", string.format(
    "[exile_levelgen] Carvers initialized in %.2f ms",
    carver_elapsed
))

-- Experimental in-memory terrain generation.
-- Minecraft coordinates, seed zero.

local size = 80
local volume = size * size * size

local cids = {}
local param2s = {}
local structuremask = {}

local function volume_index(x, y, z)
    return z * size * size + y * size + x + 1
end

local generation_start = core.get_us_time()

local generated = terrain:generate(
    -32,
    0,
    -32,
    cids,
    param2s,
    structuremask,
    volume_index,
    biomes
)

assert(generated, "Terrain generation unsuccessful")

local generation_elapsed =
    (core.get_us_time() - generation_start) / 1000

core.log("action", string.format(
    "[exile_levelgen] Terrain generated in %.2f ms",
    generation_elapsed
))

local generated_counts = {}

for i = 1, volume do
    local cid = cids[i]

    assert(cid ~= nil, "Missing material at index " .. i)

    local name = materials.get_name_from_content_id(cid)

    assert(name, "Unknown geographical material")

    generated_counts[name] =
        (generated_counts[name] or 0) + 1
end

local generated_names = {}

for name in pairs(generated_counts) do
    table.insert(generated_names, name)
end

table.sort(generated_names)

for _, name in ipairs(generated_names) do
    core.log("action", string.format(
        "[exile_levelgen] Generated material: %s = %d",
        name,
        generated_counts[name]
    ))
end

core.log("action", string.format(
    "[exile_levelgen] Generated volume: %d blocks",
    volume
))

-- Calculate a deterministic geographical fingerprint.
-- Use material names rather than temporary content IDs.

local fingerprint_parts = {}

for i = 1, volume do
    local name =
        materials.get_name_from_content_id(cids[i])

    local param2 = param2s[i] or 0

    fingerprint_parts[i] =
        name .. ":" .. param2 .. "\n"
end

local fingerprint = core.sha1(
    table.concat(fingerprint_parts)
)

core.log("action",
    "[exile_levelgen] Geographical fingerprint: "
    .. fingerprint
)

-- Experimental investigation of deeper terrain mathematics.

dofile(modpath .. "/adapter/deep_probe.lua")(preset)

-- Experimental original deep terrain mathematics.

local deep_density = dofile(
    modpath .. "/adapter/deep_density.lua"
)(levelgen, preset)

dofile(
    modpath .. "/adapter/deep_volume_probe.lua"
)(deep_density)
