-- Internal geographical material registry.
-- These identifiers are independent of Luanti content IDs.

local materials = {}

local ids = {
    air = 0,
}

local names = {
    [0] = "air",
}

local next_id = 1

function materials.get_content_id(name)
    assert(type(name) == "string")

    if ids[name] == nil then
        ids[name] = next_id
        names[next_id] = name
        next_id = next_id + 1
    end

    return ids[name]
end

function materials.get_name_from_content_id(id)
    return names[id]
end

function materials.count()
    return next_id
end

return materials
