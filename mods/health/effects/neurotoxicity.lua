----------------------------------

local NS = function (s) return s end
local random = math.random

local function neurotox_on_change(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local neurotox_effects = {
        { ["m"] = -7, ["j"] = -7 },
        { ["m"] = -15, ["j"] = -15 },
        { ["m"] = -30, ["j"] = -30 },
        { ["m"] = -30, ["j"] = -30 },
    }
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.add_effect_stack(state.playername,"neurotoxicity") return end
    local effect = neurotox_effects[sev]

    local stats = {}
    stats.recovery_rate =  effect.r
    stats.hunger_rate = effect.h
    stats.move = effect.m
    stats.jump = effect.j
    HEALTH.add_effect_stack(state.playername, "neurotoxicity", stats)

end
local function neurotox_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    local sev = state:get_severity(stname)
    -- only progresses downward
    if random() > 0.25 then state:remove_progress(stname, random(1, 3)) end

    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    local meta = player:get_meta()

    if sev == 1 then HEALTH.stagger(player, stname, {10, 15, 0.3, 1, 4})
    elseif sev == 2 then
        --major staggering
        HEALTH.stagger(player, stname, {20, 30, 0.3, 1, 4})
        --damage
        if random()<0.05 then
            HEALTH.organ_failure(player, stname, "severe")
        end
    elseif sev == 3 then
        --major staggering
        HEALTH.stagger(player, stname, {50, 60, 0.3, 1, 4})
        --damage
        if random()<0.25 then
            HEALTH.organ_failure(player, stname, "severe")
        end
    elseif sev == 4 then
        --major staggering
        HEALTH.stagger(player, stname, {50, 60, 0.3, 1, 4})
        --damage
        HEALTH.organ_failure(player, stname, "severe")
    end
end

player_api.register_state({
    name = "neurotoxicity",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = { [0] = 0, 25, 50, 75 },
    warn = true,
    label = NS("Neurotoxicity"),

    on_add = neurotox_on_change,
    on_raise = neurotox_on_change,
    on_lower = neurotox_on_change,
    on_clear = function(state)
        HEALTH.add_effect_stack(state.playername,"neurotoxicity", nil)
    end,
    on_timer = neurotox_on_timer,

    timer_min = 6, timer_max = 12,

    severity_txt = {
        NS("(mild)"), NS("(moderate)"), NS("(severe)"), NS("(extreme)")
    },

})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "neurotoxicity"
        if st:is(stname) then
            neurotox_on_change(st, stname)
        end
end)
