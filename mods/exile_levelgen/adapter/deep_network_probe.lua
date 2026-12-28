-- Verify deterministic underground network mathematics.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(network)
    local first = -4
    local last = 3

    local total_junctions = 0
    local total_edges = 0
    local total_groups = 0
    local total_loops = 0
    local total_bridges = 0

    local fingerprint = {}
    local started = core.get_us_time()

    local function equal_junction(a, b)
        return a.id == b.id
            and a.cx == b.cx
            and a.cy == b.cy
            and a.cz == b.cz
            and a.x == b.x
            and a.y == b.y
            and a.z == b.z
            and a.radius == b.radius
    end

    local function verify_edge(ax, cy, az, bx, bz)
        local a = network.connection(
            ax, cy, az, bx, bz
        )

        local b = network.connection(
            bx, cy, bz, ax, az
        )

        assert((a == nil) == (b == nil))

        if a then
            assert(a.id == b.id)
            assert(equal_junction(a.a, b.a))
            assert(equal_junction(a.b, b.b))
        end

        return a
    end

    for cy = 0, network.layers - 1 do
        local junctions = {}
        local adjacency = {}
        local edges = 0
        local groups = 0
        local loops = 0
        local bridges = 0

        for cx = first, last do
            for cz = first, last do
                local a = network.junction(cx, cy, cz)
                local b = network.junction(cx, cy, cz)

                assert(equal_junction(a, b))

                assert(a.x >= cx * network.cell_size + 32)
                assert(a.x <= cx * network.cell_size + 96)

                assert(a.z >= cz * network.cell_size + 32)
                assert(a.z <= cz * network.cell_size + 96)

                local base_y = network.min_y
                    + cy * network.cell_size

                assert(a.y >= base_y + 32)
                assert(a.y <= base_y + 96)
                assert(a.radius >= 6 and a.radius <= 10)

                assert(not junctions[a.id])

                junctions[a.id] = a
                adjacency[a.id] = {}

                fingerprint[#fingerprint + 1] =
                    string.format("%s:%d,%d,%d:%d",
                        a.id, a.x, a.y, a.z, a.radius)

                total_junctions = total_junctions + 1
            end
        end

        local function add_edge(ax, az, bx, bz)
            local edge = verify_edge(
                ax, cy, az, bx, bz
            )

            if not edge then
                return
            end

            local a = edge.a.id
            local b = edge.b.id

            assert(junctions[a] and junctions[b])

            adjacency[a][#adjacency[a] + 1] = b
            adjacency[b][#adjacency[b] + 1] = a

            fingerprint[#fingerprint + 1] = edge.id

            edges = edges + 1
        end

        for cx = first, last do
            for cz = first, last do
                if cx < last then
                    add_edge(cx, cz, cx + 1, cz)
                end

                if cz < last then
                    add_edge(cx, cz, cx, cz + 1)
                end
            end
        end

        for cx = first, last, 2 do
            for cz = first, last, 2 do
                local count = 0

                local sides = {
                    {cx, cz, cx + 1, cz},
                    {cx, cz + 1, cx + 1, cz + 1},
                    {cx, cz, cx, cz + 1},
                    {cx + 1, cz, cx + 1, cz + 1},
                }

                for _, side in ipairs(sides) do
                    if verify_edge(
                        side[1], cy, side[2],
                        side[3], side[4]
                    ) then
                        count = count + 1
                    end
                end

                assert(count == 3 or count == 4)

                groups = groups + 1

                if count == 4 then
                    loops = loops + 1
                end

                if cx + 2 <= last then
                    local count_x = 0

                    for lane = 0, 1 do
                        if verify_edge(
                            cx + 1, cy, cz + lane,
                            cx + 2, cz + lane
                        ) then
                            count_x = count_x + 1
                        end
                    end

                    assert(count_x == 1)
                    bridges = bridges + count_x
                end

                if cz + 2 <= last then
                    local count_z = 0

                    for lane = 0, 1 do
                        if verify_edge(
                            cx + lane, cy, cz + 1,
                            cx + lane, cz + 2
                        ) then
                            count_z = count_z + 1
                        end
                    end

                    assert(count_z == 1)
                    bridges = bridges + count_z
                end
            end
        end

        -- Verify connectivity of the complete layer.
        local start = network.junction(first, cy, first).id
        local visited = {[start] = true}
        local queue = {start}
        local head = 1

        while head <= #queue do
            local current = queue[head]
            head = head + 1

            for _, neighbor in ipairs(adjacency[current]) do
                if not visited[neighbor] then
                    visited[neighbor] = true
                    queue[#queue + 1] = neighbor
                end
            end
        end

        local expected = (last - first + 1) ^ 2

        assert(#queue == expected)
        assert(edges == groups * 3 + loops + bridges)

        total_edges = total_edges + edges
        total_groups = total_groups + groups
        total_loops = total_loops + loops
        total_bridges = total_bridges + bridges

        core.log("action", string.format(
            "[exile_deep_network] Layer=%d; "
            .. "Junctions=%d; Edges=%d; Groups=%d; "
            .. "Group loops=%d; Bridges=%d; Connected=%d",
            cy, expected, edges, groups,
            loops, bridges, #queue
        ))
    end

    local elapsed =
        (core.get_us_time() - started) / 1000

    core.log("action", string.format(
        "[exile_deep_network] Verification completed; "
        .. "Layers=%d; Junctions=%d; Edges=%d; "
        .. "Groups=%d; Group loops=%d; Bridges=%d; "
        .. "Elapsed=%.2f ms",
        network.layers, total_junctions, total_edges,
        total_groups, total_loops, total_bridges, elapsed
    ))

    core.log("action",
        "[exile_deep_network] Fingerprint="
        .. core.sha1(table.concat(fingerprint, "\n"))
    )
end
