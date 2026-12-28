-- Verify underground junction chamber geometry.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(network, geometry, analyze)
    local expected = {
        [6] = 925,
        [7] = 1419,
        [8] = 2109,
        [9] = 3071,
        [10] = 4169,
    }

    local counts = {}
    local started = core.get_us_time()

    -- Verify every supported chamber radius.

    for radius = 6, 10 do
        local shape = geometry.chamber({
            id = "test:" .. radius,
            x = 0,
            y = 0,
            z = 0,
            radius = radius,
        })

        local size = radius * 2 + 1
        local void = {}
        local count = 0
        local index = 0

        for z = -radius, radius do
            for y = -radius, radius do
                for x = -radius, radius do
                    index = index + 1

                    if geometry.contains(
                        shape, x, y, z
                    ) then
                        void[index] = true
                        count = count + 1
                    end
                end
            end
        end

        assert(count == expected[radius])

        assert(geometry.contains(shape, 0, 0, 0))

        assert(geometry.contains(
            shape, radius, 0, 0
        ))

        assert(not geometry.contains(
            shape, radius + 1, 0, 0
        ))

        local result = analyze(
            void, size, size, size
        )

        assert(result.void == count)
        assert(result.components == 1)
        assert(result.largest == count)

        counts[radius] = count

        core.log("action", string.format(
            "[exile_deep_chamber] "
            .. "Radius=%d; Voxels=%d; "
            .. "Components=%d; Connected=%d",
            radius, count,
            result.components, result.largest
        ))
    end

    -- Verify geographical chamber containment.

    local chambers = 0
    local total_voxels = 0
    local fingerprint = {}

    local size = network.cell_size

    for cy = 0, network.layers - 1 do
        for cx = -4, 3 do
            for cz = -4, 3 do
                local junction =
                    network.junction(cx, cy, cz)

                local shape =
                    geometry.chamber(junction)

                local minimum = {
                    x = cx * size,
                    y = network.min_y + cy * size,
                    z = cz * size,
                }

                local maximum = {
                    x = minimum.x + size - 1,
                    y = minimum.y + size - 1,
                    z = minimum.z + size - 1,
                }

                for _, axis in ipairs(
                    {"x", "y", "z"}
                ) do
                    assert(
                        shape.min[axis]
                        >= minimum[axis]
                    )

                    assert(
                        shape.max[axis]
                        <= maximum[axis]
                    )

                    assert(
                        shape.min[axis]
                        == shape[axis] - shape.radius
                    )

                    assert(
                        shape.max[axis]
                        == shape[axis] + shape.radius
                    )
                end

                assert(geometry.contains(
                    shape,
                    junction.x,
                    junction.y,
                    junction.z
                ))

                chambers = chambers + 1

                total_voxels = total_voxels
                    + counts[shape.radius]

                fingerprint[#fingerprint + 1] =
                    string.format(
                        "%s:%d,%d,%d:%d:%d",
                        shape.id,
                        shape.x, shape.y, shape.z,
                        shape.radius,
                        counts[shape.radius]
                    )
            end
        end
    end

    assert(chambers == network.layers * 64)

    local elapsed =
        (core.get_us_time() - started) / 1000

    core.log("action", string.format(
        "[exile_deep_chamber] "
        .. "Verification completed; "
        .. "Chambers=%d; Voxels=%d; "
        .. "Elapsed=%.2f ms",
        chambers, total_voxels, elapsed
    ))

    core.log("action",
        "[exile_deep_chamber] Fingerprint="
        .. core.sha1(table.concat(fingerprint, "\n"))
    )
end
