--!strict
-- Pure half of the remotes: the shape of a remote set. The realm halves create
-- or wait for the instances. Kept free of Roblox API so it can be validated headless.

local Remotes = {}

export type Definition = {
    Folder: string,
    Events: { string },
    Functions: { string },
}

function Remotes.define(definition: Definition): Definition
    if definition.Folder == "" then
        error("remote folder name must not be empty", 2)
    end
    local seen: { [string]: boolean } = {}
    for _, name in ipairs(definition.Events) do
        if seen[name] then
            error(`duplicate remote name: {name}`, 2)
        end
        seen[name] = true
    end
    for _, name in ipairs(definition.Functions) do
        if seen[name] then
            error(`duplicate remote name: {name}`, 2)
        end
        seen[name] = true
    end
    return definition
end

return Remotes
