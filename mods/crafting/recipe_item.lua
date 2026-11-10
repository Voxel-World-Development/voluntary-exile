-- crafting functions used to generate basic models of custom inputs for recipes

local S = core.get_translator("crafting")
local esc = core.formspec_escape

local crafting = crafting

-- Recipe's input Class ------------------------------------------------
------------------------------------------------------------------------

-- Recipe's input `get_items_names` method -----------------------------

--[[ Returns a list of all item names matching this input
    * find every variant (item name) of a recipe item, including groups
    * `gstats` is the group's detail if a group.
      if nil, we consider that `input` is not a group.
    * `existing_list` is optional, if provided, item names will be added to it`
]]--
local function get_items_names_per_tag(input, gstats, existing_list)
    existing_list = existing_list or {}
    if gstats then
        table.insert(existing_list, gstats:get_item_names())
    else
        table.insert(existing_list, input.name)
    end
    return existing_list
end

--[[ Returns a list of all item names matching this input
    * find every variant (item name) of a recipe item, including groups
    * `existing_list is optional, if provided, item names will be added to it`
]]--
local function get_items_names(self, existing_list)
    return get_items_names_per_tag(self, self.gstats, existing_list)
end

-- Recipe's input `match` method ---------------------------------------

-- Test if given stack_name matches tag/name of input's group/item
local function match_per_tag(stack_name, input_name, gstats)
    local valid
    if gstats then
        valid = gstats:does_match(stack_name)
    -- else, single basic item, compare names
    else
        valid = (input_name == stack_name)
    end
    return valid
end

-- Test is given stack_name matches with self conditions
-- if yes, return  his weight (1 by default)
local function match (self, stack_name)
    return (match_per_tag(stack_name, self.name, self.gstats) and 1) or false
end

-- Recipe's input `get_have` method ---------------------------------------

local function get_have_for_group(gstats, item_hash, already_have)
    already_have = already_have or 0
    for name, t in pairs(item_hash) do
        if t.groups and gstats:does_match(nil, t.groups) then
            already_have = already_have + t.count
        end
    end
    return already_have
end

-- Returns how many of `item_name` we have in `item_hash`
--[[ `item_name` is the recipe's item's name
    it is supposed to be a string (item or grouptag)
    ``
--]]
local function get_have_for_name (name, gstats, item_hash)
    -- If parameters seems ok, continue
    local have = 0
    -- if `item_name` is a group, check the match
    if gstats then
        -- increments `have`
        have = get_have_for_group(gstats, item_hash, have)
    -- else, assume it is default item
    else
        if item_hash[name] then
            have = item_hash[name].count
        end
    end
    -- return final result
    return have
end

-- Returns how many of `self` we have in `item_hash`
-- WARNING: tool should not be also used as ingredient, because else it could give false posive.
-- For that, TODO maybe copy item_hash to modify it.
-- TODO 2026: is above comment still accurate ?
local function get_have (self, item_hash)
    if not item_hash then
        core.log("in 'crafting.get_have' : item_hash is missing. Returning nil")
        return -- TODO: better return ?
    end
    return get_have_for_name (self.name, self.gstats, item_hash)
end

-- Recipe's input `get_state` method -----------------------------------

-- get max of this item we can craft
-- returns state table {have= ..., max = ...}
-- `have` field is how much fo that item we have
-- `max` field is how many craft (max) we could do with what we have
local function get_state(self, item_hash)
    if not item_hash then
        core.log("in recipes.lua 'get_state' : item_hash is missing") -- #TODO better return ?
        return
    end
    local it_state = {}
    it_state.have = self:get_have(item_hash)
    if it_state.have >= self.need then
        it_state.max = math.floor(it_state.have/self.need)
    else
        it_state.max  = 0
    end
    return it_state
end

-- Recipe's input `take` method ----------------------------------------

-- returns itemstack to take from inventory
-- and how much (weight or count) is still needed
local function take (self, input_stack, still_needed)
    local given = ItemStack(input_stack)
    local found_w = self:match(given:get_name())
    if found_w then
        -- total count we found
        local have = given:get_count() * found_w
        -- take 1 by 1 until goal is reached
        local used = 0
        -- until I don't need any
        while (used * found_w) < have and still_needed > 0 do
            still_needed = still_needed - found_w
            used = used + 1
        end
        given:set_count(used)
        -- returns took Item + updated  needed
        return given, still_needed
    end
end

-- Returns a list of ItemStack took from inventory to pick required item
-- `required` is the weight or number of `it` we need to pick
--[[ weight system is used to mix different items in recipes
--   allowing us to mix A and B when we had "16 itemA or 24 itemB" recipes
--   It is used in lili's fork of exile_meals mod for salads.
--   idea would be to use it in main game, I really want it for compost...
--   Example:
--   instead of requesting "16 itemA" or "24 itemB",
--   we request for a hidden weight of 48, A worthing 2 and B worthing 3
--  `required` would then be 48
--
--   in the future, we could decide for realistic real weights,
--   currently it is only abstract weight and the recipes using it display a %
--   Ex: "40%"" instead of "3/7" in recipe's tooltip
--]]
local function pick_item(self, inv, lists, required, allow_partial)
    local picked_table ={} -- will contain picked ItemStacks

    -- save the initial number of crafts we required, to be displayed in log
    local original_required = required
    -- parse list my order of priority
    for _, list in ipairs(lists) do
        picked_table[list] = {}
        -- search stacks in provided inv lists
        for i = 1, inv:get_size(list) do
            local stack = inv:get_stack(list, i)
            --print("Checking ",stack:get_name()," ",stack:get_count())
            local found, still_needed = self:take(stack, required)
            if found then
                required = still_needed
                -- add itemstack to the ones to take from that list
                table.insert(picked_table[list], found)
                -- if I don't need more, stop parsing the list
                if required <= 0 then
                    break
                end
            end
        end
        -- if I don't need more, stop parsing the lists
        if required <= 0 then
            break
        end
    end

    -- if I couldn't find enough, return nil
    if required > 0 and not allow_partial then
        core.log("Missing ingredients in inventory: "
        .. tostring(self.name) .. "\n"
        .. "I needed: " .. original_required
        .. " and found only " .. tostring(original_required-required))
        return nil
    else
        return picked_table
    end
end

-- Recipe's input `get_tooltip` method ---------------------------------

-- colored tooltip for items in recipes panels
-- `percent` is optional boolean
--  to display % instead of counts (adapted for weights)
local function get_tooltip(self, have, percent)
    -- Note: S("@1:", self.short) is to deal with
    -- space before ':'' in other languages
    local msg = S("@1:", self.short)
    if not have then
        if percent then
            return msg .. " ?"
        else
            return msg .. " ?/" .. self.need
        end
    else
        -- set count message
        if percent then
            local prop = math.floor(have * 100 / self.need)
            return msg .. " " .. tostring(prop) .. "%"
        else
            return msg .. " " .. have .. "/" .. self.need
        end
    end
end

-- storage of methods as metatable
local item_funcs = {
    -- get a list of all item names matching this input
    get_items_names = get_items_names,

    -- check if a given stack matches with our item
    -- if yes, return his weight (1 by default)
    match = match,

    -- get how much (count or weight) of that item I have available:
    get_have = get_have,

    -- returns state table {have= ..., max = ...}
    get_state = get_state,

    -- returns itemstack found in inventory and how much is still needed
	take = take,

    -- returns a list of ItemStack took from inventory
    -- to pick required item
    pick_item = pick_item,

    -- tooltip for recipes panel in GUI
    get_tooltip = get_tooltip
}
-- do so that item_funcs set as metatable for item_details let us get its default fields
item_funcs.__index = item_funcs
-- do so that item_funcs set as metatable for item_details makes it read_only table
item_funcs.__newindex = function (t,k,v)
      error("attempt to update a read-only table", 2)
    end
-- external access to recipe_input class methods
crafting.item_funcs = item_funcs

-- Recipe's input : generate name and description --------------------------

-- get the short desc of an item, even if it is a grouptag
-- returns description, short_description (2nd is optional)
local function get_item_desc(input_name)
    local gstats = crafting.get_group_stats(input_name)
    if gstats then
        return gstats.desc
    else
        local def = table.copy(ItemStack(input_name):get_definition())
        local description = def.description
        local short_desc = def._orig_desc or description
        return short_desc
    end
end

--[[ generate a list per input item of a recipe
* Returns `item_details` - a table with
    * index : item's name
    * value : a list with those parameters :
        * `name` = name of the item
        * `gstats` = groups stats if item is a group, nil else
        * `description` = description of the item
        * `short` = description of the item to be displayed in recipe panel
        * `need` = the number we need for the recipe
  default methodes are included in metatable `item_funcs`
]]
function crafting.generate_item_details(input_item)
    -- no item (possible if I call it with recipe.tool when recipe has no tool)
    -- then return nil
    if not input_item then return nil end
    local item_details
    -- if item is a function, use that one to generate
    if type(input_item) == "function" then
        -- custom table generation
        item_details = input_item()
    -- else if no input_item or type is not string
    -- (maybe format is alread transdormed if the caller used the same item table for many recipes)
    elseif type(input_item) ~= "string"  then
        error("in generate_item_details, given input_item is not a string, "
                        .."we got: " .. tostring(input_item) .. " instead.")
    else -- else, use default generation
        local gstats = crafting.get_group_stats(input_item)
        local stack = ItemStack(input_item)
        local short_desc, input_tag
        if gstats then
            short_desc = gstats.desc
            input_tag = gstats.tag
        else
            local def = table.copy(stack:get_definition())
            short_desc = def._orig_desc or def.description
            input_tag = def.name
        end
        item_details = {
            name = input_tag, --NOTE: is used for log
            gstats = gstats, -- nil if not a group
            short = short_desc,
            need = stack:get_count()
        }
    end

    -- adds item_functs dedicated default functions
    setmetatable(item_details, item_funcs)
    -- let it be a parent to other subclasses (players item)
    rawset(item_details, "__index", item_details)
    return item_details
end

-- Mixed recipe's inputs with weights ----------------------------------
------------------------------------------------------------------------
--[[ weight system is used to mix different items in recipes
--   allowing us to mix A and B when we had "16 itemA or 24 itemB" recipes
--   It is used in lili's fork of exile_meals mod for salads.
--   idea would be to use it in main game, I really want it for compost...
--   Example:
--   instead of requesting "16 itemA" or "24 itemB",
--   we request for a hidden weight of 48, A worthing 2 and B worthing 3
--  `required` would then be 48
--
--   in the future, we could decide for realistic real weights,
--   currently it is only abstract weight and the recipes using it display a %
--   Ex: "40%"" instead of "3/7" in recipe's tooltip
--]]

-- same as `get_items_names` with mixed items
local function get_w_items_names(self, existing_list)
    if not self.weights then
        error("missing `weights` field in item table: " .. dump(self))
    end
    existing_list = existing_list or {}
    local gstats
    for name, _ in pairs (self.weights) do
        gstats = crafting.get_group_stats(name)
        get_items_names_per_tag(self, gstats, existing_list)
    end
    return existing_list
end

-- get total weight of items
-- `itemlist` is a traditional item list, ex:
-- {"group:compostable 16", "group:fruit 32"}
-- returns the total multiplication of all counts, ex : 16 x 32
local function get_total_weight(itemlist)
    local tot = 1
    for _, item in pairs(itemlist) do
        tot = tot * ItemStack(item):get_count()
    end
    return tot
end

-- return the list of ingredients with weights instead of counts
-- and the total weight as second result
--  Ex:
--      {itemA 3, itemB 5, itemC 2}
--  will return
--      {itemA 10, itemB 6, itemC 15}, 30
local function get_weights(itemlist)
    local w = {}
    local total = get_total_weight(itemlist)
    for _, stack in ipairs(itemlist) do
        w[ItemStack(stack):get_name()] = total/(ItemStack(stack):get_count())
    end
    return w, total
end

-- same as `match` with weighted items
local function w_match (self, stack_name)
    if not self.weights then
        error("missing `weights` field in item table: " .. dump(self))
    end
    local valid
    -- apply match_per_tag for each possible choice
    local gstats
    for choice, w in pairs(self.weights) do
        gstats = crafting.get_group_stats(choice)
        valid = match_per_tag(stack_name, choice, gstats)
        -- if found, return the weight
        if valid then return w end
    end
    -- if none found, return false
    return false
end

-- Returns how many of weight we have of `self` in `item_hash`
--[[ `self.weights` is a table of items with weights
    {itemA = 5, itemB = 3, itemC  = 15}
--]]
local function get_have_for_w_item (self, item_hash)
    if not item_hash then
        core.log("in 'crafting.get_have' : item_hash is missing. Returning nil")
        return -- TODO: better return ?
    end
    -- If parameters seems ok, continue
    local have = 0
    -- check every item in the list
    for name, weight in pairs(self.weights) do
        local gstats = crafting.get_group_stats(name)
        have = have + (weight* get_have_for_name (name, gstats, item_hash))
    end
    -- return final total
    return have
end

local function get_w_tooltip(self, have, percent)
    return get_tooltip(self, have, true)
end

-- Generates a default description for weighted items
-- item_or is initial list like  {itemA 3, itemB 5, itemC 2}
-- will return "itemA_desc or itemB_desc or itemC_desc"
-- ex: "Seeds, Fruits, Compostable"
-- to be displayed as ingredients in recipes tooltip
local function get_w_item_desc(item_or)
    local desc
    for _, item in pairs(item_or) do
        local i_desc = esc(get_item_desc(item)) ..
                       " (≤" .. ItemStack(item):get_count() .. ")"
        if not desc then
            desc = i_desc
        else
            desc = desc .. " " .. S("or") .. " " .. i_desc
        end
    end
    return desc
end

-- `item_or` is a list of items as in traditionnal recipes with counts
-- ex: {itemA 3, itemB 5, itemC 2} for "3 itemA or 5 itemB or 2 itemC"
-- `description` is optional for custom description
local function generate_weight_item_details(item_or, description)
    local item_details
    -- is item_or a table ?
    if type(item_or) ~= "table"  then
        error("in crafting.generate_weight_item_details, given item list is not a table, we got: "
        .. tostring(item_or) .. " instead.")
    end
    -- get weight list and total weight
    -- Ex: {itemA 10, itemB 6, itemC 15}, 30
    local w, totalw = get_weights(item_or)

    item_details ={
        -- NOTE: name is currently only used for log in pick_item
        name = "Mix of: " .. table.concat(item_or, ", "),
        short = description or get_w_item_desc(item_or),
        need = totalw, -- total weight needed
        weights = w, -- weights table
        -- specific methods:
        get_items_names = get_w_items_names,
        match = w_match,
        get_have = get_have_for_w_item,
        get_tooltip = get_w_tooltip
    }
    return item_details
end

-- external function to be used in weighted recipes
-- Example:
--      `crafting.mix({itemA 10, itemB 6, itemC 15})`
--  as recipe's input, instead of {itemA 10, itemB 6, itemC 15} or "itemA 10"
function crafting.mix(item_or, description)
    return function()
               return generate_weight_item_details(item_or, description)
           end
end
