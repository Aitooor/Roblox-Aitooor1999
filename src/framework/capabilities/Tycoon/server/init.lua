--!strict
-- Tycoon (server): builds glowing purchase pads in Workspace.Tycoon with
-- BillboardGui price labels, unlocks persistently on touch, builds 3D dropper/
-- structure models on purchase, and ticks passive income via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local PadBuilder = require(script.PadBuilder)
local PurchaseService = require(script.PurchaseService)
local TouchHandler = require(script.TouchHandler)

local Tycoon = { Id = "Tycoon" }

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
    local purchases = PurchaseService.new({
        pads = pads,
        persistence = persistence,
        economy = economy,
        unlockedSignal = unlockedSignal,
        structuresFolder = structuresFolder,
        padParts = padParts,
    })
    local touchHandler = TouchHandler.new()

    for _, pad in ipairs(pads) do
        local part = PadBuilder.build(pad, folder)
        padParts[pad.Id] = part
        touchHandler.bindPad(part, pad, purchases.tryPurchase)
    end

    persistence.loaded:connect(purchases.syncPlayer)

    return {
        pads = pads,
        unlocked = unlockedSignal,
        tryPurchase = purchases.tryPurchase,
        unlockedMapFor = purchases.unlockedMapFor,
        folder = folder,
        running = true,
    }
end

function Tycoon.Start(ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(1)
            if not api.running then
                break
            end
            local economy = ctx.get("Economy")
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
