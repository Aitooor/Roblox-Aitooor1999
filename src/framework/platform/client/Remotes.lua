--!strict
-- Client side: waits for the folder and the remotes, then returns them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedRemotes = require(ReplicatedStorage.Framework.Platform.Remotes)

local Remotes = {}

function Remotes.client(definition: SharedRemotes.Definition): { [string]: Instance }
    local folder = ReplicatedStorage:WaitForChild(definition.Folder)
    local map: { [string]: Instance } = {}
    for _, name in ipairs(definition.Events) do
        map[name] = folder:WaitForChild(name)
    end
    for _, name in ipairs(definition.Functions) do
        map[name] = folder:WaitForChild(name)
    end
    return map
end

return Remotes
