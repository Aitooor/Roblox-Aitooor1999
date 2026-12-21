--!strict
-- DevConsole (server): strict creator/Studio-gated Cmdr adapter with RemoteEvent fallback.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Catalog = require(ReplicatedStorage.Framework.Capability.DevConsole.Catalog)
local Commands = require(script.Commands)

local DevConsole = { Id = "DevConsole" }

local function tryInitCmdr()
    local ok, err = pcall(function()
        local serverPkgs = ServerScriptService:FindFirstChild("ServerPackages")
        local cmdrMod = if serverPkgs then serverPkgs:FindFirstChild("Cmdr") else nil
        if cmdrMod and cmdrMod:IsA("ModuleScript") then
            local Cmdr = require(cmdrMod)
            Cmdr:RegisterDefaultCommands()
        end
    end)
    if not ok then
        warn(`[DevConsole] Cmdr init skipped: {err}`)
    end
end

function DevConsole.Start(ctx: any): any
    local isStudio = RunService:IsStudio()
    local deps: Commands.Deps = {
        economy = if ctx.get then ctx.get("Economy") else nil,
        progress = if ctx.get then ctx.get("Progress") else nil,
        persistence = if ctx.get then ctx.get("Persistence") else nil,
    }

    tryInitCmdr()

    local remoteFolder = ReplicatedStorage:FindFirstChild("DevConsoleRemotes")
    if not remoteFolder then
        remoteFolder = Instance.new("Folder")
        remoteFolder.Name = "DevConsoleRemotes"
        remoteFolder.Parent = ReplicatedStorage
    end

    local execRemote = remoteFolder:FindFirstChild("Execute")
    if not execRemote then
        local rf = Instance.new("RemoteFunction")
        rf.Name = "Execute"
        rf.Parent = remoteFolder
        execRemote = rf
    end

    (execRemote :: RemoteFunction).OnServerInvoke = function(player: Player, cmdName: any, args: any)
        if not Catalog.isAuthorized(player.UserId, game.CreatorId, isStudio) then
            return false, "Unauthorized"
        end
        if type(cmdName) ~= "string" then
            return false, "Invalid command"
        end
        local list = if type(args) == "table" then args else {}
        return Commands.execute(deps, player, cmdName, list)
    end

    return {
        setEventHandler = function(fn: (eventId: string, caller: Player) -> (boolean, string))
            deps.onEvent = fn
        end,
        execute = function(player: Player, cmdName: string, args: { any })
            if not Catalog.isAuthorized(player.UserId, game.CreatorId, isStudio) then
                return false, "Unauthorized"
            end
            return Commands.execute(deps, player, cmdName, args)
        end,
    }
end

return DevConsole
