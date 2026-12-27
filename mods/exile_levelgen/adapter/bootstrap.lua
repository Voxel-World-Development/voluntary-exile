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
