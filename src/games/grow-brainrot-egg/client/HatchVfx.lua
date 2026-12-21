--!strict
-- Reusable UI VFX helper for hatch cinematics: rotating sunburst rays, confetti burst, and SFX.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local HatchVfx = {}

local RARITY_PITCH: { [string]: number } = {
    Common = 1.0,
    Rare = 1.15,
    Epic = 1.3,
    Mythic = 1.48,
    Secret = 1.72,
}

local function playTone(pitch: number, vol: number)
    local plr = Players.LocalPlayer
    if plr and plr:GetAttribute("MusicaSilenciada") then
        return
    end
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://9120386436"
    s.Volume, s.PlaybackSpeed, s.Parent = vol, pitch, SoundService
    s:Play()
    Debris:AddItem(s, 1.2)
end

function HatchVfx.tick(step: number)
    playTone(0.85 + step * 0.09, 0.22)
end

function HatchVfx.reveal(rarity: string)
    playTone(RARITY_PITCH[rarity] or 1.0, 0.42)
end

function HatchVfx.sunburst(parent: GuiObject, color: Color3)
    local holder = Instance.new("Frame")
    holder.Name, holder.Size, holder.AnchorPoint = "Sunburst", UDim2.fromScale(0.9, 0.67), Vector2.new(0.5, 0.5)
    holder.Position, holder.BackgroundTransparency, holder.ZIndex, holder.Parent =
        UDim2.fromScale(0.5, 0.34), 1, 93, parent
    for i = 1, 6 do
        local ray = Instance.new("Frame")
        ray.Size, ray.AnchorPoint, ray.Position =
            UDim2.fromScale(0.09, 0.96), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
        ray.BackgroundColor3, ray.BackgroundTransparency, ray.BorderSizePixel = color, 0.72, 0
        ray.Rotation, ray.ZIndex, ray.Parent = (i - 1) * 30, 93, holder
    end
    TweenService:Create(holder, TweenInfo.new(2.2, Enum.EasingStyle.Linear), { Rotation = 95 }):Play()
    return holder
end

function HatchVfx.confetti(parent: GuiObject, color: Color3)
    local colors = { color, Color3.fromRGB(255, 224, 72), Color3.fromRGB(255, 255, 255), Color3.fromRGB(118, 226, 255) }
    for i = 1, 14 do
        local p = Instance.new("Frame")
        local sz = if i % 3 == 0 then 12 else 8
        p.Size, p.AnchorPoint, p.Position = UDim2.fromOffset(sz, sz), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42)
        p.BackgroundColor3, p.BorderSizePixel, p.Rotation, p.ZIndex = colors[((i - 1) % #colors) + 1], 0, i * 25, 96
        p.Parent = parent
        local ang = (i - 1) * (math.pi * 2 / 14)
        local dist = 110 + (i % 3) * 38
        local goal = UDim2.new(0.5, math.cos(ang) * dist, 0.42, math.sin(ang) * dist)
        TweenService:Create(
            p,
            TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Position = goal, Rotation = i * 95, BackgroundTransparency = 1 }
        ):Play()
        Debris:AddItem(p, 0.7)
    end
end

return HatchVfx
