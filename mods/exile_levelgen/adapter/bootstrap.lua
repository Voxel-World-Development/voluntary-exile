-- Voluntary Exile geographical generator bootstrap.
-- Experimental integration of Mineclonia's mcl_levelgen.

local modpath = core.get_modpath("exile_levelgen")
local prefix = modpath .. "/upstream/mods/MAPGEN/mcl_levelgen"

mcl_levelgen = {
    prefix = prefix,
    use_ffi = false,
    use_large_biomes = false,
    custom_liquids_enabled = false,
    lighting_disabled = false,
}

mcl_levelgen.report_consing = function()
end

mcl_levelgen.md5 = dofile(prefix .. "/md5.lua")
mcl_levelgen.sha = dofile(prefix .. "/sha2.lua")

dofile(modpath .. "/upstream/mods/CORE/mcl_util/table.lua")

dofile(prefix .. "/util.lua")
dofile(prefix .. "/random.lua")
dofile(prefix .. "/noise.lua")
dofile(prefix .. "/density_funcs.lua")
dofile(prefix .. "/biomes.lua")
dofile(prefix .. "/presets.lua")

core.log("action", "[exile_levelgen] Geographical bootstrap loaded")

dofile(prefix .. "/biomegen.lua")

mcl_levelgen.assign_biome_ids({})

local seed = mcl_levelgen.ull(0, 0)
local preset = mcl_levelgen.make_overworld_preset(seed, false)

core.log("action", "[exile_levelgen] Overworld preset initialized")
core.log("action", "[exile_levelgen] Minimum Y: " .. preset.min_y)
core.log("action", "[exile_levelgen] Height: " .. preset.height)
core.log("action", "[exile_levelgen] Sea level: " .. preset.sea_level)
