local NS = function (s) return s end
local random = math.random

local function fungal_change_stats(state, stname, _previous_severity)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.add_effect_stack(state.playername,"fungal_infection", nil) return
    end

    local fungal_effects = {
        [1] = { ["r"] = -1, ["m"] = -1, ["j"] = -1 },
        [2] = { ["r"] = -2, ["m"] = -2, ["j"] = -2 },
        [3] = { ["r"] = -4, ["m"] = -8, ["j"] = -8 },
        [4] = { ["r"] = -8, ["m"] = -16, ["j"] = -16 },
    }
    local effect = fungal_effects[sev]
    if sev > 1 then state:warn(stname, true) else
        state:warn(stname, false)
    end

    local stats = {}
    stats.recovery_rate =  effect.r
    stats.hunger_rate = effect.h
    stats.move = effect.m
    stats.jump = effect.j

    HEALTH.add_effect_stack(state.playername, "fungal_infection", stats)

end
local function fungal_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end
    -- small chance of getting worse, otherwise recover (-3 to +1 progress)
    if random() > 0.125 then state:add_progress(stname, random(1, 5) - 4) end

    local body_temp = state:get_severity("int_temp")
    if body_temp < 4 then -- Lowered body temp gives fungus an easy time
        state:add_progress(stname, 8 - body_temp * 2) -- add 2, 4, 6 points
    end

    local meta = player:get_meta()
    local temp = tonumber(meta:get_string("temperature"))
    if  ( sev == 4 and temp < 39  ) then

        temp = temp + 1
        meta:set_string("temperature", temp)
    end

end

player_api.register_state({
    name = "fungal_infection",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = NS("Fungal Infection"),
    groups = { ["meta-stim"] = 1 },

    on_add = fungal_change_stats,
    on_raise = fungal_change_stats,
    on_lower = fungal_change_stats,
    on_clear = function(state)
        HEALTH.add_effect_stack(state.playername,"fungal_infection", nil)
    end,
    on_timer = fungal_on_timer,

    timer_min = 6, timer_max = 12,
})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "fungal_infection"
        if st:is(stname) then
            fungal_change_stats(st, stname)
        end
end)
