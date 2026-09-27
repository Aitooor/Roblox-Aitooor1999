--!strict
-- Server side: creates the folder and the remotes if missing, then returns them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedRemotes = require(ReplicatedStorage.Framework.Platform.Remotes)

local Remotes = {}

function Remotes.server(definition: SharedRemotes.Definition): { [string]: Instance }
    local existing = ReplicatedStorage:FindFirstChild(definition.Folder)
    local folder: Folder
    if existing and existing:IsA("Folder") then
        folder = existing
    else
        local created = Instance.new("Folder")
        created.Name = definition.Folder
        created.Parent = ReplicatedStorage
        folder = created
    end

    local map: { [string]: Instance } = {}
    for _, name in ipairs(definition.Events) do
        local remote = folder:FindFirstChild(name)
        if not remote then
            local created = Instance.new("RemoteEvent")
            created.Name = name
            created.Parent = folder
            remote = created
        end
        map[name] = remote
    end
    for _, name in ipairs(definition.Functions) do
        local remote = folder:FindFirstChild(name)
        if not remote then
            local created = Instance.new("RemoteFunction")
            created.Name = name
            created.Parent = folder
            remote = created
        end
        map[name] = remote
    end

    return map
end

return Remotes
