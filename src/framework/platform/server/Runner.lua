--!strict
-- Server boot: load the composed capability modules for this realm, then hand
-- them to the pure kernel, which validates, orders, Init/Start them and isolates
-- failures (spec §5.2).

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

local function loadParts(capabilities: { string }): { Capability.Part }
    local folder = ServerScriptService:FindFirstChild("Framework")
    local capabilitiesFolder = folder and folder:FindFirstChild("Capabilities")
    if not capabilitiesFolder then
        error("ServerScriptService.Framework.Capabilities is missing", 2)
    end

    local function lookup(id: string): any
        local module = capabilitiesFolder:FindFirstChild(id)
        if not module or not module:IsA("ModuleScript") then
            return nil
        end
        return require(module)
    end

    local parts: { Capability.Part } = {}
    for _, id in ipairs(capabilities) do
        parts[#parts + 1] = Capability.resolveModule(lookup, id)
    end
    return parts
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
