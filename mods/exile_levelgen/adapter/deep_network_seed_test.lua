-- Verify underground network enumeration and seed precision.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(levelgen, preset, create_network)
    local function fingerprint(network)
        local parts = {}
        local junctions = 0

        for cy = 0, network.layers - 1 do
            for cx = -2, 1 do
                for cz = -2, 1 do
                    local j = network.junction(cx, cy, cz)

                    parts[#parts + 1] = string.format(
                        "%s:%d,%d,%d:%d",
                        j.id, j.x, j.y, j.z, j.radius
                    )

                    local expected = {}

                    local neighbors = {
                        {cx - 1, cz},
                        {cx + 1, cz},
                        {cx, cz - 1},
                        {cx, cz + 1},
                    }

                    for _, neighbor in ipairs(neighbors) do
                        local edge = network.connection(
                            cx, cy, cz,
                            neighbor[1], neighbor[2]
                        )

                        if edge then
                            expected[edge.id] = true
                        end
                    end

                    local actual = network.connections(
                        cx, cy, cz
                    )

                    local ids = {}

                    for _, edge in ipairs(actual) do
                        assert(expected[edge.id],
                            "Unexpected or duplicate edge")

                        expected[edge.id] = nil

                        assert(edge.a.id == j.id
                            or edge.b.id == j.id)

                        ids[#ids + 1] = edge.id
                    end

                    assert(next(expected) == nil,
                        "Missing connection")

                    table.sort(ids)

                    for _, id in ipairs(ids) do
                        parts[#parts + 1] = id
                    end

                    junctions = junctions + 1
                end
            end
        end

        return core.sha1(table.concat(parts, "\n")),
            junctions
    end

    local function make_network(seed_text)
        local seed = levelgen.ull(0, 0)

        assert(levelgen.stringtoull(seed, seed_text))

        local parsed = levelgen.tostringull(seed)

        if parsed == "" then
            parsed = "0"
        end

        assert(parsed == seed_text,
            "Seed precision mismatch")

        local seed_preset =
            levelgen.make_overworld_preset(seed, false)

        return create_network(seed_preset)
    end

    local reference, junctions =
        fingerprint(create_network(preset))

    local seeds = {
        "0",
        "1",
        "9007199254740992",
        "9007199254740993",
    }

    local seen = {}

    for _, seed_text in ipairs(seeds) do
        local first, count =
            fingerprint(make_network(seed_text))

        local second =
            fingerprint(make_network(seed_text))

        assert(first == second,
            "Network reproducibility failure")

        assert(count == junctions)

        assert(not seen[first],
            "Identical networks for different seeds")

        seen[first] = seed_text

        if seed_text == "0" then
            assert(first == reference)
        end

        core.log("action", string.format(
            "[exile_deep_network_seed] Seed=%s; "
            .. "Junctions=%d; Fingerprint=%s; "
            .. "Reproducible=true",
            seed_text, count, first
        ))
    end

    core.log("action",
        "[exile_deep_network_seed] "
        .. "Enumeration and seed verification passed")
end
