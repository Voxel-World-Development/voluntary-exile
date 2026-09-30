-- active_item.lua
-- Handles items that do things while wielded or in inventory

--[[

 Item definition fields:
    _active_item = function(player, itemstack, dtime, listname, index)
                   Called every (server tick?)
    _on_wield = {func} Does something when the item is wielded
    _on_unwield = {func} and vice-versa

 Functions should return an itemStack if modified, or nil
]]--

-- #TODO: round robin between players, rather than doing all of them at once

local timer = 0
local function active_item_step(dtime)
    timer = timer + dtime
    if timer < 1 then return end
    for _, player in pairs(core.get_connected_players()) do
        local inv = player:get_inventory()
        local main = inv:get_list("main")
        for i = 1, #main do
            local iname = main[i]:get_name()
            local def = core.registered_items[iname]
            if def and def._active_item then
                local new = def._active_item(player, main[i], timer,
                                             "main", i)
                if new then
                    inv:set_stack("main", i, new)
                end
            end
        end
    end
    timer = 0
end

core.register_globalstep(active_item_step)
