-- Profile deterministic underground network operations.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(preset, network)
    local iterations = 256

    local factory = preset.factory(
        "exile_levelgen:deep_network_v1"
    ):fork_positional()

    local function measure(name, operation)
        collectgarbage("collect")

        local started = core.get_us_time()

        for i = 1, iterations do
            operation(i)
        end

        local elapsed =
            (core.get_us_time() - started) / 1000

        core.log("action", string.format(
            "[exile_deep_network_profile] "
            .. "%s; Operations=%d; "
            .. "Total=%.3f ms; Per operation=%.6f ms",
            name, iterations, elapsed,
            elapsed / iterations
        ))
    end

    measure("Named RNG creation", function(i)
        factory("profile:" .. i)
    end)

    measure("Named RNG and four draws", function(i)
        local rng = factory("profile:" .. i)

        rng:next_within(65)
        rng:next_within(65)
        rng:next_within(65)
        rng:next_within(5)
    end)

    measure("Junction generation", function(i)
        network.junction(i - 128, 0, 0)
    end)

    measure("Connection selection", function(i)
        local x = i - 128
        network.connection(x, 0, 0, x + 1, 0)
    end)

    measure("Connection enumeration", function(i)
        network.connections(i - 128, 0, 0)
    end)
end
