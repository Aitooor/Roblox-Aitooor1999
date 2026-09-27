--!strict
-- CollectAnOrb server host: boots the framework with this game's manifest, and leaves a boot report in a
-- DataStore, because a live Roblox server gives no log channel that can be read from outside.
--
-- The report names which capabilities came up and which did not: the kernel skips a capability
-- whose Init failed (it reports the failure to its own logger, which nothing outside can read), so
-- the difference between the manifest and the apis that exist is the only visible trace of it.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.CollectAnOrb.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local ok, runner = pcall(Runner.startServer, Game)

local report: { [string]: any } = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
    Ok = ok,
    Error = if ok then nil else tostring(runner),
}

if ok then
    local booted: { [string]: boolean } = {}
    for id in pairs(runner.apis) do
        booted[id] = true
    end

    -- Declared but missing: these either have no server part (Feedback, Ui — correct) or their Init
    -- threw (the bug being hunted).
    local missing: { string } = {}
    for _, id in ipairs(Game.Capabilities) do
        if not booted[id] then
            table.insert(missing, id)
        end
    end

    report.Missing = missing
    report.World = if runner.apis.Worldgen then runner.apis.Worldgen.mode else "NONE"
    report.Economy = runner.apis.Economy ~= nil
    report.Shop = runner.apis.Shop ~= nil
end

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", report)
end)
if not okWrite then
    warn(`boot record not written: {err}`)
end
