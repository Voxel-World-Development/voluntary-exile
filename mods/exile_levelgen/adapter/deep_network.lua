-- Voluntary Exile deterministic underground network.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(preset)
    local cell_size = 128
    local min_y = -1984
    local layers = 14

    local namespace = "exile_levelgen:deep_network_v1"

    local factory =
        preset.factory(namespace):fork_positional()

    local function key(x, y, z)
        return string.format("%d,%d,%d", x, y, z)
    end

    local function valid_layer(y)
        return y >= 0 and y < layers
            and y == math.floor(y)
    end

    local function junction(cx, cy, cz)
        assert(valid_layer(cy))

        local id = key(cx, cy, cz)
        local rng = factory("junction:" .. id)

        return {
            id = id,
            cx = cx,
            cy = cy,
            cz = cz,

            x = cx * cell_size + 64
                + rng:next_within(65) - 32,

            y = min_y + cy * cell_size + 64
                + rng:next_within(65) - 32,

            z = cz * cell_size + 64
                + rng:next_within(65) - 32,

            radius = 6 + rng:next_within(5),
        }
    end

    local function group_omission(gx, cy, gz)
        local rng = factory(
            "group:" .. key(gx, cy, gz)
        )

        if rng:next_within(100) < 35 then
            return 0
        end

        return 1 + rng:next_within(4)
    end

    local function connection(ax, cy, az, bx, bz)
        assert(valid_layer(cy))
        assert(math.abs(ax - bx)
            + math.abs(az - bz) == 1)

        -- Canonical endpoint ordering.
        if ax > bx or (ax == bx and az > bz) then
            ax, bx = bx, ax
            az, bz = bz, az
        end

        local agx = math.floor(ax / 2)
        local agz = math.floor(az / 2)
        local bgx = math.floor(bx / 2)
        local bgz = math.floor(bz / 2)

        if agx == bgx and agz == bgz then
            -- Internal sides of a horizontal group.
            local side

            if ax ~= bx then
                side = 1 + az % 2
            else
                side = 3 + ax % 2
            end

            if side == group_omission(agx, cy, agz) then
                return nil
            end
        else
            -- Select one connection across each
            -- shared boundary between groups.
            local axis
            local lane

            if ax ~= bx then
                axis = "x"
                lane = az % 2
            else
                axis = "z"
                lane = ax % 2
            end

            local rng = factory(
                "bridge:" .. axis .. ":"
                .. key(agx, cy, agz)
            )

            if lane ~= rng:next_within(2) then
                return nil
            end
        end

        local a = junction(ax, cy, az)
        local b = junction(bx, cy, bz)

        return {
            id = a.id .. "|" .. b.id,
            a = a,
            b = b,
        }
    end

    local function connections(cx, cy, cz)
        assert(valid_layer(cy))

        local result = {}

        local neighbors = {
            {cx - 1, cz},
            {cx + 1, cz},
            {cx, cz - 1},
            {cx, cz + 1},
        }

        for _, neighbor in ipairs(neighbors) do
            local edge = connection(
                cx, cy, cz,
                neighbor[1], neighbor[2]
            )

            if edge then
                result[#result + 1] = edge
            end
        end

        return result
    end

    return {
        cell_size = cell_size,
        min_y = min_y,
        max_y = min_y + layers * cell_size - 1,
        layers = layers,

        junction = junction,
        connection = connection,
        connections = connections,
    }
end
