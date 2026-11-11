-- Crafting Mod - semi-realistic crafting in minetest
-- Copyright (C) 2018 rubenwardy <rw@rubenwardy.com>
--
-- This library is free software; you can redistribute it and/or
-- modify it under the terms of the GNU Lesser General Public
-- License as published by the Free Software Foundation; either
-- version 2.1 of the License, or (at your option) any later version.
--
-- This library is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
-- Lesser General Public License for more details.
--
-- You should have received a copy of the GNU Lesser General Public
-- License along with this library; if not, write to the Free Software
-- Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA

-- placeholder icon for crafting gui
core.register_craftitem("crafting:placeholder",{
                            inventory_image = "crafting_placeholder.png"
})

crafting = {
    default_tool = 'tech:hand',
    tab_labels = {},
    -- only last inventory item from group is stored.
    sort_order_by_player = {},
    -- hash of recipe id to display order in sorted array
    icon_item_name = {},
    -- hash of node identifiers to display the crafting type in the interface
}

-- dirty temp thing to indicates exile_meals that I am on the fork code
-- crafting.on_fork = true

local S = core.get_translator("crafting")
local FS = function(...)
    return core.formspec_escape(S(...))
end

-- simple crafting, purely with bare hands
core.register_tool("crafting:bare_hands",
        {
        description = S("Bare Hands"),
        inventory_image = "tech_bare_hands.png",
        exile_crafting = {
            craft_types  = {'hand', 'hand_tools', 'hand_pottery',
                             'hand_mixing', 'weaving_frame', 'threshing_spot'},
            craft_level  = 0,
            },
        groups = {not_in_creative_inventory = 1}
        })

crafting.default_tool = "crafting:bare_hands"

--fake node: basic flat surface
core.register_node(
    "crafting:flat_surface", {
        description = FS("Flat, clear Surface"),
        inventory_image = "crafting_flat_clear_surface.png",
        exile_crafting = {
            craft_types  = {'hand','hand_tools','hand_pottery',
                            'hand_mixing', 'weaving_frame','threshing_spot'},
            craft_level  = 1,
        },
        on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
            return crafting.crafting_item_on_rightclick(pos,node,clicker,
                                                       itemstack,pointed_thing)
            end
        })

-- list of possible tools per station's name
-- TODO: right now stations and tools are mixed up, so some nodes are both
local stations = {
    -- no surface
    [""] = {"hand"},
    -- flat empty surface
    ["crafting:flat_surface"] = {"hand"}
}
crafting.stations = stations

local tools = {
    ["hand"] = {
            [""] = {
                craft_level = 0,
                craft_types = {'hand', 'hand_tools', 'hand_pottery',
                           'hand_mixing', 'weaving_frame', 'threshing_spot'}
            },
            ["crafting:flat_surface"] = {
                craft_level = 1,
                craft_types = {'hand', 'hand_tools', 'hand_pottery',
                           'hand_mixing', 'weaving_frame', 'threshing_spot'}
            },
    }
}
crafting.tools = tools

-- register a new station type
-- `tools` is optional, if we want to add tools.
-- tools can be added with crafting.register_tool()
function crafting.register_station(station_name)
    if type(station_name) ~= "string" then
        error("name is supposed to be a string, but we got: "
        .. tostring(station_name) .." of type " .. type(station_name), 2)
    end
    if not stations[station_name] then
        table.insert(stations, station_name)
    end
end

-- register a new crafting tool
-- `infos` is table with format
-- {[station_name] = {craft_level = ... , craft_types = {...}}}
-- and what was before in `exile_crafting` field of the nodedef

function crafting.register_tool(tool_name, infos)
    if type(tool_name) ~= "string" then
        error("name is supposed to be a string, but we got: "
        .. tostring(tool_name) .." of type " .. type(tool_name), 2)
    end
    if type(infos) ~= "table" then
        error("infos is supposed to be a table, but we got: "
        .. tostring(infos) .." of type " .. type(infos), 2)
    end
    if tools[tool_name] then
        core.log("warning", tool_name .. " is already registered, we will override it! ")
    end
    tools[tool_name] = {}
    -- adds tool_name and details in tools table
    -- adds tool_name with matching station(s) in stations table
    for station_name, details in pairs(infos) do
        if type(station_name) ~= "string" then
            error("station_name is supposed to be a string, but we got: "
            .. tostring(station_name) .." of type " .. type(station_name), 2)
        end
        if type(details) ~= "table" then
            error("infos for station name ".. station_name ..
            " is supposed to be a table, but we got: "
            .. tostring(details) .." of type " .. type(details), 2)
        end
        -- no check here, be careful guys !
        -- TODO: check more ? at least crafting type ? or default 1 to level ?
        -- adds details to tool
        tools[tool_name][station_name] = details
        -- add tool to station
        if not stations[station_name] then
            core.log("warning", station_name .." is not registered yet"
                    .. "it will be added to stations lists")
            stations[station_name] = {tool_name}
        else
            table.insert(stations[station_name], tool_name)
        end
    end
