--!strict
-- Numeric holes in Luau arrays can disappear in remotes and JSON.
return function(source: { [number]: boolean }): { [string]: boolean }
    local flags = {}
    for id, value in source do
        flags[tostring(id)] = value
    end
    return flags
end
