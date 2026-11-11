local S = core.get_translator("crafting")
local FS = function(...)
    return core.formspec_escape(S(...))
end
local tofstring = function(t) return table.concat(t,"") end

-- Crafting formspec on tool station -------------------------------------------
--------------------------------------------------------------------------------

-- generates a table to be stored in cache, with following fields:
-- `name`: the name of the station (has to be a valid station)
-- `title`: string to be displayed above the formspec
-- pos is needed to get the meta for the creator (craftedby meta)
local function get_station_info(station_name, pos)
    -- if no station's name, use default "no station" title
    -- #TODO could be improve later
    if station_name == nil then
        return {title = S("You are doing the best you can without any spot to settle on")}
    elseif
        station_name == "crafting:flat_surface" then
        return {name = station_name, title = FS("You are using a flat, clear surface")}
    end

    -- get placed_tool's description and creator
    -- we get item's description because we want "lili's hammer"
    -- not "lili's placed hammer"
    local idef = core.registered_items[station_name._tool]
        or core.registered_items[station_name:sub(1,-8)]
        or core.registered_items[station_name]

    -- generate a tab title with placed_tool's info
    local creator = nil
    local desc = nil
    -- if station is registered and has a groups field
    if pos and idef then
        desc = ItemStack(idef.name):get_short_description()
        -- if no pos, no craftedby meta
        if pos and idef.groups then
            -- if there is a craftby field or savemeta in groups
            if idef.groups.craftedby or idef.groups.savemeta then
                local meta = core.get_meta(pos)
                -- get creator string for craftedby mechanics
                if meta then
                    creator = meta:get("creator")
                end
            end
        end
    end
    -- generate a title with desc and creator
    local title = nil
    if desc then
        -- TR: @1 is the stations/node's short description
        -- ex: "You are using: Limestone Mortar and Pestle"
        title = S("You are using: @1", desc)
    end
    if creator then
        if title then
            title = title .. "  |  "
        else
            title = ""
        end
        title =  title .. S("Crafted by: @1", creator)
    end
    -- return nil in desc and creator fields if not found
    return {name = station_name, title = title}
end

-- Generate the station crafting formspec with current cache.
-- if cache is not created yet, station will be "nil"
--[[
    * `fs_name` is the name of the formspec. nil if not open
    * `cache` is optional and will be get from player if not given
-- ]]
local function make_tool_formspec(player, cache)

    -- set formspec size
    local fs = {"formspec_version[5]",
                --"size[11.2,10.5]" ..
                "size[11.4,10]",
                "position[0.5,0.5]",
                -- add player settings button (event dealing is in exile_game mod)
                "style[player_settings;border=false; noclip =true]",
                "image_button[11.5,-0.75;0.7,0.7;gear2.png;player_settings;]"
            }


    -- initiates FS_cache[player_name] if non existant
    -- using station = nil
    -- use `crafting.get_FS_cache(player, true, station)` to use a different one
    cache = cache or crafting.get_FS_cache(player, true)

    -- displaying station's descritpion and creator above formspec
    local station = cache.station
    if station and station.title then
        fs[#fs + 1] = "tabheader[0,0;station_tab;" .. station.title .. ";1;;]"
    end

    -- generates the inside of the formspec
    fs[#fs + 1] = crafting.make_crafting_formspec(player)
    -- returns the full formspec string
    return tofstring(fs)
end

crafting.make_tool_formspec = make_tool_formspec


-- generates/refreshes and shows the station crafting formspec
-- `cache` is optional : we will get it from player if not provided
-- if cache is not created yet, station will be "nil"
local function show_station_formspec(player, cache)
    -- mark cache open with exile:crafting" formspec name
    cache = crafting.open_formspec(player, "exile:crafting", cache)

    -- updates formspec content
    local fs = make_tool_formspec(player, cache)
    -- display it
    core.show_formspec(player:get_player_name(), "exile:crafting", fs)
end

crafting.show_station_formspec = show_station_formspec

-- callback for any station crafting formspec
local function process_station_fields(player, formname, fields)
    local cache = crafting.process_receive_fields(player, formname, fields)
    -- cache is only present if we need to update the form
    if cache then
        -- updates formspec content
        local fs = make_tool_formspec(player, cache)
        -- display it
        core.show_formspec(player:get_player_name(), formname, fs)
    end
end

crafting.process_station_fields = process_station_fields

-- used when inventory tab was opened with right click on a tool or on
-- crafting ground
core.register_on_player_receive_fields(function(player, formname, fields)
        if formname ~= "exile:crafting" then
            return false -- Not our form.
        end
        -- was settings button pushed ?
        if fields.player_settings then
            EXILE.show_player_settings(player:get_player_name(),
                                                            player:get_meta())
            return true -- don't call remaining functions
        else
            process_station_fields(player, formname, fields)
            return true
        end
end)

-- reopen station crafting formspec when we quit player_settings formspec
-- If it was open from there and formspec is not already closed
-- (we currently don't close it - except for sfnv - on player_setting opening)
core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "player_settings" then
        return false -- Not our form.
    end
    if fields.quit then
        local cache = crafting.get_FS_cache(player)
        if cache then
            local crafting_fs = cache.open
            -- if formspec is open and not sfinv
            if crafting_fs == "exile:crafting" then
                -- reshow formspec on closing
                show_station_formspec(player, cache)
            end
        end
    end
end)

-- optional pos used to display "crafted_by" of station at pos if any
-- TODO: name to be improve, or reunit with open_formspec
function crafting.open_station_formspec(player, station_name, pos)
    -- TODO: useful ? how to secure formspec ?
    if not core.is_player(player) then return end
    -- updates station's name and title (table)
    local station = get_station_info(station_name, pos)
    -- set station
    local cache = crafting.set_station(player, station)
    -- generates and shows station's formspec
    show_station_formspec(player, cache)
end

-- Display crafting FS on right click on a station node.
-- if node is {}, we use crafting.default_tool (bare hands)
function crafting.crafting_item_on_rightclick(pos, _node, clicker,
                                              itemstack, pointed_thing)

    -- did a player click?
    if not core.is_player(clicker) then return end

    local station_name = crafting.get_station(pointed_thing)

    -- generates and shows station's formspec
    crafting.open_station_formspec(clicker, station_name, pos)

    return itemstack
end

-- set exile_game's function to open crafting formspec on right click with empty
-- hand on a proper crafting ground
EXILE.set_craft_station_on_rightclick(crafting.crafting_item_on_rightclick)
