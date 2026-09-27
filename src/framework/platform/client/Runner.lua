--!strict
-- Client boot: same shape as the server runner, reading the client capability
-- modules from StarterPlayerScripts.Framework.Capabilities and the shared code
-- from ReplicatedStorage.Framework.Capabilities. The folders are awaited with a
-- timeout, so a missing capability fails with a clear message instead of yielding
-- forever.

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
    local playerScripts = PlayersService.LocalPlayer:WaitForChild("PlayerScripts", REPLICATION_TIMEOUT_SECONDS)
    if not playerScripts then
        error("PlayerScripts did not replicate in time", 2)
    end
    local frameworkFolder = playerScripts:WaitForChild("Framework", REPLICATION_TIMEOUT_SECONDS)
    if not frameworkFolder then
        error("Framework did not replicate in time", 2)
    end
    local realmCapabilities = frameworkFolder:WaitForChild("Capabilities", REPLICATION_TIMEOUT_SECONDS)
    if not realmCapabilities then
        error("Framework.Capabilities did not replicate in time", 2)
    end

    local sharedFramework = ReplicatedStorage:WaitForChild("Framework", REPLICATION_TIMEOUT_SECONDS)
    local sharedCapabilities: Instance? = nil
    if sharedFramework then
        sharedCapabilities = sharedFramework:WaitForChild("Capabilities", REPLICATION_TIMEOUT_SECONDS)
    end

    return Capability.assemble(capabilities, {
        shared = requireFrom(sharedCapabilities),
        realm = requireFrom(realmCapabilities),
    })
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
    local parts = loadParts(manifest.capabilities)
    local apis = Capability.boot(parts, context)

    -- The other half of the lifecycle: a host (a test harness, a future hot plan) can
    -- take back everything that was built, in reverse boot order.
    return {
        apis = apis,
        destroy = function()
            Capability.destroy(parts, context, apis)
        end,
    }
end

return Runner
