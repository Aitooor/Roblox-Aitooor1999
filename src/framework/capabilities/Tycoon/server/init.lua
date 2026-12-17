--!strict
-- Tycoon (server): builds glowing purchase pads in Workspace.Tycoon with
-- BillboardGui price labels, unlocks persistently on touch, builds 3D dropper/
-- structure models on purchase, and ticks passive income via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Tycoon = { Id = "Tycoon" }

local function buildPadPart(pad: Blueprint.Pad, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = `Pad_{pad.Id}`
    part.Size = Vector3.new(6, 0.8, 6)
    part.Position = Vector3.new(pad.Position[1], pad.Position[2], pad.Position[3])
    part.Color = Color3.fromRGB(pad.Color[1], pad.Color[2], pad.Color[3])
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.Parent = parent

    local gui = Instance.new("BillboardGui")
    gui.Name = "PriceTag"
    gui.Size = UDim2.fromOffset(170, 62)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.fromRGB(255, 225, 95)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = `{pad.Name}\n{pad.Cost} Coins (+{pad.IncomePerSec}/s)`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return part
end

local function buildStructureModel(pad: Blueprint.Pad, parent: Instance): Model
    local model = Instance.new("Model")
    model.Name = `Structure_{pad.Id}`

    local px, py, pz = pad.Position[1], pad.Position[2], pad.Position[3]
    local accent = Color3.fromRGB(pad.Color[1], pad.Color[2], pad.Color[3])

    local base = Instance.new("Part")
    base.Name = "Base"
    base.Size = Vector3.new(7, 1, 7)
    base.Position = Vector3.new(px, py + 0.5, pz - 6)
    base.Color = Color3.fromRGB(45, 50, 65)
    base.Material = Enum.Material.SmoothPlastic
    base.Anchored = true
    base.Parent = model

    local pillar = Instance.new("Part")
    pillar.Name = "Pillar"
    pillar.Size = Vector3.new(2, 5, 2)
    pillar.Position = Vector3.new(px, py + 3.5, pz - 7.5)
    pillar.Color = Color3.fromRGB(70, 78, 98)
    pillar.Material = Enum.Material.Metal
    pillar.Anchored = true
    pillar.Parent = model

    local dropper = Instance.new("Part")
    dropper.Name = "Dropper"
    dropper.Size = Vector3.new(3.5, 2.2, 4.5)
    dropper.Position = Vector3.new(px, py + 5.5, pz - 5.5)
    dropper.Color = accent
    dropper.Material = Enum.Material.SmoothPlastic
    dropper.Anchored = true
    dropper.Parent = model

    local core = Instance.new("Part")
    core.Name = "Core"
    core.Size = Vector3.new(1.4, 1.4, 1.4)
    core.Position = Vector3.new(px, py + 4.1, pz - 4.2)
    core.Color = accent
    core.Material = Enum.Material.Neon
    core.Anchored = true
    core.Parent = model

    local light = Instance.new("PointLight")
    light.Color = accent
    light.Range = 14
    light.Brightness = 1.6
    light.Parent = core

    model.PrimaryPart = base
    model.Parent = parent
    return model
end

function Tycoon.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local pads = Blueprint.normalise(ctx.Config)
    local unlockedSignal = Signal.new()

    local folder = Instance.new("Folder")
    folder.Name = "Tycoon"
    folder.Parent = Workspace

    local structuresFolder = Instance.new("Folder")
    structuresFolder.Name = "Structures"
    structuresFolder.Parent = folder

    local padParts: { [string]: Part } = {}
    local builtStructures: { [string]: Model } = {}
    local debounce: { [Player]: { [string]: boolean } } = {}

    local function unlockedMapFor(player: Player): { [string]: boolean }
        local map: { [string]: boolean } = {}
        for _, pad in ipairs(pads) do
            if persistence.hasReward(player, Blueprint.unlockKey(pad)) then
                map[pad.Id] = true
            end
        end
        return map
    end

    local function markPadBuilt(pad: Blueprint.Pad)
        if not builtStructures[pad.Id] then
            builtStructures[pad.Id] = buildStructureModel(pad, structuresFolder)
        end
        local part = padParts[pad.Id]
        if part then
            part.Transparency = 0.75
            local gui = part:FindFirstChild("PriceTag")
            local label = if gui then gui:FindFirstChild("Label") else nil
            if label and label:IsA("TextLabel") then
                label.Text = `{pad.Name}\nOWNED (+{pad.IncomePerSec}/s)`
                label.TextColor3 = Color3.fromRGB(120, 255, 160)
            end
        end
    end

    local function tryPurchase(player: Player, pad: Blueprint.Pad): boolean
        local unlocked = unlockedMapFor(player)
        local ok = Blueprint.canPurchase(pad, unlocked, economy.get(player))
        if not ok then
            return false
        end
        if pad.Cost > 0 then
            economy.add(player, -pad.Cost, `tycoon_{pad.Id}`)
        end
        persistence.markReward(player, Blueprint.unlockKey(pad))
        markPadBuilt(pad)
        unlockedSignal:fire(player, pad.Id)
        return true
    end

    for _, pad in ipairs(pads) do
        local part = buildPadPart(pad, folder)
        padParts[pad.Id] = part
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            debounce[player] = debounce[player] or {}
            if debounce[player][pad.Id] then
                return
            end
            debounce[player][pad.Id] = true
            tryPurchase(player, pad)
            task.delay(0.5, function()
                if debounce[player] then
                    debounce[player][pad.Id] = nil
                end
            end)
        end)
    end

    persistence.loaded:connect(function(player: Player)
        for _, pad in ipairs(pads) do
            if persistence.hasReward(player, Blueprint.unlockKey(pad)) then
                markPadBuilt(pad)
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        debounce[player] = nil
    end)

    return {
        pads = pads,
        unlocked = unlockedSignal,
        tryPurchase = tryPurchase,
        unlockedMapFor = unlockedMapFor,
        folder = folder,
        running = true,
    }
end

function Tycoon.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(1)
            if not api.running then
                break
            end
            local economy = _ctx.get("Economy")
            for _, player in ipairs(Players:GetPlayers()) do
                local unlocked = api.unlockedMapFor(player)
                local income = Blueprint.totalIncomePerSec(api.pads, unlocked)
                if income > 0 then
                    economy.add(player, income, "tycoon_income")
                end
            end
        end
    end)
end

function Tycoon.Destroy(_ctx: any, api: any)
    api.running = false
    if api.folder then
        api.folder:Destroy()
    end
end

return Tycoon
