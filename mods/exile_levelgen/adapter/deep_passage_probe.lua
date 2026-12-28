-- Verify deterministic underground passage geometry.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(network, geometry)
    local first = -4
    local last = 3
    local subdivisions = 32
    local tolerance = 0.0000001

    local passages = 0
    local samples = 0
    local curved = 0
    local total_length = 0
    local total_direct = 0
    local max_deviation = 0

    local fingerprint = {}
    local started = core.get_us_time()

    local function equal_point(a, b)
        return a.x == b.x
            and a.y == b.y
            and a.z == b.z
    end

    local function distance(a, b)
        local dx = a.x - b.x
        local dy = a.y - b.y
        local dz = a.z - b.z

        return math.sqrt(
            dx * dx + dy * dy + dz * dz
        )
    end

    local function equal_curve(a, b)
        return a.id == b.id
            and a.radius == b.radius
            and equal_point(a.a, b.a)
            and equal_point(a.b, b.b)
            and equal_point(a.c1, b.c1)
            and equal_point(a.c2, b.c2)
    end

    local function verify(ax, cy, az, bx, bz)
        local edge = network.connection(
            ax, cy, az, bx, bz
        )

        if not edge then
            return
        end

        local reverse = network.connection(
            bx, cy, bz, ax, az
        )

        assert(reverse)

        local curve = geometry.passage(edge)

        assert(equal_curve(
            curve, geometry.passage(edge)
        ))

        assert(equal_curve(
            curve, geometry.passage(reverse)
        ))

        assert(equal_point(
            geometry.evaluate(curve, 0), edge.a
        ))

        assert(equal_point(
            geometry.evaluate(curve, 1), edge.b
        ))

        local radius = curve.radius

        assert(radius >= geometry.min_radius)
        assert(radius <= geometry.max_radius)
        assert(radius == math.floor(radius))

        local size = network.cell_size

        local minimum = {
            x = math.min(ax, bx) * size,
            y = network.min_y + cy * size,
            z = math.min(az, bz) * size,
        }

        local maximum = {
            x = (math.max(ax, bx) + 1) * size - 1,
            y = network.min_y + (cy + 1) * size - 1,
            z = (math.max(az, bz) + 1) * size - 1,
        }

        local function verify_bounds(point)
            for _, axis in ipairs({"x", "y", "z"}) do
                assert(
                    point[axis] - radius
                    >= minimum[axis] - tolerance
                )

                assert(
                    point[axis] + radius
                    <= maximum[axis] + tolerance
                )
            end
        end

        -- The Bezier convex hull guarantees containment.
        verify_bounds(curve.a)
        verify_bounds(curve.b)
        verify_bounds(curve.c1)
        verify_bounds(curve.c2)

        local previous
        local length = 0
        local deviation = 0

        for i = 0, subdivisions do
            local t = i / subdivisions

            local point = geometry.evaluate(curve, t)

            verify_bounds(point)

            if previous then
                length = length
                    + distance(previous, point)
            end

            local straight = {
                x = curve.a.x
                    + (curve.b.x - curve.a.x) * t,

                y = curve.a.y
                    + (curve.b.y - curve.a.y) * t,

                z = curve.a.z
                    + (curve.b.z - curve.a.z) * t,
            }

            deviation = math.max(
                deviation, distance(point, straight)
            )

            previous = point
            samples = samples + 1
        end

        local direct = distance(curve.a, curve.b)

        assert(length + tolerance >= direct)

        if length > direct + tolerance then
            curved = curved + 1
        end

        total_length = total_length + length
        total_direct = total_direct + direct

        max_deviation = math.max(
            max_deviation, deviation
        )

        passages = passages + 1

        fingerprint[#fingerprint + 1] =
            string.format(
                "%s:%d:%.9f,%.9f,%.9f:%.9f,%.9f,%.9f",
                curve.id, radius,
                curve.c1.x, curve.c1.y, curve.c1.z,
                curve.c2.x, curve.c2.y, curve.c2.z
            )
    end

    for cy = 0, network.layers - 1 do
        for cx = first, last do
            for cz = first, last do
                if cx < last then
                    verify(cx, cy, cz, cx + 1, cz)
                end

                if cz < last then
                    verify(cx, cy, cz, cx, cz + 1)
                end
            end
        end
    end

    assert(passages > 0)
    assert(curved > 0)
    assert(samples == passages * (subdivisions + 1))

    local elapsed =
        (core.get_us_time() - started) / 1000

    core.log("action", string.format(
        "[exile_deep_passage] Verification completed; "
        .. "Passages=%d; Curved=%d; Samples=%d; "
        .. "Elapsed=%.2f ms",
        passages, curved, samples, elapsed
    ))

    core.log("action", string.format(
        "[exile_deep_passage] "
        .. "Total length=%.2f m; Direct length=%.2f m; "
        .. "Length ratio=%.6f; "
        .. "Maximum deviation=%.4f m",
        total_length, total_direct,
        total_length / total_direct,
        max_deviation
    ))

    core.log("action",
        "[exile_deep_passage] Fingerprint="
        .. core.sha1(table.concat(fingerprint, "\n"))
    )
end
