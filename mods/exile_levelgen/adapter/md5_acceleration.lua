-- Voluntary Exile accelerated MD5 initialization.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(modpath, env)
    local environment =
        dofile(modpath .. "/adapter/environment.lua")

    local bitlib = assert(env.bit,
        "Bitwise arithmetic library unavailable")

    local md5_env = setmetatable({
        require = function(name)
            if name == "bit" then
                return bitlib
            end

            error("Unsupported MD5 module: " .. name)
        end,
    }, {
        __index = env,
    })

    return environment.load(
        modpath
        .. "/upstream/mods/MAPGEN/mcl_levelgen/md5.lua",
        md5_env
    )
end
