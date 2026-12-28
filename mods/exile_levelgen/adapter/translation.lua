-- Experimental geographical material translation.
-- SPDX-License-Identifier: GPL-3.0-or-later

local mapping = {
    ["air"] = "air",

    -- Geological materials
    ["mcl_core:stone"] = "nodes_nature:limestone",
    ["mcl_core:granite"] = "nodes_nature:granite",
    ["mcl_core:andesite"] = "nodes_nature:granite",
    ["mcl_core:diorite"] = "nodes_nature:granite",
    ["mcl_core:bedrock"] = "nodes_nature:granite",
    ["mcl_deepslate:deepslate"] = "nodes_nature:granite",
    ["mcl_deepslate:tuff"] = "nodes_nature:granite",
    ["mcl_amethyst:calcite"] = "nodes_nature:limestone",

    -- Soil and sediment
    ["mcl_core:dirt"] = "nodes_nature:silt",
    ["mcl_core:dirt_with_grass"] = "nodes_nature:forest_soil",
    ["mcl_core:coarse_dirt"] = "nodes_nature:gravel",
    ["mcl_core:podzol"] = "nodes_nature:forest_soil",
    ["mcl_core:mycelium"] = "nodes_nature:forest_soil",
    ["mcl_core:gravel"] = "nodes_nature:gravel",
    ["mcl_sus_nodes:gravel"] = "nodes_nature:gravel",
    ["mcl_core:sand"] = "nodes_nature:sand",
    ["mcl_core:redsand"] = "nodes_nature:sand",
    ["mcl_core:sandstone"] = "nodes_nature:sandstone",
    ["mcl_core:redsandstone"] = "nodes_nature:sandstone",
    ["mcl_mud:mud"] = "nodes_nature:silt_wet",

    -- Liquid and frozen materials
    ["mcl_core:water_source"] = "nodes_nature:freshwater_source",
    ["mcl_core:lava_source"] = "nodes_nature:lava_source",
    ["mcl_core:ice"] = "nodes_nature:ice",
    ["mcl_core:packed_ice"] = "nodes_nature:ice",
    ["mcl_core:snowblock"] = "nodes_nature:snow_block",
    ["mcl_powder_snow:powder_snow"] = "nodes_nature:snow_block",

    -- Provisional ore host materials
    ["mcl_core:stone_with_iron"] = "nodes_nature:limestone",
    ["mcl_copper:stone_with_copper"] = "nodes_nature:limestone",
    ["mcl_deepslate:deepslate_with_iron"] = "nodes_nature:granite",
    ["mcl_deepslate:deepslate_with_copper"] = "nodes_nature:granite",
    ["mcl_copper:block_raw"] = "nodes_nature:granite",
    ["mcl_raw_ores:raw_iron_block"] = "nodes_nature:granite",
}

return function(materials)
    local cache = {}

    return function(cid)
        if cache[cid] ~= nil then
            return cache[cid]
        end

        local name = materials.get_name_from_content_id(cid)
        local target = mapping[name]

        if not target and name then
            if name:match("^mcl_colorblocks:hardened_clay") then
                target = "nodes_nature:clay"
            end
        end

        assert(target,
            "Unmapped geographical material: " .. tostring(name))

        assert(core.registered_nodes[target],
            "Unregistered Exile material: " .. target)

        cache[cid] = core.get_content_id(target)

        return cache[cid]
    end
end
