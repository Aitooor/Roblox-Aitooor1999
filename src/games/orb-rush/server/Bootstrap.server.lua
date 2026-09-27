--!strict
-- OrbRush server host: boots the framework with this game's manifest — and, while the world is
-- under investigation, leaves a boot record behind.
--
-- The record exists because a Roblox server is a black box from the outside: Open Cloud gives no
-- logs. A DataStore is readable over the API, so the server can report its own boot (which
-- capabilities came up, which failed, and what the world looks like) and the answer can be read
-- from here without anybody pasting screenshots.
--
-- TEMPORARY: remove this once the world is confirmed to build in a live server.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.OrbRush.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local ok, runner = pcall(Runner.startServer, Game)

local record: { [string]: any } = {
    Ok = ok,
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
}

if not ok then
    -- The boot threw: this string is the error the Output would have shown.
    record.Error = tostring(runner)
else
    local booted: { string } = {}
    for id in pairs(runner.apis) do
        table.insert(booted, id)
    end
    table.sort(booted)

    local missing: { string } = {}
    for _, id in ipairs(Game.Capabilities) do
        if runner.apis[id] == nil then
            table.insert(missing, id)
        end
    end

    record.Booted = booted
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
