-- Sample original Voluntary Exile deep terrain density.
-- No world nodes are generated.

return function(density)
    local depths = {
        -256,
        -512,
        -1024,
        -1536,
        -2048,
    }

    for _, depth in ipairs(depths) do
        local solid = 0
        local void = 0

        for x = -24, 22, 2 do
            for y = depth - 24, depth + 22, 2 do
                for z = -24, 22, 2 do
                    local value = density(x, y, z)

                    assert(value == value)
                    assert(math.abs(value) < math.huge)

                    if value < 0 then
                        void = void + 1
                    else
                        solid = solid + 1
                    end
                end
            end
        end

        local total = solid + void

        core.log("action", string.format(
            "[exile_deep_volume] Y=%d; "
            .. "Solid=%d; Void=%d; Void ratio=%.2f%%",
            depth,
            solid,
            void,
            100 * void / total
        ))
    end

    core.log("action",
        "[exile_deep_volume] Deep volume sampling completed")
end
