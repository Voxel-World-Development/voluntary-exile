-- Voluntary Exile deep terrain boundary transitions.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(density, min_y, deep_min_y, transition)
    return function(x, y, z)
        local upper_weight = math.max(0, math.min(1,
            (min_y - y) / transition
        ))

        local lower_weight = math.max(0, math.min(1,
            (y - deep_min_y) / transition
        ))

        local weight = math.min(
            upper_weight, lower_weight
        )

        if weight == 0 then
            return 1.0
        end

        return density(x, y, z) * weight
            + 1.0 * (1.0 - weight)
    end
end
