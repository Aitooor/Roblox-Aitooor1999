--!strict
-- Client boot: same shape as the server runner, reading client capability modules
-- from StarterPlayerScripts.Framework.Capabilities. The folders are awaited with a
-- timeout, so an unknown capability id fails with a clear message instead of
-- yielding forever.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local SignalModule = require(ReplicatedStorage.Framework.Core.Signal)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)
local RemotesPlatform = require(script.Parent.Remotes)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local REPLICATION_TIMEOUT_SECONDS = 10

local function loadParts(capabilities: { string }): { Capability.Part }
    local playerScripts = PlayersService.LocalPlayer:WaitForChild("PlayerScripts", REPLICATION_TIMEOUT_SECONDS)
    if not playerScripts then
        error("PlayerScripts did not replicate in time", 2)
    end
    local folder = playerScripts:WaitForChild("Framework", REPLICATION_TIMEOUT_SECONDS)
    if not folder then
        error("Framework did not replicate in time", 2)
    end
    local capabilitiesFolder = folder:WaitForChild("Capabilities", REPLICATION_TIMEOUT_SECONDS)
    if not capabilitiesFolder then
        error("Framework.Capabilities did not replicate in time", 2)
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

function Runner.startClient(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} client capability(ies)`)

    local context = {
        Logger = log,
        Config = manifest.config,
        Signals = SignalModule,
        Remotes = RemotesPlatform,
    }
    Capability.boot(loadParts(manifest.capabilities), context)
end

return Runner
