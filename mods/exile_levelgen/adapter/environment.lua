-- Isolated execution environment for the geographical generator.

local environment = {}

function environment.load(path, env)
    local chunk, err = loadfile(path)

    assert(chunk, err)

    setfenv(chunk, env)

    return chunk()
end

function environment.create(materials)
    local env = {}

    setmetatable(env, {
        __index = _G,
    })

    env._G = env

    env.core = {
        CONTENT_AIR = materials.get_content_id("air"),
        get_content_id = materials.get_content_id,
        get_name_from_content_id = materials.get_name_from_content_id,
        registered_nodes = dofile(
            core.get_modpath("exile_levelgen")
            .. "/adapter/material_groups.lua"
        ),
        save_gen_notify = function()
            error("Mapgen notifications are not supported in this test")
        end,

        ipc_get = function(key)
            return core.ipc_get("exile_levelgen:" .. key)
        end,

        ipc_set = function(key, value)
            return core.ipc_set("exile_levelgen:" .. key, value)
        end,
    }

    env.minetest = env.core

    env.table = {}

    for key, value in pairs(table) do
        env.table[key] = value
    end

    env.dofile = function(path)
        return environment.load(path, env)
    end

    return env
end

return environment
