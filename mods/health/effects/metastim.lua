----------------------------------

local NS = function (s) return s end
local random = math.random

local is = {  -- is.underground, is.in_sun, is.pos
    underground = {}, in_sun = {}, pos = {}, powered = {}
}

local function sound_and_particles(pname)
    local pos = is.pos[pname]
    core.sound_play(
        {name="health_superpower", gain=1},
        {pos=pos, max_hear_distance=20})
    core.add_particlespawner({
            amount = 80,
            time = 18,
            minpos = {x=pos.x+7, y=pos.y+7, z=pos.z+7},
            maxpos = {x=pos.x-7, y=pos.y-7, z=pos.z-7},
            minvel = {x = -5,  y = -5,  z = -5},
            maxvel = {x = 5, y = 5, z = 5},
            minacc = {x = -3, y = -3, z = -3},
            maxacc = {x = 3, y = 3, z = 3},
            minexptime = 0.2,
            maxexptime = 1,
            minsize = 0.5,
            maxsize = 2,
            texture = "health_superpower.png",
            glow = 15,
    })
end

local function metastim_cure(state, name)
    local sev = state:get_severity(name)
    if sev < 2 then return end
    for _, v in ipairs(state:get_states_in_group("meta-stim")) do
        if ( sev == 2 and state:get_severity(v) <= 2 ) or sev > 2 then
            state:clear(v) -- Cure it
        end
    end
end

local function toggle_powers(playername, sev)
    local player = core.get_player_by_name(playername)
    if sev < 4 or is.in_sun[playername] or not is.underground[playername] then
        player_monoids.fly:del_change(player, "health:metastim")
        player_monoids.gravity:del_change(player, "health:metastim")
        if is.powered[playername] then
            EXILE.send_message(playername, "The feeling of power fades")
            is.powered[playername] = false
        end
        return
    end
    if is.powered[playername] == nil then
        EXILE.send_message(playername, "You feel as if you could fly")
    elseif is.powered[playername] == false then
        EXILE.send_message(playername, "Power surges within again")
    end
    is.powered[playername] = true
    player_monoids.fly:add_change(player, true, "health:metastim")
    player_monoids.gravity:add_change(player, 0.1, "health:metastim")
end

-- #TODO: replace the sun check with player environment info we gather elsewhere
local function metastim_set_effects(state, stname)
    local metastim_effects = {
        { ["h"] = 8,  ["r"] = 32,  ["f"] = 5,  ["t"] = 5  },
        { ["h"] = 16, ["r"] = 64,  ["f"] = 10, ["t"] = 10 },
        { ["h"] = 32, ["r"] = 128, ["f"] = 20, ["t"] = 20 },
        { ["h"] = 32, ["r"] = 128, ["f"] = 20, ["t"] = 20 },
    }
    local sev = state:get_severity(stname)
    toggle_powers(state.playername, sev)
    if not sev or sev == 0 or is.in_sun[state.playername] then
        HEALTH.add_effect_stack(state.playername,"metastim") return
    end

    local effect = metastim_effects[sev]     local stats = {}
    stats.heal_rate = effect.f
    stats.recovery_rate =  effect.r
    stats.hunger_rate = effect.f
    stats.thirst_rate = effect.t
    stats.move = effect.m
    stats.jump = effect.j
    HEALTH.add_effect_stack(state.playername, "metastim", stats)
    return true
end

local function sun_check(state, stname, do_set)
    local pname = state.playername
    local pos = core.get_player_by_name(pname):get_pos()
    local deep = pos.y < -200
    is.pos[pname] = pos
    pos.y = pos.y + 0.8
    local sunny = ( core.get_node_light(pos) or 0 ) > 14

    local changed = false
    if sunny ~= is.in_sun[pname] or deep ~= is.underground[pname] then
        changed = true
    end
    is.in_sun[pname] = sunny
    is.underground[pname] = deep

    if changed or do_set then metastim_set_effects(state, stname) end

    return sunny
end

local function metastim_max_level(state, stname)
    local player = core.get_player_by_name(state.playername)
    local meta = player:get_meta()
    local max_metastim = meta:get_int("max_metastim")
    local sev = state:get_severity(stname)
    if sev > max_metastim then meta:set_int("max_metastim", sev) end
end

local function metastim_on_change(state, stname)
    sun_check(state, stname, true)
    metastim_cure(state, stname)
    metastim_max_level(state, stname)
end

local function metastim_on_timer(state, stname)
    local pname = state.playername
    local player = core.get_player_by_name(pname)
    if not player then return end

    -- small chance of increase, but usually fade
    if random() > 0.25 then state:add_progress(stname, random(1, 5) - 4) end

    local sev = state:get_severity(stname)
    if sev == 0 then
        if state:get_progress(stname) == 0 then state:clear(stname) return end
    end

    -- No effect when you're in sunlight
    if sun_check(state, stname)then
        if not state:is("photosensitivity") then
            state:add("photosensitivity")
        end
        state:set_severity("photosensitivity", sev)
        return
    end


    if sev == 4 and is.underground[pname] and not is.in_sun[pname] then
        sound_and_particles(pname)
    end

    local meta = player:get_meta()

    if     sev == 1 then HEALTH.stagger(player, meta, "minor")
    elseif sev == 2 then HEALTH.stagger(player, meta, "minor2x")
    elseif sev == 3 then HEALTH.stagger(player, meta, "minor3x")
    elseif sev == 4 then HEALTH.stagger(player, meta, "minor4x")
    end
end

player_api.register_state({
    name = "metastim",
    priority = 2,
    severity = 0, progress = 0, min_progress = 0,
    threshold = { [0] = 0, 25, 50, 75 },
    warn = true,
    label = NS("Meta-stim"),

    on_add = metastim_on_change,
    on_raise = metastim_on_change,
    on_lower = metastim_on_change,
    on_clear = function(state)
        toggle_powers(state.playername, 0)
        HEALTH.effect_stack[state.playername]["metastim"] = nil
        local player = core.get_player_by_name(state.playername)
        local meta = player:get_meta()
        local max_metastim = meta:get_int("max_metastim")
        if max_metastim then
            state:add("neurotoxicity")
            state:set_severity("neurotoxicity", max_metastim)
        end
    end,
    on_timer = metastim_on_timer,

    timer_min = 12, timer_max = 24,

    severity_txt = {
        NS("(mild)"), NS("(moderate)"), NS("(severe)"), NS("(extreme)")
    },

})

-- Restore HEALTH.effects_stack, until we're ready do away with it
core.register_on_joinplayer(function(player)
        local st = player_api.get_state(player)
        local stname = "metastim"
        if st:is(stname) then
            metastim_on_change(st, stname)
        end
end)
