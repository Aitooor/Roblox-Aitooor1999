--!strict
-- Single source of truth for the client/server network objects.
-- The server creates them; the client waits for them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "Remotes"
local EVENT_NAMES = { "CoinsChanged", "OrbsChanged", "Collected" }
local FUNCTION_NAMES = { "GetData" }

export type RemoteMap = { [string]: Instance }

local Remotes = {}

local function fill(folder: Folder): RemoteMap
    local map: RemoteMap = {}
    for _, name in EVENT_NAMES do
        map[name] = folder:WaitForChild(name)
    end
    for _, name in FUNCTION_NAMES do
        map[name] = folder:WaitForChild(name)
    end
    return map
end

-- Server side: creates the folder and remotes if missing, then returns them.
function Remotes.server(): RemoteMap
    local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
    local folder: Folder
    if existing then
        folder = existing :: Folder
    else
        local created = Instance.new("Folder")
        created.Name = FOLDER_NAME
        created.Parent = ReplicatedStorage
        folder = created
    end

    for _, name in EVENT_NAMES do
        if not folder:FindFirstChild(name) then
            local remote = Instance.new("RemoteEvent")
            remote.Name = name
            remote.Parent = folder
        end
    end
    for _, name in FUNCTION_NAMES do
        if not folder:FindFirstChild(name) then
            local remote = Instance.new("RemoteFunction")
            remote.Name = name
            remote.Parent = folder
        end
    end

    return fill(folder)
end

-- Client side: waits for the folder and remotes to replicate, then returns them.
function Remotes.client(): RemoteMap
    local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
    return fill(folder)
end

return Remotes
