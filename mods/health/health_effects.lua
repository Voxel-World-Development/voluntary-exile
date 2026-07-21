-------------------------------------
--HEALTH EFFECTS
------------------------------------
--[[
    Persistent changes e.g. disease, drug trips, venom, parasites

    Names
    A string name is used both for checks and is displayed on Char Tab (Lore)
    This string has an associated function.

    Effects List:
    Stored as string in the player meta. {{name, order},{name2, order},... }

    Run health function:
    Applies the health effect. Returns modifiers to main helath loop, runs
    other health processes (e.g. vomiting, staggering). Checks for internal means
    of progression or ending (timers, chance).
    Called by malus_bonus (i.e. the players internal metabolism)


    Triggers for adding:
    e.g. from eating, getting bitten, ...
    update_list_add_new,

    Triggers for swapping or removal
    -Internal:
    - on_timer:
    - chance:
    - conditional:
    -external: something outside the disease process itself e.g eat item.


    each health effect has its three functions:
    - one for adding symptoms and calls for internal adding, swapping, removing
        (e.g. due to timers)
    - progression: for adding, worsening effects. Called internally and can be called externally
        (e.g.  when eating items).
    - regression: for removing, lessening effects. Ditto
        (can use defaults for progress and regress)

    Any new effect must be listed in:
    - do_effects_list (so it can be run at all)
    - HEALTH.remove_new_effect
    (so it can be removed externally - not everything will need this)
    - HEALTH.add_new_effect (so it can be added)


    component effects:
    various minor effects (symptoms) shared by many diseases (e.g. vomiting).
    Called by the health effects internal function



]]

local NS = function (s) return s end

local random = math.random

------------------------------------------------------------------
-- FUNCTION DUMP
------------------------------------------------------------------

-- health/init.lua
local function get_life_num(...) -- player/meta
    return HEALTH.get_life_num(...)
end
local function modify_hp(...) -- player, hp_amt
    return HEALTH.modify_hp(...)
end
local function append_sound(...)
    return HEALTH.append_sound(...)
end

------------------------------------------------------------------
-- VERIFYING FUNCTIONS
------------------------------------------------------------------

local function is_illness_valid(player,meta,life_num)
    -- general function that will decide whether a sickness
    -- should continue or not
    -- not a player
    if not core.is_player(player) then return false end
    -- we ded
    if player:get_hp() <= 0 then return false end
    -- now check
    meta = meta or player:get_meta()
    if (life_num == get_life_num(meta)) then
        -- if assigned life_num to effect was the current player then say illness
        --  is valid and good to go :D (poor player lol)
        return true
    end
    return false
end

------------------------------------------------------------------
--COMPONENT EFFECTS
------------------------------------------------------------------

local vomit_presets = {
    ["minor"]     = { 1, 3, 1, 10, 1, 5, 1, 5 },
    ["worse"]     = { 1, 4, 1, 10, 1, 10, 1, 10 },
    ["severe"]    = { 1, 5, 1, 10, 5, 10, 5, 10 },
    ["crippling"] = { 5, 10, 1, 10, 5, 10, 5, 10 },
}
--throw up losing some food and water
function HEALTH.vomit(player, meta, param )
    local repeat_min, repeat_max, delay_min, delay_max,
        t_min, t_max, h_min, h_max
    if type(param) == "string" then
        if not vomit_presets[param] then
            error("No such vomit preset: "..param)
        end
        repeat_min, repeat_max, delay_min, delay_max,
            t_min, t_max, h_min, h_max = unpack(vomit_presets[param])
    else
        repeat_min, repeat_max, delay_min, delay_max,
            t_min, t_max, h_min, h_max = unpack(param)
    end

    --vomit repeatedly after time
    local life_num = get_life_num(meta)

    local ranrep = random(repeat_min, repeat_max)

    local randel = 0

    for _=1, ranrep do
        randel = randel + random(delay_min, delay_max)
        core.after(
            randel, function()
                if not is_illness_valid(player,meta,life_num) then
                    return
                end

                local pos = player:get_pos()
                core.sound_play("health_vomit",
                                {pos = pos, gain = 0.5, max_hear_distance = 2})

                local rant = random(t_min, t_max)
                local ranh = random(h_min, h_max)

                --must directly set them, as time delay means it isn't
                --  feeding into main health loop
                HEALTH.modify_int(player,meta,"thirst",-rant)
                HEALTH.modify_int(player,meta,"hunger",-ranh)
        end)
    end
