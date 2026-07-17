-- States.lua

--[[
    Player states hold various player conditions.
    In their simplest form, they're a binary true/false state that can be
    set, queried, and displayed on the character tab.
    As in clothing/compose_cloth.lua, where a player with no clothes gets:

    local st = player_api.get_state(player)
    if naked == true and blanket == false then
        st:add_basic("naked", S("Naked"))
    elseif st:is("naked") then
        st:clear("naked")

    More complex states require registration first.

]]--

-- State definition table example:
--[[
    {
    name = "fever",
    priority = 5, -- Display priority, controls the arrangement on the char tab
    -- 1 = Info, 5 = Minor, 10 = Major
    -- Negative priority states will not be saved
    -- Priority will default to -1 if not set

    -- Non-basic states should have either a severity or a threshold, or both:

    severity = 0, -- set a default severity for a newly added state
    progress = 0, -- or set a default progress

    min_progress = 0, -- Sets a min/max progress cap
    max_progress = 1, -- If unset, progress stretches indefinitely both ways

    threshold = {  -- The progress counter's upper limit for each stage

    -- Threshold lists can start at 1, but usually begin at 0, like this:
    [0] = 20, 40, 60, 80 -- ( need not be 0-100, but must be increasing values )

    -- Threshold 0 is any value below 20, 1 is 21-40, 2 is 41-60, 3 is 61-80,
    --   and a progress value of 81+ will return a severity of 4
    }


    -- All entries listed below are optional
    label = _S("Fever"), -- Text label (translation string)
    -- If set, this state will appear on the character tab
    -- If label is set to "-", only the severity will be visible
    -- When unset, the state is hidden from view

    -- Callbacks for severity change. Can be a function or table of functions
    on_raise = func(pstate, statename, prev_severity),
    on_lower = { func(pstate, statename, prev_severity), func2, func3, ... },
    on_add   = func(pstate, statename),
    on_clear = func(pstate, statename, prev_severity),
    on_timer = func(),

    timer = 1, -- Set number of seconds for timer func calls
    timer_min = 1, -- Alternately, set a lower and upper bound for the timer
    timer_max = 1, -- Actual timer is rolled randomly between these, each time

    -- Text labels (translation strings), nil entries will just be blank
    severity_txt = {
    [0] = _S("(who cares)"), _S("(mild)"), _S("(moderate)"), _S("(severe)"), _S("(extreme)")
    } -- (Follows threshold levels, ie "who cares" is 0-20. "extreme" is 81+)

    groups = { -- These can be used in some functions via "group:name"
    ["antifungal"] = 1, -- Numbers have no internal effect, but can be read
    ["antibacterial" = 10, -- with st:group_value(statename, groupname)
    ["antiviral"] = 5,
    ["detoxifying"] = 0,
    }

    -- See health/player_states.lua for further examples.

]]--

local def_thr = { [0] = 20, 40, 60, 80 } -- Default threshold, 0-100%, 1-5 sev

local statedefs = {} -- table of all defined or registered states
local playerstates = {} -- holds all player state objects, indexed by pname
-- { playername = pstate }

local storage = core.get_mod_storage()
local time_until_save = 11 -- seconds between auto-saving a player's states
local max_raise_count = 20 -- max steps a severity can go in one raise/lower

-- Internationalization
local S = player_api.S
local health_S = core.get_translator("health")


local function log(text)
    core.log("warning", "PLAYER_API: "..text)
end

-- Runs the function callback or callbacks
local function do_callbacks(self, funcs, statename, old_value)
    if not funcs then return end
    if type(funcs) == "function" then  funcs(self, statename, old_value)
    else for i = 1, #funcs do  funcs[i](self, statename, old_value) end
    end
end


function player_api.register_state(state_table)
    if not state_table.progress and not state_table.severity then
        state_table.severity = 0
    end
    statedefs[state_table.name] = state_table
end

function player_api.is_valid_state(state)
    if statedefs[state] then return true end
end

local pstate = { -- state query/control object, one per player
    playername = nil,
    time_since_saved = 0,
    list = { -- states currently active, stored values:
        -- ["name"] = { progress = 0/nil, severity = 0/nil,
        --              timer = 0/nil, priority = 0/nil, label = "" }

        -- Non-basic states should have either a progress meter or a severity

        -- Any custom fields from outside Exile should start with _
    }
}

-- Create an empty state for this player
local function blank_states(pname, nosave)
    local st = table.copy(pstate)
    st.playername = pname
    playerstates[pname] = st
    if not nosave then pstate.save_states(st) end
end

-- Load saved states on rejoin, or else create blank object
local function load_states(pname)
    blank_states(pname, true)
    if not storage:contains(pname) then return end
    local load = core.deserialize(storage:get(pname.."_st"))
    if load then
        playerstates[pname].list = load
    end
end
-- Save out immediately, for important changes that can't be lost on a crash
function pstate.save_states(self)
    local saveout = {}
    for sname, dat in pairs(self.list) do
        if statedefs[sname].priority > 0 then
            saveout[sname] = dat
        end
    end
    storage:set_string(self.playername.."_st", core.serialize(saveout))
    self.time_since_saved = 0
end

-- Used to get the state object for a player, by name or by player object
function player_api.get_state_by_name(playername)
    local state = playerstates[playername]
    if not state then
        core.log('error', "No state found for "..playername)
        return table.copy(pstate) -- give 'em a blank so it don't crash I guess
    end
    return state
end
function player_api.get_state(player)
    local playername = player:get_player_name()
    return player_api.get_state_by_name(playername)
end

local progress_to_severity -- forward declaration, see under Progress & Severity

-- Adds a new state, or clears / replaces existing one
--  Value is a progress or severity number, if one is needed
function pstate.add(self, state, prog, sev)
    local stdef = statedefs[state]
    if not stdef then
        error("Attempted to add unregistered state: "..tostring(state))
    end
    local timer = stdef.timer and 1
    if stdef.timer_min and stdef.timer_max then
        timer = math.random(stdef.timer_min, stdef.timer_max)
    end
    local progress, severity
    -- Load defaults if any
    progress = prog or stdef.progress
    severity = sev or stdef.severity
    if not progress and not severity then
        error("Added non-basic state with neither progress nor severity")
    end
    self.list[state] = { name = state, progress = progress, severity = severity,
                         timer = timer }
    if not sev then
        self.list[state].severity =
            progress_to_severity(state, self.list[state], prog)
    end
    do_callbacks(self, stdef.on_add, state)
end
-- Create a simple state on-the-spot, without registering first
function pstate.add_basic(self, state, label, priority, severity)
    if type(priority) == "number" then
        priority = -1 * math.abs(priority) -- Don't save anything yet
    end
    if statedefs[state] then
        self.list[state] = table.copy(statedefs[state]) -- just clone it, lol
        return
    end
    statedefs[state] = { -- set up the basic state
        name = state, label = label, priority = priority or -1,
        severity = severity or 0
    }
    self.list[state] = table.copy(statedefs[state]) -- just clone it, lol
end

function pstate.is(self, state)
    if self.list and self.list[state] then return true else return false end
end

-- Change a state's current display priority
function pstate.priority(self, state, priority)
    self.list[state].priority = priority
end
-- Change the state's current label
function pstate.label(self, state, label)
    self.list[state].label = label or statedefs[state].label
end

--------------------------------------------------------------------------
-- Groups

-- Returns a list of all active states in the selected group name
function pstate.get_states_in_group(self, groupname)
    local out = {}
    for name in pairs(self.list) do
        local def = statedefs[name]
        if def and def.groups and def.groups[groupname] then
            table.insert(out, name)
        end
    end
    return out
end
-- Returns a number for the group value of a state, or 0 if not in group
function pstate.group_value(_self, statename, group)
    local def = statedefs[statename]
    if not def or not def.groups then return 0 end
    return def.groups[group] or 0
end
-- Reads "group:foo" and runs the func on all active "foo" states
-- "func" will be called with the state object, state names, and ... parameters)
function pstate.run_on_group(self, func, state, ...)
    if state:sub(1,6) ~= "group:" then return end
    state = state:sub(7)
    local active_state_names = self:get_states_in_group(state)
    for i = 1, #active_state_names do
        func(self, active_state_names[i], ...)
    end
    return true
end

--------------------------------------------------------------------------
-- Progress and severity

-- Translates any number into a severity number
-- If no number is specified, it checks the current progress
progress_to_severity = function (name, statetable, number)
    local stdef = statedefs[name]
    if not statetable.progress then
        -- better have one or t'other, pardner
        return statetable.severity or stdef.severity
    end
    if not number then
        number = statetable.progress
    end

    local threshold = stdef and stdef.threshold or def_thr
    local i = 0
    if not threshold[0] then i = 1 end -- technically optional to start at 0
    while i <= #threshold and number > threshold[i] do
        i = i + 1
    end
    return i
end

-- Gives a range for the current progress stage, from threshold to threshold
--  If at one end, takes the range of this step to the next for the missing edge
--  Returns nil for states without definitions or progress thresholds
local function progress_range(name, statetable, sev)
    if not sev then sev = statetable.severity end
    if not sev then sev = progress_to_severity(name, statetable) end
    if not sev then
        log("Attempted to get a progress range for a player state with "..
            "neither a progress nor a severity value: "..name)
        return 0, 0
    end
    local stdef = statedefs[name] -- definition
    local threshold = stdef and stdef.threshold or def_thr

    local top = threshold[sev]
    local bottom = threshold[sev-1]
    if not top then top = stdef.progress_max end -- We're at the top?
    if not top then -- No progress_max, so invent an upper cap
        local lower = threshold[sev - 2]
        top = bottom + (bottom - lower)
    end
    if not bottom then bottom = stdef.progress_min end -- At stage 0 or 1
    if not bottom then -- Without progress min & there's no lower end this time
        local higher = threshold[sev + 1]
        bottom = top - (higher - top)
    end
    local range = top - bottom
    return range, top, bottom
end



-- Change severity to a new absolute value, run callbacks
local function change_severity(self, statename, new_value)
    local stbl = self.list[statename]
    local stdef = statedefs[statename] -- definition
    if stbl.severity == new_value then return end

    local old_value = stbl.severity or progress_to_severity(statename, stbl)
        or stdef.severity
    stbl.severity = new_value

    if stdef and new_value == nil then -- Clear callbacks
        do_callbacks(self, stdef.on_clear, statename, old_value)
    elseif stdef and new_value > old_value then -- Raise callbacks
        do_callbacks(self, stdef.on_raise, statename, old_value)
    elseif stdef and new_value < old_value then -- Lower callbacks
        do_callbacks(self, stdef.on_lower, statename, old_value)
    end
    return true
end

function pstate.clear(self, state)
    if self:run_on_group(pstate.clear, state) then
        return true end
    if not self.list[state] then return end
    change_severity(self, state, nil)
    self.list[state] = nil
    return true
end


function pstate.get_severity(self, state)
    local stdef = statedefs[state] -- definition
    local stbl = self.list[state] -- current state table

    local out = stbl.severity
        or progress_to_severity(state, stbl)
        or stdef.severity
        or 0
    return out
end

-- Returns a text label version of severity
function pstate.read_severity(self, state)

    local label =
        { S("(mild)"), S("(moderate)"), S("(severe)"), S("(extreme)") }
    local stdef = statedefs[state]
    local stbl = self.list[state]
    if stdef and stdef.severity_txt then label = stdef.severity_txt end
    local sev = stbl.severity or progress_to_severity(state, stbl)
    if label[sev] then return label[sev] end
    return ""
end

local function cap_progress(self, state)
    local def = statedefs[state]
    local stbl = self.list[state]
    if def.min_progress and stbl.progress < def.min_progress then
        stbl.progress = def.min_progress
    end
    if def.max_progress and stbl.progress > def.max_progress then
        stbl.progress = def.max_progress
    end
end

-- +/- adjustment to progress. raises or lowers severity at thresholds
-- For convenience, this will add the state to the player if he doesn't have it
function pstate.add_progress(self, state, adjustment)
    if self:run_on_group(pstate.add_progress, state, adjustment) then
        return true end

    local stbl = self.list[state]
    if not stbl then
        self:add(state)
        stbl = self.list[state]
    end
    if not stbl.progress then
        core.log("error",
                 "Tried to alter progress on a severity-only state:"..state)
        return
    end
    local sev = progress_to_severity(state, stbl)
    stbl.progress = stbl.progress + adjustment
    cap_progress(self, state)
    local newsev = progress_to_severity(state, stbl)
    if sev ~= newsev then
        change_severity(self, state, newsev)
    end
    return true
end
function pstate.remove_progress(self, state, adjustment)
    adjustment = adjustment * -1
    pstate.add_progress(self, state, adjustment)
end
function pstate.get_progress(self, state)
    local stbl = self.list[state]
    return stbl.progress
end

function pstate.set_progress(self, state, new_pr)
    if self:run_on_group(pstate.set_progress, state, new_pr) then
        return true end

    local stbl = self.list[state]
    if not stbl then   self:add(state, new_pr)  return  end
    local old_pr = stbl.progress
    if not old_pr then
        stbl.progress = new_pr
        return true
    end
    if old_pr == new_pr then return end -- nothing to do, else
    pstate.add_progress(self, state, new_pr - old_pr) -- change, do callbacks
    return true
end


-- Raises progress immediately by one severity level
-- Or just bumps severity up by one
function pstate.raise_severity(self, state)
    if self:run_on_group(pstate.raise_severity, state) then
        return true end

    local stbl = self.list[state] -- current state table
    if not stbl then
        self:add(state)
        stbl = self.list[state]
    end

    local stdef = statedefs[state]
    -- No definition/threshold? Just arbitrarily bump up severity 1 point, then
    if not stdef or not stdef.threshold then
        if not stbl.severity then return end
        stbl.severity = stbl.severity + 1
        return true end

    local old_sev = stbl.severity or stdef.severity
        or progress_to_severity(state, stbl)
    if not old_sev then return end
    local new_sev = old_sev + 1

    if new_sev > ( #stdef.threshold + 1 ) then
        return -- Max, no change
    end

    local diff = progress_range(state, stbl, old_sev)
    self:add_progress(state, diff)
    return true
end
function pstate.lower_severity(self, state)
    if self:run_on_group(pstate.lower_severity, state) then
        return true end

    local stbl = self.list[state] -- current state table
    if not stbl then return end

    local stdef = statedefs[state]

    -- No definition/threshold? Just arbitrarily drop down severity 1 point, then
    if not stdef or not stdef.threshold then
        if not stbl.severity then return end
        stbl.severity = stbl.severity - 1
        return true end

    local old_sev = stbl.severity or progress_to_severity(state, stbl)
    if not old_sev then return end
    local new_sev = old_sev - 1

    if new_sev < 1 and not stdef.threshold[0] then return end -- Min, no change
    if new_sev < 0 then return end

    local diff = progress_range(state, stbl, old_sev)
    self:add_progress(state, diff * -1 )
    return true
end

function pstate.set_severity(self, state, new_value)
    local stbl = self.list[state] -- current state table
    local stdef = statedefs[state]
    if not stdef or not stbl.severity and not stdef.threshold then
        change_severity(self, state, new_value)
        return true
    end
    local severity = stbl.severity or stdef.severity
        or progress_to_severity(state, stbl)
    if not severity then
        log("Attempted to set severity of "..state.." to nil")
        return false
    end
    if not new_value then change_severity(self, state) return true end

    stbl.severity = severity -- load defaults into the pstate table
    local count = 0 -- sanity check
    while count < max_raise_count and new_value > stbl.severity do
        self:raise_severity(state)
        count = count + 1
    end
    while count < max_raise_count and new_value < stbl.severity do
        self:lower_severity(state)
        count = count + 1
    end
    return true
end

--------------------------------------------------------------------------
-- Labels and display

-- old effects are all counted as major priority
local function get_old_effects_list(playername, list)
    local label =
        { [0] = "", S("(mild)"), S("(moderate)"),
            S("(severe)"), S("(extreme)") }
    local meta = core.get_player_by_name(playername):get_meta()
    local effects_list_str = meta:get_string("effects_list")
    local effects_list = core.deserialize(effects_list_str) or {}
    for _, effect in ipairs(effects_list) do
        -- effect_list is only modified in health/health_effects.lua and
        -- health/init.lua and texts there are marked for translation
        -- (see NS("Food Poisoning"), ...), so this translator should be fine
        effect[1] = health_S(effect[1])
        effect[2] = label[tonumber(effect[2])] or ""
        table.insert(list, effect)
    end
end

function pstate.read_labels(self)
    -- Reads out labels of all states, sorted so major before minor before info
    -- Used for final display on character tab
    local list_info = {}
    local list_minor = {}
    local list = {}
    local pri_order = { list_info, list_minor, list }
    get_old_effects_list(self.playername, list)
    for name, statetbl in pairs(self.list) do
        local stdef = statedefs[name]
        local label = statetbl.label or ( stdef and stdef.label )
        if label and label ~= "" then
            if label == "-" then label = "" end
            local sev = statetbl.severity
                or progress_to_severity(name, statetbl)
                or 0
            local pri = math.abs(statetbl.priority
                                 or statedefs[name].priority)
                or -1
            local sevname = self:read_severity(name, sev)
            if sevname ~= "" then
                --^^ in case of "-" sev-only label and there's no severity name
                if label == "" then
                    -- if no label, only displays the severity name
                    table.insert(pri_order[pri], { sevname })
                else
                    table.insert(pri_order[pri], { label.." ", sevname })
                end
            else
                table.insert(pri_order[pri], { label })
            end
        end
    end
    for i = 1, #list_minor do
        table.insert(list, list_minor[i])
    end
    for i = 1, #list_info do
        table.insert(list, list_info[i])
    end
    return list
end

--------------------------------------------------------------------------
-- Game state events

core.register_on_newplayer(function(player)
        local pname = player:get_player_name()
        blank_states(pname)
end)

core.register_on_joinplayer(function(player, _lastlogin)
        local pname = player:get_player_name()
        load_states(pname)
end)

core.register_on_dieplayer(function(player)
        local pname = player:get_player_name()
        blank_states(pname)
end)

core.register_on_leaveplayer(function(player)
        player_api.get_state(player):save_states()
end)

core.register_on_shutdown(function()
        for _, player in pairs(core.get_connected_players()) do
            player_api.get_state(player):save_states()
        end
end)

--------------------------------------------------------------------------
-- Timer handling

local second = 0
local function player_state_timer(dtime)
    second = second + dtime
    if second < 1 then return end
    second = 0
    -- Loop over all player states
    for _,state in pairs(playerstates) do
        for stname, data in pairs(state.list) do
            local stdef = statedefs[stname]
            if data.timer and stdef and stdef.on_timer then
                data.timer = data.timer - 1
                if data.timer <= 0 then
                    do_callbacks(state, stdef.on_timer, stname)
                    if stdef.timer then data.timer = stdef.timer
                    elseif stdef.timer_min and stdef.timer_max then
                        data.timer = math.random(stdef.timer_min,
                                                 stdef.timer_max)
                    else data.timer = 1 end
                end
            end
        end
        if state.time_since_saved >= time_until_save then
            state:save_states()
        end
        state.time_since_saved = state.time_since_saved + 1
    end
end
core.register_globalstep(player_state_timer)

--------------------------------------------------------------------------
-- Debug commands

if core.settings:get_bool("exile_debug") ~= true then return end


    core.register_chatcommand("states", {
    description = "Show your player states",
    privs = { debug = true },
    func = function(name, param)
        local st = player_api.get_state_by_name(name)
        if param ~= "" and st:is(param) then
            print(dump(st.list[param]))
            return true, "Dumped values for "..param
        elseif param ~= "" then
            return false, "State "..param.." is not applied to you"
        end
        print(dump(st.list))
    end
    })

    core.register_chatcommand("statedef", {
    description = "Show state definition",
    privs = { debug = true },
    func = function(_name, param)
        if param == "" then
            print(dump(statedefs))
            return true, "Dumping all"
        end
        if not statedefs[param] then
            return false, "No such state: "..param
        end
        print(dump(statedefs[param]))
        return true, "Dumped "..param
    end
    })

    core.register_chatcommand("progress_range", {
    description = "Show the range of a state's current level",
    privs = { debug = true },
    func = function(name, param)
        if not statedefs[param] then
            return false, "No such state: "..param
        end
        local st = player_api.get_state_by_name(name)
        if not st:is(param) then
            return false, "That state is not active for you"
        end
        local sev = st:get_severity(param)
        local sevname = st:read_severity(param)
        local hi,lo = progress_range(param, st.list[param])
        return true, "Progress for severity "..tostring(sev).." : "..sevname..
            "\n Current range: "..tostring(lo).." to "..tostring(hi)
    end
    })

    core.register_chatcommand("statechange", {
    description = "Raise/lower/clear a state's current level.",
    privs = { debug = true },
    params = "<statename> <raise/clear/lower>",
    func = function(name, param)
        local stname, change = unpack(param:split(" ", false, 1))
        local not_group = ( stname and stname:sub(1,6) ) ~= "group:"
        if not statedefs[stname] and not_group then
            return false, "No such state: "..stname
            end
        local st = player_api.get_state_by_name(name)
        local out ;  local text = "No effect"

        if change == "raise" then
            out = st:raise_severity(stname)
            if out then text = "Raised severity of "..stname end

        elseif not st:is(stname) and not_group then
            return false, "That state is not active for you"

        elseif change == "clear" then
            out = st:clear(stname)
            if out then text = "Cleared "..stname end

        else
            out = st:lower_severity(stname)
            if out then text = "Lowered severity of "..stname end
        end
        return out, text
    end
    })

--------------------------------------------------------------------------
-- Testing

if not core.settings:has("exile_test_states") then return end

    local function test_raise(_self)
        print("raise callback")
    end
    local function test_lower(_self)
        print("lower callback")
    end
    local function test_clear(_self)
        print("clear callback")
    end
    local function test_timer(_self)
        print("timer callback")
    end

    player_api.register_state({
        name = "full_test",
        priority = 2,
        -- optional entries below
        threshold = { [0] =  33, 66 },
        label = ("Full Test"),
        severity_txt = {
            [0] = "1/3", "2/3", "3/3" },
        on_raise = test_raise, on_lower = test_lower, on_clear = test_clear,
        on_timer = test_timer,
        groups = { ["test"] = 1 },
        timer_min = 3, timer_max = 6
    })

    core.register_chatcommand("teststate", {
    description = "Add test states to yourself",
    privs = { debug = true },
    func = function(name, _param)
        local st = player_api.get_state_by_name(name)
        st:add_basic("basic_test", "Basic Test", -1, 0)
        st:add("full_test", 50)
    end
    })

    core.register_chatcommand("state_sev", {
    description = "set severity of a state",
    privs = { debug = true },
    func = function(name, param)
        local st = player_api.get_state_by_name(name)
        local stname, val = unpack(param:split(" ", false, 1))
        if not st:is(stname) then return false, "No such state: "..stname end
        val = tonumber(val)
        if not val then return false, "Not a valid severity number" end
        local retval = st:set_severity(stname, val)
        if retval == false then return retval, "Failed"
        else return retval, "Success. "..
                stname.." is now "..st:get_severity(stname)
        end
    end
    })

--[[
local modpath = core.get_modpath(core.get_current_modname())
loadfile(modpath.."/test-states.lua")(statedefs)
]]--
