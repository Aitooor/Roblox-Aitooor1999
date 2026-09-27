--!strict
-- Server boot: resolve the composed capabilities to their server modules, order
-- them, then Init all and Start all. A capability that throws is logged and
-- skipped so the rest still boot.

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local function loadDefinitions(capabilities: { string }): { Capability.Definition }
    local folder = ServerScriptService:FindFirstChild("Framework")
    local capabilitiesFolder = folder and folder:FindFirstChild("Capabilities")
    if not capabilitiesFolder then
        error("ServerScriptService.Framework.Capabilities is missing", 2)
    end

    local definitions: { Capability.Definition } = {}
    for _, id in ipairs(capabilities) do
        local module = capabilitiesFolder:FindFirstChild(id)
        if not module or not module:IsA("ModuleScript") then
            error(`capability {id} has no server module`, 2)
        end
        local definition = require(module) :: Capability.Definition
        definitions[#definitions + 1] = definition
    end
    return definitions
end

function Runner.startServer(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} capability(ies)`)

    local definitions = loadDefinitions(manifest.capabilities)

    local serverCapabilities: { [string]: any } = {}
    local context = {
        Logger = log,
        Config = manifest.config,
        get = function(id: string)
            return serverCapabilities[id]
        end,
    }

    for _, definition in ipairs(Capability.order(definitions)) do
        local ok, capability = pcall(definition.Init, context)
        if ok then
            serverCapabilities[definition.Id] = capability or true
        else
            log:error(`capability {definition.Id} failed to Init: {capability}`)
        end
    end

    for _, definition in ipairs(Capability.order(definitions)) do
        if definition.Start then
            local ok, err = pcall(definition.Start, context)
            if not ok then
                log:error(`capability {definition.Id} failed to Start: {err}`)
            end
        end
    end
end

return Runner
