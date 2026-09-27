--!strict
-- OrbRush server host. While the world is broken, the boot is **probed before it runs** and the
-- result is left in a DataStore: a live Roblox server has no log channel that can be read from the
-- outside, and "Requested module experienced an error while loading" names no module.
--
-- This walks the whole framework tree — not just each capability's `init` — and requires every
-- ModuleScript, recording the message each one gives. A leaf that fails reports its own error;
-- the wrapper is only what its importers say, so the real cause stands out by its wording.
--
-- TEMPORARY: remove the probe once the world builds in a live server.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.OrbRush.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local GENERIC = "Requested module experienced an error while loading"

local function walk(instance: Instance, path: string, found: { string }, failures: { string }): number
    local count = 0
    for _, child in ipairs(instance:GetChildren()) do
        local childPath = `{path}.{child.Name}`
        if child:IsA("ModuleScript") then
            count += 1
            table.insert(found, childPath)
            local ok, err = xpcall(require, function(message: any): string
                -- The plain message is the wrapper Roblox gives an importer. The traceback keeps the
                -- inner frames, which is where the real line is.
                return string.sub(`{tostring(message)} >> {debug.traceback("", 2)}`, 1, 400)
            end, child)
            if not ok then
                table.insert(failures, `{childPath} :: {tostring(err)}`)
            end
            -- A module's children are modules too (a capability's shared submodules hang off the
            -- descriptor, a server part's backends off the part), and the first walk never
            -- descended into them: the suspects stayed untested.
            count += walk(child, childPath, found, failures)
        elseif child:IsA("Folder") then
            count += walk(child, childPath, found, failures)
        end
    end
    return count
end

local found: { string } = {}
local failures: { string } = {}
local roots = {
    { name = "ReplicatedStorage.Framework", instance = ReplicatedStorage:FindFirstChild("Framework") },
    { name = "ServerScriptService.Framework", instance = ServerScriptService:FindFirstChild("Framework") },
}

for _, root in ipairs(roots) do
    if root.instance then
        walk(root.instance, root.name, found, failures)
    else
        table.insert(failures, `{root.name} :: MISSING`)
    end
end

local record: { [string]: any } = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
    Modules = #found,
    Failures = failures,
}

local ok, runner = pcall(Runner.startServer, Game)
record.BootOk = ok
if not ok then
    record.BootError = tostring(runner)
else
    local world = runner.apis.Worldgen
    record.World = if world then world.mode else "Worldgen did not come up"
end

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", record)
end)
if not okWrite then
    warn(`boot record not written: {err} (generic error was: {GENERIC})`)
end
