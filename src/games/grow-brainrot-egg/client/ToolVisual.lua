--!strict
-- Tracks equipped tool & enchant, welds the 3D pickaxe, and plays swing tweens on hit.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local PickaxeMesh = require(script.Parent.ToolVisualMesh)

local ToolVisual = {}

local REST_C0 = CFrame.new(0, -0.8, -0.25) * CFrame.Angles(math.rad(-75), 0, 0)
local SWING_C0 = CFrame.new(0, -0.6, -0.5) * CFrame.Angles(math.rad(-145), 0, 0)

local currentTool = "wood_bat"
local currentEnchant: string? = nil
local activeWeld: Weld? = nil
local started = false

local function refresh(char: Model)
    activeWeld = PickaxeMesh.attach(char, currentTool, currentEnchant ~= nil, REST_C0)
end

function ToolVisual.start(remotes: { [string]: RemoteEvent })
    if started then
        return
    end
    started = true
    local plr = Players.LocalPlayer
    plr.CharacterAdded:Connect(function(char)
        task.wait(0.2)
        refresh(char)
    end)
    if plr.Character then
        refresh(plr.Character)
    end
    remotes.StateSync.OnClientEvent:Connect(function(state: any)
        if type(state) ~= "table" then
            return
        end
        local nextTool = if type(state.equippedTool) == "string" then state.equippedTool else currentTool
        local nextEnch = if type(state.toolEnchant) == "string" then state.toolEnchant else nil
        if nextTool ~= currentTool or nextEnch ~= currentEnchant then
            currentTool, currentEnchant = nextTool, nextEnch
            if plr.Character then
                refresh(plr.Character)
            end
        end
    end)
    remotes.HitVfx.OnClientEvent:Connect(function()
        local w = activeWeld
        if not w or not w.Parent then
            return
        end
        local up = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(w, up, { C0 = SWING_C0 }):Play()
        task.delay(0.075, function()
            if w.Parent then
                local back = TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                TweenService:Create(w, back, { C0 = REST_C0 }):Play()
            end
        end)
    end)
end

return ToolVisual
