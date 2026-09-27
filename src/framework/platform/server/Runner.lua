--!strict
-- Server boot: resolve the composed capability modules for this realm, then hand
-- them to the pure kernel, which validates, orders, Init/Start them and isolates
-- failures (spec §5.2). A capability with no server part simply contributes no
-- behaviour here.

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local SignalModule = require(ReplicatedStorage.Framework.Core.Signal)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)
local PlayersPlatform = require(ServerScriptService.Framework.Platform.Players)
local RemotesPlatform = require(ServerScriptService.Framework.Platform.Remotes)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local function requireFrom(folder: Instance?): (string) -> any
    return function(id: string): any
        if not folder then
            return nil
        end
        local module = folder:FindFirstChild(id)
        if not module or not module:IsA("ModuleScript") then
            return nil
        end
        return require(module)
    end
end

local function loadParts(capabilities: { string }): { Capability.Part }
    local frameworkFolder = ServerScriptService:FindFirstChild("Framework")
    local realmCapabilities = frameworkFolder and frameworkFolder:FindFirstChild("Capabilities")
    local sharedFramework = ReplicatedStorage:FindFirstChild("Framework")
    local sharedCapabilities = sharedFramework and sharedFramework:FindFirstChild("Capabilities")

    return Capability.assemble(capabilities, {
        shared = requireFrom(sharedCapabilities),
        realm = requireFrom(realmCapabilities),
    })
end

function Runner.startServer(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} capability(ies)`)

    PlayersPlatform.start()

    local context = {
        Logger = log,
        Config = manifest.config,
        Signals = SignalModule,
        Remotes = RemotesPlatform,
        Players = PlayersPlatform.players(),
    }
    Capability.boot(loadParts(manifest.capabilities), context)
end

return Runner
