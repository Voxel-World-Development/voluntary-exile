local S = core.get_translator("health")

HEALTH.internal_temp_table = {
    [0] = { h_adj = 0, r_adj = 0, mov_adj = 0 },
    --37-38: normal
    [1] = { h_adj = -4, r_adj = -8, mov_adj = -20 },
    --32-36: hypothermia. malus
    --38-43: hyperthermia. malus.
    [2] = { h_adj = -8, r_adj = -32, mov_adj = -40 },
    --26-31: severe hypo. malus no heal
    --43-47: severe heat stroke. malus no heal
    [3] = { h_adj = -16, r_adj = -64, mov_adj = -80 },
    --<27 death
    -->47 death
    [4] = { h_adj = -10000, r_adj = -10000, mov_adj = -10000 }
    --immediate death
}


local body_on_change = function(state, stname, old)
    local sev = state:get_severity(stname)
    if not sev or sev == old then return end -- no change
    if sev < 0 then
        state:label(stname, HEALTH.S("Hypothermia"))
    elseif sev > 0 then
        state:label(stname, HEALTH.S("Hyperthermia"))
    elseif sev == 0 then
        state:label(stname)
    end
end
local function body_on_timer(state, stname)
    local sev = state:get_severity(stname)
    if not sev or sev == 0 then return end
    if sev < 0 then -- Themoregulation,  move toward normal temp
        state:add_progress(stname, 1) -- Should it cost a point of energy?
    elseif sev > 0 then
        state:add_progress(stname, -1)
    end
    local player = core.get_player_by_name(state.playername)
    player:get_meta():set_int("temperature", state:get_progress(stname))
end

local body = {
    [ 1] = { ["l"] =  -4, ["r"] =  -8, ["m"] = -20 },
    [ 2] = { ["l"] =  -8, ["r"] = -32, ["m"] = -40 },
    [ 3] = { ["l"] = -16, ["r"] = -64, ["m"] = -80 },
    [ 4] = { ["l"] = -10000, ["r"] = -10000, ["m"] = -10000 }, }

player_api.register_state({
        name = "body_temp",
        priority = 1, severity = 0, progress = 37, -- Default 0/37 degrees
        threshold = { -- Degrees celsius
            [-4] = 0, [-3] = 26, [-2] = 31, [-1] = 36, [0] = 38,
            [1] = 43, [2] = 47, [3] = 100, }, -- sev 4 = 100+, get cooked nerd
        groups = { ["core_stat"] = 1 },

        on_add = function(state, stname)
            local player = core.get_player_by_name(state.playername)
            local old_value = player:get_meta():get_int("temperature")
            state:set_progress(stname, old_value)
        end,
        on_raise = body_on_change,
        on_lower = body_on_change,
        on_timer = body_on_timer,

        timer = 60, startup = true,

        effect_tables = {
            [-4] = body[4], [-3] = body[3], [-2] = body[2], [-1] = body[1],
            [0] = {},
            [ 1] = body[1], [ 2] = body[2], [ 3] = body[3], [ 4] = body[4],
        },
})
player_api.register_state({
        mod = "health",
        name = "energy",
        priority = 1,
        id = 2,
        threshold = { [0] =  200, 400, 600, 800 }, -- default * 10
        label = "-", -- Display severity only
        severity_txt = {
            [0] = S("Exhausted"), S("Weary"), S("Tired"), "", S("Well-rested") },
})

player_api.register_state({
        mod = "health",
        name = "hunger",
        priority = 1,
        id = 2,
        threshold = { [0] =  200, 400, 600, 800 }, -- default * 10
        label = "-", -- Display severity only
        severity_txt = { [0] = S("Starving"), S("Thin"), "", "", S("Well-fed") },
})

player_api.register_state({
        mod = "health",
        name = "thirst",
        priority = 1,
        id = 2,
        label = "-", -- Display severity only
        severity_txt = { [0] = S("Dying of thirst"), S("Very thirsty"),
            S("Thirsty"), "", "" },
})

player_api.register_state({
        mod = "health",
        name = "resting",
        priority = 1,
        id = 2,
        label = S("Resting"), -- Display severity only
        severity = 2,
        severity_txt = { [0] = S("(Shivering)"), S("poorly"), "",
            S("comfortably"), S("(Sweating)") },
})