end

-- returns true if the node can be used as crafting ground
-- returns false else.
-- `node_def` and `node` are optional and will be get from pos if not provided
-- TODO: warning, we could have group non nil and 0
-- Maybe add a general function on nodes to check and correct that
local function is_ground_station(pointed_thing, node_def, node)
    -- check if the pos seems valid
    if not pointed_thing then return false end
    local under = pointed_thing.under
    if not vector.check(under) then return false end
    -- get node's def and groups
    if not node_def or not node then
        node_def, node = EXILE.get_nodedef(under)
        if not node_def then return false end
    end

    -- did we point on top of the node ?
    -- (don't craft from under the node...)
    if vector.direction(pointed_thing.above, under).y ~= -1 then
         return false
    end

    local groups = node_def.groups

    -- crafting not allowed on stairs or not `craft_ground` group
    -- idea is to have a flat soil node
    if not groups.craft_ground
       or groups.stair and groups.stair ~=0
       or groups.natural_slope and groups.natural_slope ~=0 then

        return false
    end
    -- crafting not allowed on slabs with inappropriate orientation
    if groups.slab and groups.slab ~=0
       and (node.param2 > 3) and (node.param2 < 20) then

        return false
    end

    -- we need enough space above to stand:
    -- check 2 nodes above
    local above = EXILE.get_pos_above(under)
    if not EXILE.pos_group(above, "air")
       or not EXILE.pos_group(EXILE.get_pos_above(above), "air") then

        return false
    end
    -- I didn't fail yet ? returns node_def
    return true
end
crafting.is_ground_station = is_ground_station

-- returns station's name if the node can be used as crafting station
-- returns false else.
function crafting.get_station(pointed_thing)
    -- no pos ? free style hand craft, returns nil
    if not pointed_thing or pointed_thing.type ~= "node" then return nil end
    -- else, check if the pos seems valid
    local node_pos = pointed_thing.under
    if not vector.check(node_pos) then
        error("invalid pointed_thing.under for pointed_thing: " .. dump(pointed_thing), 2)
    end
    -- get node's def
    local node_def, node = EXILE.get_nodedef(node_pos)
    if not node_def then
        -- return false
        return
    end -- TODO error ?

    -- is it a registered station ?
    -- TODO: dedicated registration system for craftongstations/tools
    -- node_def.exile_crafting.craft_types is a quick fix because
    -- cobble have exile_crafting fields for materials
    -- but are not stations
    -- TODO: put station in that table, or tool, or both.
    if not (node_def.exile_crafting
           and node_def.exile_crafting.craft_types) then

        -- not registered ? check if it can be a crafting ground
        if not is_ground_station(pointed_thing, node_def, node) then
            return nil -- free style hand craft
        else
            return "crafting:flat_surface"
        end
    else
        return node.name
    end
end

local crafting_path = core.get_modpath("crafting")
-- define group system for recipes
dofile(crafting_path .. "/groups.lua")
dofile(crafting_path .. "/recipe_item.lua")
dofile(crafting_path .. "/recipes_def.lua")
dofile(crafting_path .. "/recipes_unlock.lua")
dofile(crafting_path .. "/recipes.lua")
dofile(crafting_path .. "/api.lua")
dofile(crafting_path .. "/search_filter.lua")
dofile(crafting_path .. "/gui/init.lua")

if core.global_exists("awards") then
    awards.register_on_unlock(function(name, award)
            if award.unlocks_crafts then
                crafting.unlock(name, award.unlocks_crafts)
            end
    end)

    crafting.register_on_craft(function(name, recipe)
            local player = core.get_player_by_name(name)
            if player then
                awards.notify_craft(player, recipe.output, recipe.output_n or 1)
            end
    end)
end
