local NS = function (s) return s end
local random = math.random

local function food_poison_on_change(state, stname, _previous_severity)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.effect_stack[state.playername]["food_poisoning"] = nil return
    end

    local fpois_effects = {
        [1] = { ["r"] = -1, ["m"] = -2, ["j"] = -2 },
        [2] = { ["r"] = -2, ["m"] = -4, ["j"] = -4 },
        [3] = { ["r"] = -4, ["m"] = -20, ["j"] = -20 },
        [4] = { ["r"] = -8, ["m"] = -30, ["j"] = -30 },
    }
    local effect = fpois_effects[sev]

    local stats = {}
    stats.recovery_rate =  effect.r
    stats.hunger_rate = effect.h
    stats.move = effect.m
    stats.jump = effect.j

    HEALTH.add_effect_stack(state.playername, "food_poisoning", stats)

end
local function food_poison_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.effect_stack[state.playername]["food_poisoning"] = nil return
    end
    -- small chance of getting worse, otherwise recover (-5 to +2 progress)
    if random() > 0.5 then state:add_progress(stname, random(1, 5) - 4) end

    local meta = player:get_meta()
    if sev == 1 and random() < .33 then HEALTH.vomit(player, meta, "minor")
    elseif sev == 2 and random() < .66 then HEALTH.vomit(player, meta, "worse")
    elseif sev == 3 then
        HEALTH.vomit(player, meta, "severe")
        HEALTH.stagger(player, meta, "worse")
    elseif sev == 4 then
        HEALTH.vomit(player, meta, "crippling")
        HEALTH.stagger(player, meta, "worse")
    end
    local temp = tonumber(meta:get_string("temperature"))
    if  ( sev == 2 and temp < 42  )or
        ( sev == 3 and temp <= 42) then

        temp = temp + random(2,3)
        meta:set_string("temperature", temp)
    end

end

player_api.register_state({
    name = "food_poisoning",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = NS("Food poisoning"),

    on_add = food_poison_on_change,
    on_raise = food_poison_on_change,
    on_lower = food_poison_on_change,
    on_clear = function(state)
        HEALTH.effect_stack[state.playername]["food_poisoning"] = nil
    end,
    on_timer = food_poison_on_timer,

    timer_min = 3, timer_max = 6,

    -- Text labels (translation strings), nil entries will just be blank

})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "food_poisoning"
        if st:is(stname) then
            food_poison_on_change(st, stname)
        end
end)
