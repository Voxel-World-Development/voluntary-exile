-- Voluntary Exile interpolated deep terrain sampling.
-- SPDX-License-Identifier: GPL-3.0-or-later

local step = 4

local function lerp(a, b, t)
    return a + (b - a) * t
end

return function(density, minp, maxp)
    local x0 = math.floor(minp.x / step) * step
    local y0 = math.floor(minp.y / step) * step
    local z0 = math.floor(minp.z / step) * step

    local nx = math.floor((maxp.x - x0) / step) + 2
    local ny = math.floor((maxp.y - y0) / step) + 2
    local nz = math.floor((maxp.z - z0) / step) + 2

    local samples = {}

    local function index(x, y, z)
        return (z * ny + y) * nx + x + 1
    end

    -- Sample a globally aligned three-dimensional grid.

    for z = 0, nz - 1 do
        for y = 0, ny - 1 do
            for x = 0, nx - 1 do
                samples[index(x, y, z)] = density(
                    x0 + x * step,
                    y0 + y * step,
                    z0 + z * step
                )
            end
        end
    end

    -- Interpolate density between neighboring samples.

    return function(x, y, z)
        local gx = (x - x0) / step
        local gy = (y - y0) / step
        local gz = (z - z0) / step

        local ix = math.floor(gx)
        local iy = math.floor(gy)
        local iz = math.floor(gz)

        local tx = gx - ix
        local ty = gy - iy
        local tz = gz - iz

        local a = lerp(
            samples[index(ix, iy, iz)],
            samples[index(ix + 1, iy, iz)],
            tx
        )

        local b = lerp(
            samples[index(ix, iy + 1, iz)],
            samples[index(ix + 1, iy + 1, iz)],
            tx
        )

        local c = lerp(
            samples[index(ix, iy, iz + 1)],
            samples[index(ix + 1, iy, iz + 1)],
            tx
        )

        local d = lerp(
            samples[index(ix, iy + 1, iz + 1)],
            samples[index(ix + 1, iy + 1, iz + 1)],
            tx
        )

        return lerp(
            lerp(a, b, ty),
            lerp(c, d, ty),
            tz
        )
    end
end
