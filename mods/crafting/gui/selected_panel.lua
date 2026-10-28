-- internationalization
local S, PS = core.get_translator("crafting")

local function reset_s_recipe(cache)
    -- #TODO cleaner way to update recipe on leaving
    if cache.s_recipe then
        cache.too_much = nil
        cache.stack_on = nil
        cache.craft_count = nil
    end
    -- reset selected recipe
    cache.s_recipe = nil
end
crafting.register_cache_function("reset_s_recipe", reset_s_recipe)

-- Find multiplier of input needed to craft one max_stack of output items
-- #TODO update for multi output future recipes
local function calculate_craft_per_stack(item)
    if type(item) == "string" then item = ItemStack(item) end
    local output_name = item:get_name()
    local per_craft = item:get_count()
    local stack_size = core.registered_items[output_name].stack_max
    return stack_size / per_craft
end

-- get the number of craft I am allowed to so when asking for max
-- `pr` is a player_recipe object
local function get_max_count(pr)
    return (pr.recipe.no_max and 1) or pr.craftable_max
end

-- avoid requested craft count being more than max or less than 1
local function adjust_craft_count(pr, qty)
    -- set to 1 if I removed too much
    if qty < 2 then
        return 1
    -- set to max if I added too much, else return qty
    else
        return math.min(qty, get_max_count(pr))
    end
end

-- get the number of craft I can really make when asking for qty
-- `pr` is a player_recipe object
-- `original_qty` is current cache.craft_count field
-- `change` is -1 or +1 (number)
-- if `stack_on`, I go to the next stack multiple up or down (minimum 1 craft)
local function get_craft_count(pr, change, stack_on, original_qty)
    local qty = original_qty or 1 -- `or 1` should never happen
    -- rm/add 1 or how many craft are needed to add/rm about 1 stack of outputs
    -- if "add/rm per stack" option is on:
    if stack_on then
        local stack_qty = calculate_craft_per_stack(pr.recipe.output)
        if change == 1 then
            -- add craft count needed to get one stack more or the output
            -- if a stack is 24 and current qty is 40, set to 48
            -- is a stack is 24 and current qty is 48, set to 72
            qty = qty + stack_qty - math.fmod(qty, stack_qty)
        else -- change == "-1"
            -- add craft count needed to get one stack more or the output
            -- if a stack is 24 and current qty is 40, set to 24
            -- is a stack is 24 and current qty is 24, set to 0
            qty = qty - 1 -- so that multiple of stack-qty still go down
            qty = qty - math.fmod(qty, stack_qty)
        end
    -- else just remove or add 1
    else
        qty = qty + change
    end

    return adjust_craft_count(pr, qty)
end

