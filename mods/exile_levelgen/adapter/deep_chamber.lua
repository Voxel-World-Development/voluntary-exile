-- Voluntary Exile underground junction chamber geometry.
-- SPDX-License-Identifier: GPL-3.0-or-later

local function chamber(junction)
    local radius = junction.radius

    assert(radius > 0)

    return {
        id = junction.id,

        x = junction.x,
        y = junction.y,
        z = junction.z,

        radius = radius,
        radius_squared = radius * radius,

        min = {
            x = math.ceil(junction.x - radius),
            y = math.ceil(junction.y - radius),
            z = math.ceil(junction.z - radius),
        },

        max = {
            x = math.floor(junction.x + radius),
            y = math.floor(junction.y + radius),
            z = math.floor(junction.z + radius),
        },
    }
end

local function contains(shape, x, y, z)
    local dx = x - shape.x
    local dy = y - shape.y
    local dz = z - shape.z

    return dx * dx + dy * dy + dz * dz
        <= shape.radius_squared
end

return {
    chamber = chamber,
    contains = contains,
}
