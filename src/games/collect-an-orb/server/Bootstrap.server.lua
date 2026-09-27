--!strict
-- CollectAnOrb server host: the world first, then the framework.
--
-- TEMPORARY. `FallbackWorld` exists because the capability parts do not load in a live server; when
-- they do again, this file goes back to booting the manifest and nothing else. The boot record is
-- left in a DataStore because a live Roblox server has no log channel readable from outside.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.CollectAnOrb.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)
local FallbackWorld = require(ServerScriptService.Framework.Platform.FallbackWorld)

local record: { [string]: any } = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
    World = FallbackWorld.build(Game.Config),
}

local ok, runner = pcall(Runner.startServer, Game)
record.BootOk = ok
if not ok then
    record.BootError = tostring(runner)
end

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", record)
end)
if not okWrite then
    warn(`boot record not written: {err}`)
end
