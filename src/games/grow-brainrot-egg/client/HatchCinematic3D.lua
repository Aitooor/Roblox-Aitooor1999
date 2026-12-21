--!strict
-- Full-screen 3D ViewportFrame egg hatching cinematic (shake -> glow burst -> spinning pet reveal).

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")

local shared = ReplicatedStorage.Games.GrowBrainrotEgg
local Brainrots = require(shared.Brainrots)
local Mutations = require(shared.Mutations)
local LocalePack = require(shared.LocalePack)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)
local ViewportPreview = require(script.Parent.ViewportPreview)

local HatchCinematic3D = {}

function HatchCinematic3D.play(gui: ScreenGui, items: { any })
    local old = gui:FindFirstChild("HatchCinematicOverlay")
    if old then
        old:Destroy()
    end
    local first = items and items[1]
    if not first then
        return
    end
    local b = assert(Brainrots.byId(first.id))
    local m = assert(Mutations.byId(first.mutation))
    local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    local mutCol = Color3.fromRGB(m.color[1], m.color[2], m.color[3])

    local overlay = Instance.new("TextButton")
    overlay.Name, overlay.Text, overlay.AutoButtonColor = "HatchCinematicOverlay", "", false
    overlay.Size, overlay.BackgroundColor3, overlay.BackgroundTransparency =
        UDim2.fromScale(1, 1), Color3.fromRGB(10, 8, 28), 0.35
    overlay.ZIndex, overlay.Parent = 90, gui
    local closed = false
    overlay.Activated:Connect(function()
        closed = true
        overlay:Destroy()
    end)

    local card = Instance.new("Frame")
    card.Size, card.AnchorPoint, card.Position =
        UDim2.fromOffset(300, 320), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    card.BackgroundColor3, card.ZIndex, card.Parent = UiTheme.BG_DARK, 91, overlay
    UiTheme.corner(card, 20)
    UiTheme.stroke(card, mutCol, 4)
    UiTheme.gradient(card)

    local eggVp = ViewportPreview.attach(
        card,
        { kind = "egg", id = first.id, color = col },
        UDim2.fromOffset(220, 220),
        UDim2.new(0.5, -110, 0, 14)
    )
    eggVp.ZIndex = 92
    local info = Instance.new("TextLabel")
    info.Size, info.Position, info.BackgroundTransparency = UDim2.new(1, -20, 0, 68), UDim2.new(0, 10, 1, -78), 1
    info.Font, info.TextScaled, info.TextColor3 = Enum.Font.GothamBlack, true, UiTheme.TEXT
    info.TextStrokeTransparency, info.ZIndex, info.Text = 0.25, 93, "..."
    info.Parent = card

    task.spawn(function()
        for i = 1, 6 do
            if closed or not overlay.Parent then
                return
            end
            eggVp.Rotation = if i % 2 == 0 then 14 else -14
            task.wait(0.08)
        end
        if closed or not overlay.Parent then
            return
        end
        eggVp:Destroy()
        local petVp = ViewportPreview.attach(
            card,
            { kind = "pet", id = b.id, color = col },
            UDim2.fromOffset(220, 220),
            UDim2.new(0.5, -110, 0, 10)
        )
        petVp.ZIndex = 92
        local flash = Instance.new("Frame")
        flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency = UDim2.fromScale(1, 1), mutCol, 0.35
        flash.ZIndex, flash.Parent = 94, card
        UiTheme.corner(flash, 20)
        TweenService:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
        local loc = LocalizationService.RobloxLocaleId
        local soldTxt = if first.sold and first.sold > 0
            then ` (+{NumberFormat.compact(first.sold)} {LocalePack.t(loc, "coins")})`
            else ""
        info.Text = `{string.upper(b.name)}\n{b.rarity} • {LocalePack.t(loc, m.nameKey)}{soldTxt}`
        info.TextColor3 = mutCol
        Debris:AddItem(overlay, 2.1)
    end)
end

return HatchCinematic3D
