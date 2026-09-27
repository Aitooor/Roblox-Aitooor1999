--!strict
-- OrbRush server host. While the world is under investigation, the boot is **probed before it runs**
-- and the result is left in a DataStore, because a live Roblox server has no log channel that can be
-- read from outside.
--
-- A boot error reads "Requested module experienced an error while loading", which names no module, so
-- every capability part is required here one by one: whichever fails is recorded by name.
--
-- TEMPORARY: remove the probe once the world builds in a live server.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.OrbRush.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local function probe(): { string }
    local failures: { string } = {}
    local roots = {
        { label = "shared", folder = ReplicatedStorage:FindFirstChild("Framework") },
        { label = "server", folder = ServerScriptService:FindFirstChild("Framework") },
    }

    for _, root in ipairs(roots) do
        local capabilities = root.folder and root.folder:FindFirstChild("Capabilities")
        if capabilities then
            for _, id in ipairs(Game.Capabilities) do
                local module = capabilities:FindFirstChild(id)
                if module and module:IsA("ModuleScript") then
                    local ok, err = pcall(require, module)
                    if not ok then
                        table.insert(failures, `{root.label}/{id}: {tostring(err)}`)
                    end
                end
            end
        else
            table.insert(failures, `{root.label}: no Capabilities folder`)
        end
    end
    return failures
end

local record: { [string]: any } = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
    Failures = probe(),
}

local ok, runner = pcall(Runner.startServer, Game)
record.Ok = ok
if not ok then
    record.Error = tostring(runner)
else
    local missing: { string } = {}
    for _, id in ipairs(Game.Capabilities) do
        if runner.apis[id] == nil then
            table.insert(missing, id)
        end
    end
    record.Missing = missing

    local world = runner.apis.Worldgen
    if world then
        local chunks = 0
        for _ in pairs(world.chunks or {}) do
            chunks += 1
        end
        record.World = { Mode = world.mode, Chunks = chunks, Running = world.running == true }
    else
        record.World = "Worldgen did not come up"
    end
end

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", record)
end)
if not okWrite then
    warn(`boot record not written: {err}`)
end
