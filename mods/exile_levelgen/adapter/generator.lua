-- Voluntary Exile reusable geographical generator.
-- Experimental integration of Mineclonia's mcl_levelgen.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(modpath)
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

    levelgen.md5 = env.dofile(prefix .. "/md5.lua")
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

    local seed = levelgen.ull(0, 0)
    local preset =
        levelgen.make_overworld_preset(seed, false)

    local terrain =
        levelgen.make_terrain_generator(preset, 80, 80)

    assert(terrain)

    core.log("action",
        "[exile_levelgen] Overworld terrain generator initialized")

    return levelgen, preset, terrain, materials, env
end
