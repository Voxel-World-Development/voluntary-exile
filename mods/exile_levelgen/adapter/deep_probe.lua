-- Experimental sampling of deep geographical noise.
-- This experiment does not generate or modify world nodes.

return function(preset)
    local depths = {
        -96,
        -120,
        -128,
        -129,
        -256,
        -512,
        -1024,
        -1536,
        -2048,
    }

    local noise = preset.noises.cave_cheese

    assert(noise)

    local function finite(value)
        return type(value) == "number"
            and value == value
            and math.abs(value) < math.huge
    end

    core.log("action",
        "[exile_deep_probe] Beginning deep noise sampling")

    for _, luanti_y in ipairs(depths) do
        local y = luanti_y + 64

        local noise_min = math.huge
        local noise_max = -math.huge
        local density_min = math.huge
        local density_max = -math.huge

        local negative_density = 0
        local samples = 0

        for x = -64, 56, 8 do
            for z = -64, 56, 8 do
                local raw = noise(x, y * 2 / 3, z)

                local density =
                    preset.final_density(x, y, z, nil)

                assert(finite(raw))
                assert(finite(density))

                noise_min = math.min(noise_min, raw)
                noise_max = math.max(noise_max, raw)

                density_min = math.min(
                    density_min, density
                )

                density_max = math.max(
                    density_max, density
                )

                if density < 0 then
                    negative_density =
                        negative_density + 1
                end

                samples = samples + 1
            end
        end

        core.log("action", string.format(
            "[exile_deep_probe] Luanti Y=%d; MC Y=%d; "
            .. "Noise=[%.6f, %.6f]; "
            .. "Density=[%.6f, %.6f]; "
            .. "Negative density=%d/%d",
            luanti_y,
            y,
            noise_min,
            noise_max,
            density_min,
            density_max,
            negative_density,
            samples
        ))
    end

    core.log("action",
        "[exile_deep_probe] Deep noise sampling completed")
end
