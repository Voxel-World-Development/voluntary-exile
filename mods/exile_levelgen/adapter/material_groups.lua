-- Voluntary Exile geographical material classifications.
-- Derived from Mineclonia node definitions.
-- Upstream revision:
-- b3eea695b3abf7bd1b145d969c700af10b90c855
-- SPDX-License-Identifier: GPL-3.0-or-later

local nodes = {}

local function register(name, groups)
    assert(not nodes[name], "Duplicate material: " .. name)
    nodes[name] = {
        groups = groups,
    }
end

-- Natural stone and ore host materials.

for _, name in ipairs({
    "stone",
    "granite",
    "andesite",
    "diorite",
}) do
    register("mcl_core:" .. name, {
        overworld_carvable = 1,
        stone_ore_target = 1,
    })
end

for _, name in ipairs({
    "deepslate",
    "tuff",
}) do
    register("mcl_deepslate:" .. name, {
        overworld_carvable = 1,
        deepslate_ore_target = 1,
    })
end

-- Mud and mangrove materials.

register("mcl_mud:mud", {
    overworld_carvable = 1,
})

register("mcl_mangrove:mangrove_mud_roots", {
    overworld_carvable = 1,
})

-- Soils.

register("mcl_core:dirt", { dirt = 1 })
register("mcl_core:dirt_with_grass", { dirt = 2 })
register("mcl_core:mycelium", { dirt = 2 })
register("mcl_core:podzol", { dirt = 2 })
register("mcl_core:coarse_dirt", { dirt = 3 })

register("mcl_lush_caves:moss", { dirt = 1 })
register("mcl_lush_caves:rooted_dirt", { dirt = 1 })
register("mcl_pale_oak:pale_moss", { dirt = 1 })

-- Snow-covered soils.

register("mcl_core:dirt_with_grass_snow", { dirt = 2 })
register("mcl_core:mycelium_snow", { dirt = 2 })
register("mcl_core:podzol_snow", { dirt = 2 })

-- Sands.

register("mcl_core:sand", { sand = 1 })
register("mcl_core:redsand", { sand = 1 })

-- Terracotta.

register("mcl_colorblocks:hardened_clay", {
    hardened_clay = 1,
})

local colors = {
    "white",
    "silver",
    "grey",
    "black",
    "purple",
    "blue",
    "light_blue",
    "cyan",
    "green",
    "lime",
    "yellow",
    "brown",
    "orange",
    "red",
    "magenta",
    "pink",
}

for _, color in ipairs(colors) do
    register("mcl_colorblocks:hardened_clay_" .. color, {
        hardened_clay = 1,
    })
end

-- Snow layers.

register("mcl_core:snow", { snow_layer = 1 })

for i = 2, 8 do
    register("mcl_core:snow_" .. i, {
        snow_layer = 1,
    })
end

return nodes