-- get preview of what ingredients will be used and what will be obtained
local function get_preview(pr, inv, listname, craft_count, p_name)
    -- create inventories to add and regroup items easily
    inv:set_size("used_items", 16) -- main inventory size
    -- get list of items required for the recipe (if found)
    local founditems = pr:pick_input_items(inv, listname, craft_count)
    if not founditems then
        core.log ("no found items in get_preview?") -- #TODO clean/add details
        return ""
    end

    -- get obtained items
    local obtained = crafting.get_outputs(pr.recipe, p_name, inv, founditems, craft_count)

    -- generate used item list to display
    for source, s_items in pairs(founditems) do
        for _, stack in pairs(s_items) do
            local leftover = inv:add_item("used_items", stack)
            if not leftover:is_empty() then
                core.log("couldn't add all used item in preview: not enough room in inventory")
            end
        end
    end

    -- generate obtained item list to display
    local outputs = {}
    for _, stack in  pairs(obtained) do
        local item = stack:get_name()
        outputs [item] = (outputs [item] or 0) + stack:get_count()
    end

    -- at this point I have 2 full inventory to display
    local fs = {}

    -- used items
    fs[#fs + 1] = "label[0,0;" .. S('Those items will be used:') .."]"
    if not inv:is_empty("used_items") then
        founditems = inv:get_list("used_items")

        fs[#fs + 1] = "container[0.1, 0.3]" -- #TODO scroll_container instead?
        -- fs[#fs + 1] = "style_type[item_image;border=false]"
        local x = 0
        local y = 0
        for _, stack in pairs (founditems) do
            local count = stack:get_count()
            if count >0 then
                local def = stack:get_definition()
                local desc = def._get_tr_desc and def._get_tr_desc(count)
                            or stack:get_short_description()
                -- tooltip[<X>,<Y>;<W>,<H>;<tooltip_text>;<bgcolor>;<fontcolor>]
                fs[#fs + 1] = "tooltip["
                    .. tostring(x) .. "," .. tostring(y) -- position
                    .. ";0.7,0.7;" -- size
                    .. tostring(count) .. " " .. desc -- text
                    .. "]"
                fs[#fs + 1] = "item_image["
                    .. tostring(x) .. "," .. tostring(y) -- position
                    .. ";0.7,0.7;" -- size
                    .. stack:to_string() -- item
                    .. "]"

                x = x + 0.8
                if x > 5.6  then
                    x = 0
                    y = y + 0.8
                end
            end
        end
        fs[#fs + 1] = "container_end[]"
    end

    -- obtained items
    local item_nb = 0
    for _, count in pairs (outputs) do
        item_nb = item_nb + count
    end
    -- TR: item obtained after crafting, images are after the :
    fs[#fs + 1] = "label[0,2.35;" .. PS('Obtained:','Obtained:', item_nb) .."]" -- #TODO translate
    fs[#fs + 1] = "style_type[item_image;border=true]"
    fs[#fs + 1] = "container[1.8, 1.95]" -- #TODO scroll_container instead?
    local x = 0
    local y = 0
    for item, count in pairs (outputs) do
        local istack = ItemStack(item .. " " .. count)
        local def = istack:get_definition()
        local desc = def._get_tr_desc and def._get_tr_desc(count)
                    or istack:get_short_description()
        -- tooltip[<X>,<Y>;<W>,<H>;<tooltip_text>;<bgcolor>;<fontcolor>]
        fs[#fs + 1] = "tooltip["
            .. tostring(x) .. "," .. tostring(y) -- position
            .. ";0.7,0.7;" -- size
            .. tostring(count) .. " " .. desc -- text
            .. "]"
        -- item image
        fs[#fs + 1] = "item_image["
            .. tostring(x) .. "," .. tostring(y) -- position
            .. ";0.7,0.7;" -- size
            .. istack:to_string() -- item
            .. "]"

        x = x + 0.8
        if x >= 6.4  then
            x = 0
            y = y + 0.8
        end
    end
    fs[#fs + 1] = "container_end[]"

    -- reset lists for next time
    inv:set_list("used_items", {})
    inv:set_list("obtained", {})

    return table.concat(fs,"")
end

-- display if selected recipe
local function FS_display_s_recipe (cache, pr)
    -- formspec
    local fs={"container[1,0.8]"}
    -- recipe image position
    local IMG_SIZE = 1.4

    -- recipe update and count
    local id = pr.recipe.id
    -- if itemhash changed (inventory action or formspec closed)
    if not cache.item_hash then
        cache.item_hash = cache:get_input_hash()
        -- update pr.craftable_max
        pr:update_state (cache.item_hash)
    end
    local max = get_max_count(pr)

    -- default craft_count to 1
    local qty = cache.craft_count or 1
    -- NOTE: warning, in case of tool, we can have
    -- pr.craftable_max > 1 but allowed max is only 1
    -- also, uncraftable recipe would give 0 here
    -- this is getting the real count we are allowed to craft
    qty = math.min(qty, max)

    -- save into cache:
    cache.craft_count = qty

    -- style
    fs[#fs + 1] ="style[sResult_"..id ..";border=false; bgcolor=white; bgimg_middle=0.2]"
    fs[#fs + 1] = "set_focus[sResult_"..id ..";true]" -- #TODO check
    fs[#fs + 1] ="style_type[button;noclip=true]"

    -- main image --------------------------------------------------------------
    -- recipe image and tooltip, as in the list, but bigger
    fs[#fs + 1] = cache:FS_display_recipe (pr, 0, 0, IMG_SIZE, qty)

    -- check image (top) -- TODO:remove ?
    if qty > 0 then
        fs[#fs + 1] = "style[v_" .. id .. ";border=false]"
        fs[#fs + 1] = "image_button["
                        .. "0.4,-0.8;" -- position (top)
                        .. "0.6,0.6;" -- size
                        .. "set.png;" -- image
                        .. "v_" .. id .. ";]" -- action
    end

    -- buttons around recipe's image -------------------------------------------
    -- back (unselect) (left)
    fs[#fs + 1] = "tooltip[back;"
                        .. S('Back to the list') .. "]" -- to translate
    fs[#fs + 1] = "style[back;border=false]"
    fs[#fs + 1] = "image_button["
                        .."-0.7,0.02;" -- position (left)
                        .. "0.6,1.4;return3.png;back;]"

    -- "-1" (bottom right)
    --#TODO grey button if unavailable ?
    if qty > 1 then
        fs[#fs + 1] = "style[minus;border=false]"
        fs[#fs + 1] = "image_button["
            .. tostring(IMG_SIZE + 0.1) .. "," .. tostring(IMG_SIZE -0.6)
            .. ";0.6,0.6;minus.png;minus;]"
    end

    -- "+1" (top right)
    if qty < max then
        fs[#fs + 1] = "style[plus;border=false]"
        fs[#fs + 1] = "image_button["
            .. tostring(IMG_SIZE + 0.1) .. ",0.02;" -- position (top right)
            .. "0.6,0.6;plus.png;plus;]"
    end

    -- max (bottom)
    if qty < max then
        fs[#fs + 1] = "button["
            .. "0.125," .. tostring(IMG_SIZE + 0.1) -- position
            .. ";1.2,0.7;max;Max]" --#TODO to translate
    end

    -- reset button (bottom right)
    --#TODO I don't know where to put it
    if qty > 1 then
        fs[#fs + 1] = "tooltip[reset;"
                    .. S('Reset') .. "]" -- to translate
        fs[#fs + 1] = "style[reset;border=false]"
        fs[#fs + 1] = "image_button["
        .. tostring(IMG_SIZE + 0.1) ..",".. tostring(IMG_SIZE + .15)
        .. ";0.6,0.6;reset_clean2.png;reset;]" --#TODOput a nice image
    end

    -- end of recipe and button container
    --fs[#fs + 1] = "container_end[]"

    -- custom field and stack setting ------------------------------------------
    fs[#fs + 1] = "container[2.6,0]"
    if cache.too_much then
        local alert
        if cache.too_much == 1 then
            alert = S('@1 is the max', qty)
            -- #TODO to translate
        else
            alert = S('Again, @1 is the max', qty)
            -- #TODO to translate
        end

        fs[#fs + 1] = "style_type[label;font=italic;font_size=*0.8; textcolor=red]"

        fs[#fs + 1] = "label["
                .. "0,-0.25;" -- position
                .. alert .. "]"

        fs[#fs + 1] = "style_type[label;font=normal;font_size=*1; textcolor=white]"
    end

    fs[#fs + 1] = "label["
        .. "0,0.2;" -- position
        .. S('Number of crafts:') -- #TODO to translate
        .. "]"

    fs[#fs + 1] = "field_close_on_enter[custom_qty;false]"

    fs[#fs + 1] = "field["
        .. "0,0.5;" -- position
        .. "0.8,0.5;" -- size
        .. "custom_qty;" -- name (for events)
        .. ";" -- label (empty here)
        .. tostring (qty) .. "]" -- default text

    fs[#fs + 1] = "style[set_qty;border=false]"
    fs[#fs + 1] = "image_button[" -- preview
      .. "1,0.5;" -- position
      .. "0.5,0.5;creative_search_icon.png;set_qty;]" --#TODO put translated tooltip


      -- use stack setting
      local state = cache.stack_on and "true" or "false"
              fs[#fs + 1] = "checkbox["
                  .. "0," .. tostring(IMG_SIZE + 0.1)
                  .. ";stack;"
                  .. S('+/- per stack of output') .. ";"
                  --.. "false]"
                  .. state .. "]"

    -- end of settings container
    fs[#fs + 1] = "container_end[]"

    -- input/output previews ----------------------------------------------------
    fs[#fs + 1] = "container[-0.8,2.8]" -- from main recipe position
    fs[#fs + 1] = get_preview(pr, cache.pInv, "main", qty, cache.player_name)
    fs[#fs + 1] = "container_end[]"

    -- end of main container
    fs[#fs + 1] = "container_end[]"

    return table.concat(fs,"")
end
crafting.register_cache_function("FS_display_s_recipe", FS_display_s_recipe)

-- register events
crafting.register_process(function(player, formname, fields, cache)
        local pr = cache.s_recipe
        if not pr then -- no selected recipe
            return
        end
        local need_refresh = false

        -- process qty buttons
        -- -1 button
        if fields.minus then
            cache.craft_count =
                get_craft_count(pr, -1, cache.stack_on, cache.craft_count)
            need_refresh = true
        -- +1 button
        elseif fields.plus then
            cache.craft_count =
                get_craft_count(pr, 1, cache.stack_on, cache.craft_count)
            need_refresh = true
        elseif fields.max then
            -- Note: in case of tool, we can have
            -- pr.craftable_max > 1 but no allowed max (1 max)
            cache.craft_count = get_max_count(pr)
            need_refresh = true
        elseif fields.stack then
            if fields.stack == "true" then
                cache.stack_on = true
            else
                cache.stack_on = false
            end
            need_refresh = true
        elseif fields.reset then
            -- reset count to 1
            -- #TODO check that/reset to other default ?
            cache.craft_count = 1
            need_refresh = true
        end
        if fields.back then
            reset_s_recipe(cache)
            need_refresh = true
        end
        if fields.key_enter_field == "custom_qty" or fields.set_qty then
            local qty = tonumber(fields.custom_qty)
            cache.craft_count = adjust_craft_count(pr, qty)
            -- if allowed qty < requested qty, display a message
            if cache.craft_count < qty then
                -- first alert
                if not cache.too_much or cache.too_much == 2 then
                    cache.too_much = 1
                -- second alert, if you try again (yes, this is for fun)
                else
                    cache.too_much = 2
                end
            -- else, reset alert message
            else
                cache.too_much = nil
            end
            need_refresh = true
        end

        -- refresh panel if needed
        if need_refresh then
            cache.FS_recipes = nil
            return cache -- force redraw of formspec
        else
            return -- #TODO nil or false ?
        end
    end
)
