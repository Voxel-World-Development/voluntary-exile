local NS = function (s) return s end
local random = math.random

local function dustfever_on_timer(state, stname)
    local player = core.get_player_by_name(state.playername)
    if not player then return end
    local sev = state:get_severity(stname)
    if not sev or state:get_progress(stname) <= 0 then
        state:clear(stname) return
    end
    -- small chance of getting worse, otherwise recover (-3 to +1 progress)
    if random() > 0.25 then state:add_progress(stname, random(1, 5) - 4) end

    local meta = player:get_meta()
    local temp = tonumber(meta:get_string("temperature"))
    if  ( sev == 1 or sev == 2 and temp < 39 ) or
        ( sev == 3 and temp <= 40 ) or
        ( sev == 4 and temp <= 41 ) then

        temp = temp + 1
        meta:set_string("temperature", temp)
    end
end

player_api.register_state({
    name = "dust_fever",
    priority = 1,
    severity = 0, progress = 0, min_progress = 0, max_progress = 100,
    threshold = {  25, 50, 75 },
    label = NS("Dust Fever"),
    warn = true,
    groups = { ["meta-stim"] = 1 },

    on_timer = dustfever_on_timer,

    timer_min = 6, timer_max = 12,

    effect_tables = {
        [1] = { ["r"] = -4, ["j"] = -1 },
        [2] = { ["r"] = -8, ["m"] = -1, ["j"] = -2 },
        [3] = { ["r"] = -16, ["m"] = -2, ["j"] = -4 },
        [4] = { ["r"] = -32, ["m"] = -4, ["j"] = -8 },
    }
})
