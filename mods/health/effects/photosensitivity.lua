----------------------------------

local NS = function (s) return s end
local random = math.random

-- #TODO: replace the sun check with player environment info we gather elsewhere
local function photosens_sun_effect(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local pos = player:get_pos()
    pos.y = pos.y + 0.8

    local light = core.get_node_light(pos) or 0
    if light < 13 then -- No effect unless you're in sunlight
        HEALTH.add_effect_stack(state.playername,"photosensitivity", nil)
        state:warn(stname, false) -- Don't display on HUD icon, 'cause who cares?
        return
    end

    local photosens_effects = {
        { ["r"] = -9,  ["l"] = -3 },
        { ["r"] = -12, ["l"] = -6 },
        { ["r"] = -24, ["l"] = -9 },
        { ["r"] = -48, ["l"] = -12 },
    }
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then
        HEALTH.add_effect_stack(state.playername,"photosensitivity") return end
    if sev > 1 then state:warn(stname, true) else
        state:warn(stname, false)
    end


    local effect = photosens_effects[sev]

    local stats = {}
    stats.recovery_rate =  effect.r
    stats.heal_rate = effect.l
    HEALTH.add_effect_stack(state.playername, "photosensitivity", stats)
    return true
end
local function photosens_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    -- only progresses downward
    if random() > 0.25 then state:remove_progress(stname, random(1, 3)) end

    if not photosens_sun_effect(state, stname) then return end

    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    local meta = player:get_meta()

    if     sev == 1 then HEALTH.stagger(player, meta, "minor")
    elseif sev == 2 then HEALTH.stagger(player, meta, "minor2x")
    elseif sev == 3 then HEALTH.stagger(player, meta, "minor3x")
    elseif sev == 4 then HEALTH.stagger(player, meta, "minor4x")
    end
end

player_api.register_state({
    name = "photosensitivity",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = { [0] = 0, 25, 50, 75 },
    label = NS("Photosensitivity"),

    on_add = photosens_sun_effect,
    on_raise = photosens_sun_effect,
    on_lower = photosens_sun_effect,
    on_clear = function(state)
        HEALTH.add_effect_stack(state.playername,"photosensitivity", nil)
    end,
    on_timer = photosens_on_timer,

    timer_min = 12, timer_max = 24,

    severity_txt = {
        NS("(mild)"), NS("(moderate)"), NS("(severe)"), NS("(extreme)")
    },

})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "photosensitivity"
        if st:is(stname) then
            photosens_sun_effect(st, stname)
        end
end)
