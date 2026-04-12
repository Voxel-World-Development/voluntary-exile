-- .luacheckrc for 'exile_game'

return {
    unused_args = false,

    -- Read only, writing to them generates a warning
    read_globals = {
        -- for all game as in main .luacheckrc"
        "core", "minetest",
        "dump", "dump2", "table",
        "vector", "nodeupdate",
        "VoxelManip", "VoxelArea",
        "PseudoRandom", "ItemStack",
        "intllib", "string.split",

        -- dependencies in mod.conf
        "sfinv", "wielded_light",

        -- mandatory, runtime dependencies
        "ncrafting", "HEALTH", "climate", "player_api",

        -- optional runtime dependencies
        "creative",

        -- debugging dependencies
        "crafting"
    },

    globals = {
        "EXILE", "zone", "stats",
        "storage", "triggers",

        -- compatibility
        "minimal",

        -- debugging dependencies
        "__DEBUG__"
    },

    exclude_files = {".luacheckrc"}
}
