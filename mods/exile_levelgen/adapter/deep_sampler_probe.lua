-- Verify interpolated deep terrain sampling.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(density, create_sampler)
    local minp = {x = -24, y = -280, z = -24}
    local maxp = {x = 23, y = -233, z = 23}

    local sample = create_sampler(density, minp, maxp)
    local repeat_sample = create_sampler(density, minp, maxp)

    local adjacent = create_sampler(
        density,
        {x = 20, y = -280, z = -24},
        {x = 67, y = -233, z = 23}
    )

    local total = 0
    local exact_void = 0
    local sampled_void = 0
    local disagreement = 0
    local error_sum = 0
    local max_error = 0
    local grid_checks = 0
    local continuity_checks = 0

    for z = minp.z, maxp.z do
        for y = minp.y, maxp.y do
            for x = minp.x, maxp.x do
                local exact = density(x, y, z)
                local value = sample(x, y, z)
                local err = math.abs(exact - value)

                assert(value == value)
                assert(math.abs(value) < math.huge)
                assert(value == repeat_sample(x, y, z),
                    "Reproducibility failure")

                if x % 4 == 0
                    and y % 4 == 0
                    and z % 4 == 0 then
                    assert(err < 1e-12,
                        "Grid exactness failure")

                    grid_checks = grid_checks + 1
                end

                if x >= 20 then
                    assert(value == adjacent(x, y, z),
                        "Sampling continuity failure")

                    continuity_checks =
                        continuity_checks + 1
                end

                if exact < 0 then
                    exact_void = exact_void + 1
                end

                if value < 0 then
                    sampled_void = sampled_void + 1
                end

                if (exact < 0) ~= (value < 0) then
                    disagreement = disagreement + 1
                end

                error_sum = error_sum + err
                max_error = math.max(max_error, err)
                total = total + 1
            end
        end
    end

    core.log("action", string.format(
        "[exile_deep_sampler] Nodes tested: %d",
        total
    ))

    core.log("action", string.format(
        "[exile_deep_sampler] Grid checks: %d; "
        .. "Continuity checks: %d",
        grid_checks, continuity_checks
    ))

    core.log("action", string.format(
        "[exile_deep_sampler] Exact void: %.4f%%; "
        .. "Interpolated void: %.4f%%",
        100 * exact_void / total,
        100 * sampled_void / total
    ))

    core.log("action", string.format(
        "[exile_deep_sampler] Disagreement: %.4f%%; "
        .. "Mean error: %.8f; Maximum error: %.8f",
        100 * disagreement / total,
        error_sum / total,
        max_error
    ))

    core.log("action",
        "[exile_deep_sampler] All assertions passed")
end
