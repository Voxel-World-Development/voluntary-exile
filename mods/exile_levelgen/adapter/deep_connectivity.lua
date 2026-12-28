-- Voluntary Exile underground connectivity analysis.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(void, nx, ny, nz)
    local plane = nx * ny
    local volume = plane * nz

    local visited = {}
    local queue = {}

    local result = {
        volume = volume,
        void = 0,
        components = 0,
        largest = 0,
        enclosed = 0,
        small_enclosed = 0,
        boundary_components = 0,
    }

    local function enqueue(index)
        if void[index] and not visited[index] then
            visited[index] = true
            queue[#queue + 1] = index
        end
    end

    for i = 1, volume do
        if void[i] then
            result.void = result.void + 1
        end

        if void[i] and not visited[i] then
            queue = {}
            enqueue(i)

            local head = 1
            local touches_boundary = false

            while head <= #queue do
                local index = queue[head]
                local offset = index - 1

                local x = offset % nx
                local y = math.floor(offset / nx) % ny
                local z = math.floor(offset / plane)

                if x == 0 or x == nx - 1
                    or y == 0 or y == ny - 1
                    or z == 0 or z == nz - 1 then
                    touches_boundary = true
                end

                if x > 0 then
                    enqueue(index - 1)
                end

                if x < nx - 1 then
                    enqueue(index + 1)
                end

                if y > 0 then
                    enqueue(index - nx)
                end

                if y < ny - 1 then
                    enqueue(index + nx)
                end

                if z > 0 then
                    enqueue(index - plane)
                end

                if z < nz - 1 then
                    enqueue(index + plane)
                end

                head = head + 1
            end

            local count = #queue

            result.components = result.components + 1
            result.largest = math.max(
                result.largest, count
            )

            if touches_boundary then
                result.boundary_components =
                    result.boundary_components + 1
            else
                result.enclosed = result.enclosed + 1

                if count <= 64 then
                    result.small_enclosed =
                        result.small_enclosed + 1
                end
            end
        end
    end

    return result
end
