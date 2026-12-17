--!strict
-- Zones (server): builds physical translucent gate barriers in Workspace.Zones with
-- BillboardGui coin prices and unlocks persistently on touch when the player has enough coins.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Gates = require(ReplicatedStorage.Framework.Capability.Zones.Gates)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Zones = { Id = "Zones" }
local DEFINITION = { Folder = "Zones", Events = { "State", "Unlocked" }, Functions = {} }

local function hasModelKey(config: any, key: string): boolean
    if type(config) ~= "table" or type(config.AssetKit) ~= "table" or type(config.AssetKit.Models) ~= "table" then
        return false
    end
    return config.AssetKit.Models[key] ~= nil
end

local function buildGatePart(gate: Gates.Gate, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = `Gate_{gate.Id}`
    part.Size = Vector3.new(gate.Size[1], gate.Size[2], gate.Size[3])
    part.Position = Vector3.new(gate.Position[1], gate.Position[2], gate.Position[3])
    part.Color = Color3.fromRGB(gate.Color[1], gate.Color[2], gate.Color[3])
    part.Material = Enum.Material.ForceField
    part.Transparency = 0.45
    part.Anchored = true
    part.CanCollide = true
    part.Parent = parent

    local gui = Instance.new("BillboardGui")
    gui.Name = "PriceTag"
    gui.Size = UDim2.fromOffset(180, 64)
    gui.StudsOffset = Vector3.new(0, gate.Size[2] * 0.5 + 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.fromRGB(255, 220, 90)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = `{gate.Name}\n{gate.Cost} Coins`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return part
end

function Zones.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local gates = Gates.normalise(ctx.Config)
    local unlocked = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    local folder = Instance.new("Folder")
    folder.Name = "Zones"
    folder.Parent = Workspace

    local debounce: { [Player]: { [string]: boolean } } = {}
    local partsById: { [string]: Part } = {}

    local function unlockedIdsFor(player: Player): { string }
        local ids: { string } = {}
        for _, gate in ipairs(gates) do
            if persistence.hasReward(player, Gates.unlockKey(gate)) then
                table.insert(ids, gate.Id)
            end
        end
        return ids
    end

    local function tryUnlock(player: Player, gate: Gates.Gate): boolean
        local key = Gates.unlockKey(gate)
        if persistence.hasReward(player, key) then
            return false
        end
        local ok = Gates.canUnlock(gate, false, economy.get(player))
        if not ok then
            return false
        end

        economy.add(player, -gate.Cost, `zone_{gate.Id}`)
        persistence.markReward(player, key)
        unlocked:fire(player, gate.Id)
        unlockedEvent:FireClient(player, gate.Id)
        return true
    end

    for _, gate in ipairs(gates) do
        local part = buildGatePart(gate, folder)
        partsById[gate.Id] = part
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            debounce[player] = debounce[player] or {}
            if debounce[player][gate.Id] then
                return
            end
            debounce[player][gate.Id] = true
            tryUnlock(player, gate)
            task.delay(0.5, function()
                if debounce[player] then
                    debounce[player][gate.Id] = nil
                end
            end)
        end)
    end

    persistence.loaded:connect(function(player: Player)
        stateEvent:FireClient(player, unlockedIdsFor(player))
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        debounce[player] = nil
    end)

    return {
        gates = gates,
        unlocked = unlocked,
        tryUnlock = tryUnlock,
        folder = folder,
        partsById = partsById,
    }
end

function Zones.Start(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    if type(assetKit) ~= "table" or type(assetKit.spawn) ~= "function" then
        return
    end
    if not hasModelKey(ctx.Config, "Portal") then
        return
    end
    for _, gate in ipairs(api.gates) do
        local cf = CFrame.new(gate.Position[1], gate.Position[2], gate.Position[3])
        local portal = assetKit.spawn("Portal", cf, api.folder)
        if portal ~= nil and api.partsById[gate.Id] then
            api.partsById[gate.Id].Transparency = 1
        end
    end
end

function Zones.Destroy(_ctx: any, api: any)
    if api.folder then
        api.folder:Destroy()
    end
end

return Zones
