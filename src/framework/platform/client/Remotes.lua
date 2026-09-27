--!strict
-- Client side: waits (with a timeout) for the folder and the remotes, then returns them.
-- A bounded wait matters: if the server never creates the folder, an endless wait would
-- stall every capability initialised after this one.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedRemotes = require(ReplicatedStorage.Framework.Platform.Remotes)

local Remotes = {}

local REPLICATION_TIMEOUT_SECONDS = 10

local function waitFor(parent: Instance, name: string, what: string): Instance
    local child = parent:WaitForChild(name, REPLICATION_TIMEOUT_SECONDS)
    if not child then
        error(`{what} '{name}' did not replicate in time`, 3)
    end
    return child
end

function Remotes.client(definition: SharedRemotes.Definition): { [string]: Instance }
    local folder = waitFor(ReplicatedStorage, definition.Folder, "remote folder")
    local map: { [string]: Instance } = {}
    for _, name in ipairs(definition.Events) do
        map[name] = waitFor(folder, name, "remote event")
    end
    for _, name in ipairs(definition.Functions) do
        map[name] = waitFor(folder, name, "remote function")
    end
    return map
end

return Remotes
