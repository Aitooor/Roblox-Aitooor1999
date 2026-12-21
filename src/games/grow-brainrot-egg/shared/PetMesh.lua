--!strict
local meshes = { "BrainrotCat", "BrainrotDino", "BrainrotAlien" }

return function(id: string): string
    if string.find(id, "cat", 1, true) then
        return "BrainrotCat"
    end
    if string.find(id, "dino", 1, true) then
        return "BrainrotDino"
    end
    local sum = 0
    for i = 1, #id do
        sum += string.byte(id, i)
    end
    return meshes[(sum % #meshes) + 1]
end
