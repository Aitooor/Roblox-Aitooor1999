--!strict
-- Npc (server): spawns stylized anchored NPC rigs in Workspace.Npcs with floating
-- nameplates and ProximityPrompts that fire Npc/Interact to the interacting player.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Dialog = require(ReplicatedStorage.Framework.Capability.Npc.Dialog)
local RigBuilder = require(script.RigBuilder)

local Npc = { Id = "Npc" }
local DEFINITION = { Folder = "Npc", Events = { "Interact" }, Functions = {} }
local COOLDOWN_SECONDS = 0.4

function Npc.Init(ctx: any): any
    local npcs = Dialog.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local interactEvent = remotes.Interact :: RemoteEvent

    local folder = Instance.new("Folder")
    folder.Name = "Npcs"
    folder.Parent = Workspace

    local connections: { RBXScriptConnection } = {}
    local lastUsed: { [Player]: number } = {}

    for _, npc in ipairs(npcs) do
        local _model, prompt = RigBuilder.spawn(npc, folder)
        local conn = prompt.Triggered:Connect(function(player: Player)
            local now = os.clock()
            if lastUsed[player] and now - lastUsed[player] < COOLDOWN_SECONDS then
                return
            end
            lastUsed[player] = now
            interactEvent:FireClient(player, {
                Id = npc.Id,
                Name = npc.Name,
                Role = npc.Role,
                OpenTab = npc.OpenTab,
                Greeting = npc.Greeting,
            })
        end)
        table.insert(connections, conn)
    end

    return {
        folder = folder,
        connections = connections,
        count = #npcs,
    }
end

function Npc.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" then
        return
    end
    if type(api.connections) == "table" then
        for _, conn in ipairs(api.connections) do
            conn:Disconnect()
        end
        api.connections = {}
    end
    if api.folder then
        api.folder:Destroy()
        api.folder = nil
    end
end

return Npc
