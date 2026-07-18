dofile(core.get_modpath("spears").."/defaults.lua")

local input = io.open(core.get_modpath("spears").."/spears.conf", "r")
if input then
    dofile(core.get_modpath("spears").."/spears.conf")
    input:close()
    input = nil
end

dofile(core.get_modpath("spears").."/functions.lua")

dofile(core.get_modpath("spears").."/tools.lua")

if core.settings:get_bool("log_mods") then
    core.log("action", "[MOD] Spears loaded")
end