end

local stagger_presets = {
    ["minor"]   = { 1, 1, 1, 5, 1 },     ["minor2x"] = { 1, 2, 1, 5, 1 },
    ["minor3x"] = { 1, 3, 1, 5, 1 },     ["minor4x"] = { 1, 4, 1, 5, 1 },
    ["worse"]   = { 1, 5, 1, 5, 3 },     ["severe"]   = { 5, 10, 0.5, 5, 4 },
                ["crippling"]  = { 30, 60, 0.5, 1, 4},
}

-- Stagger, make player hard to control
--  Takes a string name as above, or a custom table containing the values
function HEALTH.stagger(player, meta, param)
    local repeat_min, repeat_max, delay_min, delay_max, stag
    if type(param) == "string" then
        if not stagger_presets[param] then
            error("No such stagger preset: "..param)
        end
        repeat_min, repeat_max, delay_min, delay_max, stag =
            unpack(stagger_presets[param])
    else
        repeat_min, repeat_max, delay_min, delay_max, stag = unpack(param)
    end
    local life_num = get_life_num(meta)

    local name = player:get_player_name()

    --move erraticly repeatedly after time
    local ranrep = random(repeat_min, repeat_max)
    local randel = 0

    for _=1, ranrep do
        randel = randel + random(delay_min, delay_max)
        core.after(
            randel, function()
                if not is_illness_valid(player,meta,life_num) then
                    return
                end

                if not bed_rest.player[name] then
                    local xr = random(-stag, stag)
                    local zr = random(-stag, stag)
                    player:add_velocity({x=xr, y=0, z=zr})
                    --player_api.set_animation(player, "walk", 10) --doesn't work
                end
        end)
    end
end

local organ_presets = {
    ["minor"]   = { 1, 5, 1, 8, 1, 2 },  ["worse"]     = { 1, 3, 1, 8, 2, 3 },
    ["severe"]  = { 1, 3, 1, 5, 1, 5 },  ["crippling"] = { 1, 2, 1, 5, 5, 8 }
}

--organ failure... time to die...
function HEALTH.organ_failure(player, param)
    local repeat_min, repeat_max, delay_min, delay_max, dam_min, dam_max
    if type(param) == "string" then
        if not organ_presets[param] then
            error("No such organ failure preset: "..param)
        end
        repeat_min, repeat_max, delay_min, delay_max, dam_min, dam_max =
            unpack(organ_presets[param])
    else
        repeat_min, repeat_max, delay_min, delay_max, dam_min, dam_max =
            unpack(param)
    end

    local life_num = get_life_num(player)

    local ranrep = random(repeat_min, repeat_max)
    local name = player:get_player_name()
    append_sound(player,core.sound_play("health_heart",
                                        {to_player = name, gain = 0.5}))

    local randel = 0

    for _=1, ranrep do
        randel = randel + random(delay_min, delay_max)
        core.after(randel, function()
                           if not is_illness_valid(player,nil,life_num) then
                               return
                           end

                           local ran_dam =  random(dam_min, dam_max)
                           modify_hp(player,ran_dam)
        end)
    end

end


