-- Voluntary Exile geographical generator.
-- Experimental development implementation.

local modpath = core.get_modpath("exile_levelgen")

local mapgen = core.get_mapgen_setting("mg_name")

if mapgen == "singlenode" then
    core.register_mapgen_script(
        modpath .. "/adapter/mapgen.lua"
    )

    core.log("action",
        "[exile_levelgen] Asynchronous mapgen registered")
else
    dofile(modpath .. "/adapter/bootstrap.lua")
end
