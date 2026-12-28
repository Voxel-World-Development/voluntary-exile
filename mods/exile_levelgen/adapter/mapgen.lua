-- Voluntary Exile asynchronous geographical mapgen.
-- SPDX-License-Identifier: GPL-3.0-or-later

local modpath = core.get_modpath("exile_levelgen")

local create_generator =
    dofile(modpath .. "/adapter/generator.lua")

local seed_text = core.get_mapgen_setting("seed")

local levelgen, preset, terrain, materials, env =
    create_generator(modpath, seed_text)

levelgen.load_carvers()

local deep_density =
    dofile(modpath .. "/adapter/deep_density.lua")(
        levelgen, preset
    )

local create_deep_sampler =
    dofile(modpath .. "/adapter/deep_sampler.lua")

local translate =
    dofile(modpath .. "/adapter/translation.lua")(materials)

local size = 80
local y_offset = 64

local min_y = preset.min_y - y_offset
local max_y = min_y + preset.height - 1
local deep_min_y = -2048
local deep_transition = 64

local air = core.get_content_id("air")
local foundation = core.get_content_id("nodes_nature:granite")
local limestone = core.get_content_id("nodes_nature:limestone")
local coquina = core.get_content_id("nodes_nature:coquina")

local coquina_min_y = 51

local function underground_density(x, y, z)
    local upper_weight = math.max(0, math.min(1,
        (min_y - y) / deep_transition
    ))

    local lower_weight = math.max(0, math.min(1,
        (y - deep_min_y) / deep_transition
    ))

    local weight = math.min(upper_weight, lower_weight)

    if weight == 0 then
        return 1.0
    end

    local density = deep_density(x, y, z)

    return density * weight + 1.0 * (1.0 - weight)
end

local data = {}
local p2data = {}

core.register_on_generated(function(vm, minp, maxp, blockseed)
    assert(maxp.x - minp.x + 1 == size)
    assert(maxp.y - minp.y + 1 == size)
    assert(maxp.z - minp.z + 1 == size)

    local emin, emax = vm:get_emerged_area()

    local area = VoxelArea:new({
        MinEdge = emin,
        MaxEdge = emax,
    })

    vm:get_data(data)
    vm:get_param2_data(p2data)

    local generated = {}
    local param2s = {}
    local structuremask = {}
    local biomes = {}

    local deep_sample

    if minp.y < min_y and maxp.y >= deep_min_y then
        deep_sample = create_deep_sampler(
            underground_density,
            {
                x = minp.x,
                y = math.max(minp.y, deep_min_y),
                z = minp.z,
            },
            {
                x = maxp.x,
                y = math.min(maxp.y, min_y - 1),
                z = maxp.z,
            }
        )
    end

    if maxp.y >= min_y and minp.y <= max_y then
        levelgen.generate_biomes_at_block(
            preset,
            biomes,
            minp.x / 16,
            preset.min_y / 16,
            minp.z / 16,
            size / 16,
            preset.height / 16
        )

        local function index(x, y, z)
            return area:index(
                minp.x + x,
                minp.y + y,
                maxp.z - z
            )
        end

        assert(terrain:generate(
            minp.x,
            minp.y + y_offset,
            -maxp.z - 1,
            generated,
            param2s,
            structuremask,
            index,
            biomes
        ))
    end

    for z = minp.z, maxp.z do
        for y = minp.y, maxp.y do
            local vi = area:index(minp.x, y, z)

            for x = minp.x, maxp.x do
                if y < deep_min_y then
                    data[vi] = foundation
                elseif y < min_y then
                    if deep_sample(x, y, z) < 0 then
                        data[vi] = air
                    else
                        data[vi] = foundation
                    end
                elseif y > max_y then
                    data[vi] = air
                else
                    local cid = generated[vi]

                    assert(cid ~= nil,
                        "Missing generated geographical material")

                    local material = translate(cid)

                    if material == limestone
                        and y >= coquina_min_y then
                        material = coquina
                    end

                    data[vi] = material
                end

                p2data[vi] = 0
                vi = vi + 1
            end
        end
    end

    vm:set_data(data)
    vm:set_param2_data(p2data)

    -- Apply Exile's registered surface geological deposits.
    if maxp.y >= min_y and minp.y <= max_y then
        local ore_minp = {
            x = minp.x,
            y = math.max(minp.y, min_y),
            z = minp.z,
        }

        local ore_maxp = {
            x = maxp.x,
            y = math.min(maxp.y, max_y),
            z = maxp.z,
        }

        core.generate_ores(vm, ore_minp, ore_maxp)
    end

    vm:set_lighting({day = 0, night = 0}, minp, maxp)
    vm:calc_lighting(minp, maxp)
    vm:update_liquids()

    core.log("action",
        "[exile_mapgen] Generated terrain at "
        .. core.pos_to_string(minp))
end)

core.log("action",
    "[exile_mapgen] Live geographical generator initialized")
