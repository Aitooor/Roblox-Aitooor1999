--!strict
-- CollectAnOrb server host: boots the framework with this game's manifest.
--
-- The boot is reported into a DataStore (`FrameworkDiag_v1` / `boot_last`), because a live Roblox
-- server gives no log channel that can be read from outside, and that report is what proved the
-- folder-name collision that had been killing every capability: a place folder named
-- `Capabilities` is turned into the engine's own `SecurityCapabilities` on load, so every
-- `Framework.Capabilities.<x>` require pointed at an object that was not ours. The folder is now
-- `Framework.Capability`.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.CollectAnOrb.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local ok, runner = pcall(Runner.startServer, Game)

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", {
        PlaceId = game.PlaceId,
        JobId = game.JobId,
        When = os.time(),
        Ok = ok,
        Error = if ok then nil else tostring(runner),
        World = if ok and runner.apis.Worldgen then runner.apis.Worldgen.mode else "none",
    })
end)
if not okWrite then
    warn(`boot record not written: {err}`)
end
