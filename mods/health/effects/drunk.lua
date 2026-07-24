----------------------------------

local NS = function (s) return s end
local random = math.random

local function drunk_on_change(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)

    local meta = player:get_meta()
    local max_drunk = meta:get_int("max_hangover") or 0
    if max_drunk < sev then meta:set_int("max_hangover", sev) end

end
local function drunk_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end

    local sev = state:get_severity(stname)
    -- only progresses downward; 50% chance of 1-3 points, avg 2 per tick
    -- At 3-6 seconds per tick, that's ~10 points per in-game hour/IRL minute
    if random() > 0.5 then state:remove_progress(stname, random(1, 3)) end

    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end

    local meta = player:get_meta()

    if sev == 1 then HEALTH.stagger(player, stname, "worse")
    elseif sev == 2 then HEALTH.stagger(player, stname, "severe")
    elseif sev == 3 then
        if random()<0.5 then
            HEALTH.vomit(player, stname, "minor" )
        end
        HEALTH.stagger(player, stname, "crippling")
    elseif sev == 4 then
        --major staggering
        HEALTH.stagger(player, stname, "crippling")
        --vomiting and hypothermia
        HEALTH.vomit(player, stname, "severe" )
        local temp = tonumber(meta:get_string("temperature"))
        if temp >= 34 then
            temp = temp - random(1,3)
            meta:set_string("temperature", temp)
        end
        --damage
        if random()<0.25 then
            HEALTH.organ_failure(player, stname, "worse")
        end
    end
end

player_api.register_state({
    name = "drunk",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0,
    threshold = { 40, 60, 80 },
    label = NS("Drunk"),
    warn = true,

    on_add = drunk_on_change,
    on_raise = drunk_on_change,
    on_lower = drunk_on_change,
    on_clear = function(state)
        local player = core.get_player_by_name(state.playername)
        local max_drunk = player:get_meta():get_int("max_hangover") or 0
        HEALTH.add_new_effect(player, {"hangover", max_drunk })
    end,
    on_timer = drunk_on_timer,

    timer_min = 3, timer_max = 6,

    severity_txt = {
        NS("(mild)"), NS("(moderate)"), NS("(severe)"), NS("(extreme)")
    },

    effect_tables = { -- Severity 1-4
        { ["r"] = -1, ["m"] = -2, ["j"] = -5 },
        { ["r"] = -2, ["m"] = -5, ["j"] = -10 },
        { ["r"] = -4, ["m"] = -10, ["j"] = -15 },
        { ["r"] = -4, ["m"] = -20, ["j"] = -20, ["h"] = -2 },
    }
})
