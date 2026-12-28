-- Measure extended underground geographical connectivity.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(density, create_sampler, analyze, min_y)
    local size = 80
    local half = size / 2
    local deep_min_y = -2048
    local transition = 64

    local depths = {
        -160,
        -256,
        -512,
        -768,
        -1024,
        -1536,
        -1920,
        -2016,
    }

    local function underground_density(x, y, z)
        local upper_weight = math.max(0, math.min(1,
            (min_y - y) / transition
        ))

        local lower_weight = math.max(0, math.min(1,
            (y - deep_min_y) / transition
        ))

        local weight = math.min(
            upper_weight, lower_weight
        )

        if weight == 0 then
            return 1.0
        end

        return density(x, y, z) * weight
            + 1.0 * (1.0 - weight)
    end

    core.log("action",
        "[exile_deep_connectivity] Beginning baseline")

    for _, depth in ipairs(depths) do
        local minp = {
            x = -half,
            y = depth - half,
            z = -half,
        }

        local maxp = {
            x = half - 1,
            y = depth + half - 1,
            z = half - 1,
        }

        local start = core.get_us_time()

        local sample = create_sampler(
            underground_density, minp, maxp
        )

        local void = {}
        local index = 0

        for z = minp.z, maxp.z do
            for y = minp.y, maxp.y do
                for x = minp.x, maxp.x do
                    index = index + 1

                    if y >= deep_min_y and y < min_y then
                        if sample(x, y, z) < 0 then
                            void[index] = true
                        end
                    end
                end
            end
        end

        local sampling_elapsed =
            (core.get_us_time() - start) / 1000

        local analysis_start = core.get_us_time()

        local result = analyze(
            void, size, size, size
        )

        local analysis_elapsed =
            (core.get_us_time() - analysis_start) / 1000

        assert(index == size * size * size)
        assert(result.volume == index)
        assert(result.largest <= result.void)
        assert(result.components ==
            result.enclosed + result.boundary_components)

        local void_ratio =
            100 * result.void / result.volume

        local largest_ratio = 0

        if result.void > 0 then
            largest_ratio =
                100 * result.largest / result.void
        end

        core.log("action", string.format(
            "[exile_deep_connectivity] Y=%d; "
            .. "Void=%d/%d (%.4f%%); "
            .. "Components=%d; "
            .. "Largest=%d (%.4f%% of void); "
            .. "Enclosed=%d; Small enclosed=%d; "
            .. "Boundary components=%d; "
            .. "Sampling=%.2f ms; Analysis=%.2f ms",
            depth,
            result.void,
            result.volume,
            void_ratio,
            result.components,
            result.largest,
            largest_ratio,
            result.enclosed,
            result.small_enclosed,
            result.boundary_components,
            sampling_elapsed,
            analysis_elapsed
        ))
    end

    core.log("action",
        "[exile_deep_connectivity] Baseline completed")
end
