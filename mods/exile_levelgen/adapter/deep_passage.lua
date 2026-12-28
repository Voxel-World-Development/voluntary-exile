-- Voluntary Exile deterministic underground passage geometry.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(preset, network)
    local namespace = "exile_levelgen:deep_passage_v1"

    local factory =
        preset.factory(namespace):fork_positional()

    local displacement = 20
    local min_radius = 3
    local max_radius = 5

    local function clamp(value, minimum, maximum)
        return math.max(minimum, math.min(maximum, value))
    end

    local function control_point(a, b, t, rng, bounds)
        local function coordinate(axis)
            local value = a[axis]
                + (b[axis] - a[axis]) * t

            value = value
                + rng:next_within(displacement * 2 + 1)
                - displacement

            return clamp(
                value,
                bounds.min[axis],
                bounds.max[axis]
            )
        end

        return {
            x = coordinate("x"),
            y = coordinate("y"),
            z = coordinate("z"),
        }
    end

    local function passage(edge)
        local a = edge.a
        local b = edge.b

        assert(a.cy == b.cy)

        local rng = factory("passage:" .. edge.id)

        local radius = min_radius
            + rng:next_within(max_radius - min_radius + 1)

        local size = network.cell_size

        local bounds = {
            min = {
                x = math.min(a.cx, b.cx) * size + radius,
                y = network.min_y + a.cy * size + radius,
                z = math.min(a.cz, b.cz) * size + radius,
            },

            max = {
                x = (math.max(a.cx, b.cx) + 1)
                    * size - 1 - radius,

                y = network.min_y + (a.cy + 1)
                    * size - 1 - radius,

                z = (math.max(a.cz, b.cz) + 1)
                    * size - 1 - radius,
            },
        }

        local c1 = control_point(
            a, b, 1 / 3, rng, bounds
        )

        local c2 = control_point(
            a, b, 2 / 3, rng, bounds
        )

        return {
            id = edge.id,
            a = a,
            b = b,
            c1 = c1,
            c2 = c2,
            radius = radius,
        }
    end

    local function evaluate(curve, t)
        assert(t >= 0 and t <= 1)

        local u = 1 - t

        local w0 = u * u * u
        local w1 = 3 * u * u * t
        local w2 = 3 * u * t * t
        local w3 = t * t * t

        local function coordinate(axis)
            return w0 * curve.a[axis]
                + w1 * curve.c1[axis]
                + w2 * curve.c2[axis]
                + w3 * curve.b[axis]
        end

        return {
            x = coordinate("x"),
            y = coordinate("y"),
            z = coordinate("z"),
        }
    end

    return {
        passage = passage,
        evaluate = evaluate,

        displacement = displacement,
        min_radius = min_radius,
        max_radius = max_radius,
    }
end
