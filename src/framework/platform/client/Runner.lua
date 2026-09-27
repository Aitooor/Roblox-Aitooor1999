--!strict
-- Client boot: same shape as the server runner, reading client capability modules
-- from StarterPlayerScripts.Framework.Capabilities.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local function loadDefinitions(capabilities: { string }): { Capability.Definition }
    local playerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
    local folder = playerScripts:WaitForChild("Framework")
    local capabilitiesFolder = folder:WaitForChild("Capabilities")

    local definitions: { Capability.Definition } = {}
    for _, id in ipairs(capabilities) do
        local module = capabilitiesFolder:WaitForChild(id)
        local definition = require(module) :: Capability.Definition
        definitions[#definitions + 1] = definition
    end
    return definitions
end

function Runner.startClient(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} client capability(ies)`)

    local definitions = loadDefinitions(manifest.capabilities)
    local clientCapabilities: { [string]: any } = {}
    local context = {
        Logger = log,
        Config = manifest.config,
        get = function(id: string)
            return clientCapabilities[id]
        end,
    }

    for _, definition in ipairs(Capability.order(definitions)) do
        local ok, capability = pcall(definition.Init, context)
        if ok then
            clientCapabilities[definition.Id] = capability or true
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
