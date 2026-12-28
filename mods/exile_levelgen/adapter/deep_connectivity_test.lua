-- Verify underground connectivity analysis.
-- SPDX-License-Identifier: GPL-3.0-or-later

return function(analyze)
    local size = 5
    local volume = size * size * size

    local function index(x, y, z)
        return (z * size + y) * size + x + 1
    end

    local function make_void(positions)
        local void = {}

        for _, pos in ipairs(positions) do
            void[index(pos[1], pos[2], pos[3])] = true
        end

        return void
    end

    local function check(name, void, expected)
        local result = analyze(void, size, size, size)

        assert(result.volume == volume)

        for key, value in pairs(expected) do
            assert(result[key] == value, string.format(
                "%s: %s expected %d, received %s",
                name, key, value, tostring(result[key])
            ))
        end

        assert(result.components ==
            result.enclosed + result.boundary_components)

        core.log("action",
            "[exile_deep_connectivity_test] Passed: "
            .. name)
    end

    check("Solid rock", {}, {
        void = 0,
        components = 0,
        largest = 0,
        enclosed = 0,
        small_enclosed = 0,
        boundary_components = 0,
    })

    local empty = {}

    for i = 1, volume do
        empty[i] = true
    end

    check("Entirely empty volume", empty, {
        void = 125,
        components = 1,
        largest = 125,
        enclosed = 0,
        small_enclosed = 0,
        boundary_components = 1,
    })

    check("Single enclosed cavity", make_void({
        {2, 2, 2},
    }), {
        void = 1,
        components = 1,
        largest = 1,
        enclosed = 1,
        small_enclosed = 1,
        boundary_components = 0,
    })

    check("Two separate cavities", make_void({
        {1, 1, 1},
        {3, 3, 3},
    }), {
        void = 2,
        components = 2,
        largest = 1,
        enclosed = 2,
        small_enclosed = 2,
        boundary_components = 0,
    })

    check("Diagonally touching cavities", make_void({
        {1, 1, 1},
        {2, 2, 1},
    }), {
        void = 2,
        components = 2,
        largest = 1,
        enclosed = 2,
        small_enclosed = 2,
        boundary_components = 0,
    })

    check("Connected passage", make_void({
        {1, 1, 1},
        {2, 1, 1},
        {2, 2, 1},
        {2, 2, 2},
        {3, 2, 2},
    }), {
        void = 5,
        components = 1,
        largest = 5,
        enclosed = 1,
        small_enclosed = 1,
        boundary_components = 0,
    })

    check("Boundary and enclosed cavities", make_void({
        {0, 1, 1},
        {1, 1, 1},
        {3, 3, 3},
    }), {
        void = 3,
        components = 2,
        largest = 2,
        enclosed = 1,
        small_enclosed = 1,
        boundary_components = 1,
    })

    core.log("action",
        "[exile_deep_connectivity_test] All assertions passed")
end
