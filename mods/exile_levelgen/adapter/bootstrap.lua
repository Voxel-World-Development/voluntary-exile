-- Voluntary Exile geographical diagnostic experiments.

local modpath = core.get_modpath("exile_levelgen")

local create_generator =
    dofile(modpath .. "/adapter/generator.lua")

local levelgen, preset, terrain, materials, env =
    create_generator(modpath, "0")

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

local create_sampler =
    dofile(modpath .. "/adapter/deep_sampler.lua")

dofile(modpath .. "/adapter/deep_sampler_probe.lua")(
    deep_density,
    create_sampler
)

-- Verify underground connectivity analysis.

local analyze_connectivity =
    dofile(modpath .. "/adapter/deep_connectivity.lua")

dofile(modpath .. "/adapter/deep_connectivity_test.lua")(
    analyze_connectivity
)

-- Measure existing extended underground connectivity.

dofile(modpath .. "/adapter/deep_connectivity_probe.lua")(
    deep_density,
    create_sampler,
    analyze_connectivity,
    preset.min_y - 64
)

-- Verify accelerated MD5 implementation.

local original_md5 = env.dofile(
    modpath .. "/upstream/mods/MAPGEN/mcl_levelgen/md5.lua"
)

local accelerated_md5 = dofile(
    modpath .. "/adapter/md5_acceleration.lua"
)(modpath, env)

assert(accelerated_md5.sumhexa("") ==
    "d41d8cd98f00b204e9800998ecf8427e")

assert(accelerated_md5.sumhexa("abc") ==
    "900150983cd24fb0d6963f7d28e17f72")

local tested = 0
local input = ""

for length = 0, 130 do
    assert(
        original_md5.sum(input) ==
        accelerated_md5.sum(input),
        "MD5 disagreement at length " .. length
    )

    tested = tested + 1

    input = input .. string.char(
        (length * 73 + 19) % 256
    )
end

core.log("action", string.format(
    "[exile_md5] Verified %d identical binary digests",
    tested
))

local network = dofile(
    modpath .. "/adapter/deep_network.lua"
)(preset)

dofile(
    modpath .. "/adapter/deep_network_profile.lua"
)(preset, network)

dofile(
    modpath .. "/adapter/deep_network_probe.lua"
)(network)

-- Verify network enumeration and world seed precision.

dofile(
    modpath .. "/adapter/deep_network_seed_test.lua"
)(
    levelgen,
    preset,
    dofile(modpath .. "/adapter/deep_network.lua")
)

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
