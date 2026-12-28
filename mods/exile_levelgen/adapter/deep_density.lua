-- Original Voluntary Exile deep terrain density.
-- Uses the upstream geographical noise library.

return function(levelgen, preset)
    local make_noise = levelgen.make_normal_noise

    local chamber = make_noise(
        preset.factory("exile_levelgen:deep_chamber_v1"),
        -6,
        {1.0, 1.0, 0.5},
        true
    )

    local tunnel_a = make_noise(
        preset.factory("exile_levelgen:deep_tunnel_a_v1"),
        -5,
        {1.0, 0.5},
        true
    )

    local tunnel_b = make_noise(
        preset.factory("exile_levelgen:deep_tunnel_b_v1"),
        -5,
        {1.0, 0.5},
        true
    )

    return function(x, y, z)
        local cavern_density =
            0.28 - chamber(x, y, z)

        local tunnel_density = math.max(
            math.abs(tunnel_a(x, y, z)),
            math.abs(tunnel_b(x, y, z))
        ) - 0.07

        return math.min(
            cavern_density,
            tunnel_density
        )
    end
end
