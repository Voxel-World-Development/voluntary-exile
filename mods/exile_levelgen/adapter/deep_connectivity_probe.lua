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

    local offsets = {
        -512,
        0,
        512,
    }

    local modpath = core.get_modpath("exile_levelgen")

    local underground_density =
        dofile(modpath .. "/adapter/deep_transition.lua")(
            density,
            min_y,
            deep_min_y,
            transition
        )

    local function measure(cx, depth, cz)
        local minp = {
            x = cx - half,
            y = depth - half,
            z = cz - half,
        }

        local maxp = {
            x = cx + half - 1,
            y = depth + half - 1,
            z = cz + half - 1,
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
            "[exile_deep_connectivity] "
            .. "X=%d; Y=%d; Z=%d; "
            .. "Void=%d/%d (%.4f%%); "
            .. "Components=%d; "
            .. "Largest=%d (%.4f%% of void); "
            .. "Enclosed=%d; Small enclosed=%d; "
            .. "Boundary components=%d; "
            .. "Sampling=%.2f ms; Analysis=%.2f ms",
            cx,
            depth,
            cz,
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

        return result, void_ratio, largest_ratio
    end

    core.log("action",
        "[exile_deep_connectivity] Beginning expanded baseline")

    local total_samples = 0
    local total_nodes = 0
    local total_start = core.get_us_time()

    for _, depth in ipairs(depths) do
        local samples = 0
        local nonempty = 0

        local void_min = math.huge
        local void_max = 0
        local void_sum = 0

        local connectivity_min = math.huge
        local connectivity_max = 0
        local connectivity_sum = 0

        local components_sum = 0
        local enclosed_sum = 0
        local small_enclosed_sum = 0
        local boundary_sum = 0

        for _, cx in ipairs(offsets) do
            for _, cz in ipairs(offsets) do
                local result, void_ratio, largest_ratio =
                    measure(cx, depth, cz)

                samples = samples + 1
                total_samples = total_samples + 1
                total_nodes = total_nodes + result.volume

                void_min = math.min(void_min, void_ratio)
                void_max = math.max(void_max, void_ratio)
                void_sum = void_sum + void_ratio

                if result.void > 0 then
                    nonempty = nonempty + 1

                    connectivity_min = math.min(
                        connectivity_min, largest_ratio
                    )

                    connectivity_max = math.max(
                        connectivity_max, largest_ratio
                    )

                    connectivity_sum =
                        connectivity_sum + largest_ratio
                end

                components_sum =
                    components_sum + result.components

                enclosed_sum =
                    enclosed_sum + result.enclosed

                small_enclosed_sum =
                    small_enclosed_sum + result.small_enclosed

                boundary_sum =
                    boundary_sum + result.boundary_components
            end
        end

        assert(samples == #offsets * #offsets)
        assert(components_sum == enclosed_sum + boundary_sum)

        local connectivity_summary = "N/A"

        if nonempty > 0 then
            connectivity_summary = string.format(
                "Min=%.4f%%; Mean=%.4f%%; Max=%.4f%%",
                connectivity_min,
                connectivity_sum / nonempty,
                connectivity_max
            )
        end

        core.log("action", string.format(
            "[exile_deep_connectivity_summary] "
            .. "Y=%d; Samples=%d; Nonempty=%d; "
            .. "Void: Min=%.4f%%; Mean=%.4f%%; Max=%.4f%%; "
            .. "Connectivity: %s; "
            .. "Mean components=%.2f; "
            .. "Mean enclosed=%.2f; "
            .. "Mean small enclosed=%.2f; "
            .. "Mean boundary components=%.2f",
            depth,
            samples,
            nonempty,
            void_min,
            void_sum / samples,
            void_max,
            connectivity_summary,
            components_sum / samples,
            enclosed_sum / samples,
            small_enclosed_sum / samples,
            boundary_sum / samples
        ))
    end

    assert(total_samples ==
        #depths * #offsets * #offsets)

    assert(total_nodes ==
        total_samples * size * size * size)

    local total_elapsed =
        (core.get_us_time() - total_start) / 1000

    core.log("action", string.format(
        "[exile_deep_connectivity_summary] "
        .. "Baseline completed; Samples=%d; "
        .. "Nodes=%d; Elapsed=%.2f ms",
        total_samples,
        total_nodes,
        total_elapsed
    ))
end
