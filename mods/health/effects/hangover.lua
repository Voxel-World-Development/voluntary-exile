local NS = function (s) return s end
local random = math.random

local function hangover_on_change(state, stname, _previous_severity)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.effect_stack[state.playername]["hangover"] = nil return
    end

    local hangover_effects = {
        [1] = { ["m"] = -2, ["j"] = -2 },
        [2] = { ["m"] = -4, ["j"] = -4 },
        [3] = { ["m"] = -6, ["j"] = -6 },
        [4] = { ["m"] = -8, ["j"] = -8 },
    }
    local effect = hangover_effects[sev]
    if sev > 2 then state:warn(stname, true) else
        state:warn(stname, false)
    end

    local stats = {}
    stats.move = effect.m
    stats.jump = effect.j

    HEALTH.add_effect_stack(state.playername, "hangover", stats)

end

local function hangover_on_add(state, stname)
    local player = core.get_player_by_name(state.playername)
    player:get_meta():set_string("max_hangover", "")
    hangover_on_change(state, stname)
end

local function hangover_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end
    -- Slow downward progress
    if random() > 0.5 then state:add_progress(stname, random(1, 3) * -1) end

    local meta = player:get_meta()
    if sev == 3 then HEALTH.stagger(player, meta, "worse")
    elseif sev == 4 then HEALTH.stagger(player, meta, "worse")
    end
end

player_api.register_state({
    name = "hangover",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = NS("Hangover"),
    groups = { ["meta-stim"] = 1 },

    on_add = hangover_on_add,
    on_raise = hangover_on_change,
    on_lower = hangover_on_change,
    on_clear = function(state)
        HEALTH.add_effect_stack(state.playername,"hangover", nil)
    end,
    on_timer = hangover_on_timer,

    timer_min = 4, timer_max = 8,
})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "hangover"
        if st:is(stname) then
            hangover_on_change(st, stname)
        end
end)
