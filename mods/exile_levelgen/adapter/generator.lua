-- Voluntary Exile reusable geographical generator.
-- Experimental integration of Mineclonia's mcl_levelgen.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(modpath, seed_text)
    local prefix =
        modpath .. "/upstream/mods/MAPGEN/mcl_levelgen"

    local materials =
        dofile(modpath .. "/adapter/materials.lua")

    local environment =
        dofile(modpath .. "/adapter/environment.lua")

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

    levelgen.md5 = dofile(
        modpath .. "/adapter/md5_acceleration.lua"
    )(modpath, env)

    levelgen.sha = env.dofile(prefix .. "/sha2.lua")

    env.dofile(
        modpath .. "/upstream/mods/CORE/mcl_util/table.lua"
    )

    local components = {
        "util",
        "random",
        "noise",
        "density_funcs",
        "biomes",
        "presets",
        "biomegen",
        "terrain",
        "aquifer",
        "surface_system",
        "surface_presets",
        "carvers",
        "schematics",
        "scripting",
        "features",
        "structures",
    }

    for _, name in ipairs(components) do
        env.dofile(prefix .. "/" .. name .. ".lua")
    end

    levelgen.assign_biome_ids({})

    assert(type(seed_text) == "string")
    assert(seed_text:match("^%d+$"), "Invalid world seed")

    local seed = levelgen.ull(0, 0)

    assert(
        levelgen.stringtoull(seed, seed_text),
        "Unable to parse world seed: " .. seed_text
    )

    local parsed_seed = levelgen.tostringull(seed)

    if parsed_seed == "" then
        parsed_seed = "0"
    end

    assert(parsed_seed == seed_text, "Seed precision mismatch")

    core.log("action",
        "[exile_levelgen] Geographical seed: " .. parsed_seed)

    local preset =
        levelgen.make_overworld_preset(seed, false)

    local terrain =
        levelgen.make_terrain_generator(preset, 80, 80)

    assert(terrain)

    core.log("action",
        "[exile_levelgen] Overworld terrain generator initialized")

    return levelgen, preset, terrain, materials, env
end