--hallucinate
function HEALTH.auditory_hallucination(player, repeat_min, repeat_max,
                                       delay_min, delay_max, min_gain, max_gain)
    --hear things repeatedly after time
    local life_num = get_life_num(player)

    local ranrep = random(repeat_min, repeat_max)
    local name = player:get_player_name()

    local randel = 0

    for _=1, ranrep do
        randel = randel + random(delay_min, delay_max)
        core.after(
            randel, function()
                if not is_illness_valid(player,nil,life_num) then
                    return
                end

                local pos = player:get_pos()
                -- happens after randel delay, so player may be gone
                if pos == nil then return end

                pos = {x=pos.x+random(-15,15),
                       y=pos.y+random(-15,15),
                       z=pos.z+random(-15,15)}

                append_sound(
                    player,
                    core.sound_play("health_hallucinate",
                                    {to_player = name, pos = pos,
                                     gain = random(min_gain,max_gain)}))
        end)
    end
end


--tunnel vision

--collapse


-------------------------------------------------------------------
--ADD/REMOVE NEW
-------------------------------------------------------------------
--add a new effect
--if it finds the effect currently in place, it must know how to progress it.
--this is specific to each health effect so must call that function
function HEALTH.add_new_effect(player, name, progress)

    if not core.is_player(player) then
        return -- we don't give effects to sneachans
    end
    if player_api.is_valid_state(name[1]) then
        local st = player_api.get_state(player)
        if progress then
            st:add_progress(name[1], progress)
        else
            st:raise_severity(name[1], name[2])
        end
        return
    end
end



--Remove a new effect
--(new in the sense that we don't know if it is actually on or not)
--if it finds the effect currently in place, it must know how to regress it.
--this is specific to each health effect so must call that function
function HEALTH.remove_new_effect(player, name, progress)

    if not core.is_player(player) then return end
    local st = player_api.get_state(player)

    if player_api.is_valid_state(name[1]) and st:is(name[1]) then
        if progress then
            st:remove_progress(name[1], progress)
        elseif st:get_severity(name[1]) < name[2] then
            st:clear(name[1])
        end
        return
    end
end


-------------------------------------------------------------------
--TEST!!!!
-------------------------------------------------------------------
if __DEBUG__ then

    -- this table also indicates all effects to the translation script. do not remove it
    local effect_names = {
        NS("Food Poisoning"), NS("Dust Fever"), NS("Intestinal Parasites"),
        NS("Tiku High"), NS("Neurotoxicity"), NS("Hepatotoxicity"),
        NS("Photosensitivity"), NS("Meta-Stim"), NS("Fungal Infection"),
        NS("Drunk"), NS("Hangover") }
    local effects = {
        "food_poisoning", "dust_fever", "intestinal_parasites",
        "tiku_high", "neurotoxicity", "hepatotoxicity",
        "photosensitivity", "Meta-Stim", "fungal_infection",
        "drunk", "hangover" }

    -- #TODO: Replace the yes/no chain with a dropdown
    local function add_effect(clicked_yes, data_table, player, playername)
        if clicked_yes then
            HEALTH.add_new_effect(player, {effects[data_table], 1})
        end
        local i = data_table + 1
        if i < #effects then
            core.after(
                0.1, function()
                    EXILE.yes_or_no(playername,
                                      (" Do you want to add "..effect_names[i].."?"),
                                      add_effect,
                                      i)
            end)
        end
    end

    core.register_craftitem(
        "health:bug_test_food", {
            description = "Bug TESTING Poison",
            inventory_image = "tech_vegetable_oil.png",
            stack_max = 500,
            groups = {flammable = 1},


            on_use = function(_itemstack, user, _pointed_thing)

                EXILE.yes_or_no(user:get_player_name(),
                                  (" Do you want to add "..effects[1].."?"),
                                  add_effect,
                                  1)
            end,
    })

    core.register_craftitem(
        "health:bug_test_food2", {
            description = "Bug TESTING Panacea",
            inventory_image = "tech_vegetable_oil.png",
            stack_max = 500,
            groups = {flammable = 1},


            on_use = function(_itemstack, user, _pointed_thing)
                if not core.is_player(user) then return end
                for _,name in ipairs(effects) do
                    HEALTH.remove_new_effect(user, {name, 4})
                end
            end,
    })

end
