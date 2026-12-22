--!strict
-- Builds and reveals an individual card inside HatchCinematic3D.

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local shared = ReplicatedStorage.Games.GrowBrainrotEgg
local Brainrots = require(shared.Brainrots)
local LocalePack = require(shared.LocalePack)
local Mutations = require(shared.Mutations)
local HatchVfx = require(script.Parent.HatchVfx)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)
local ViewportPreview = require(script.Parent.ViewportPreview)

local HatchCard = {}

function HatchCard.create(row: Instance, item: any, multi: boolean)
    local b = Brainrots.byId(item.id) or Brainrots.list()[1]
    local m = Mutations.byId(item.mutation) or Mutations.list()[1]
    local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    local mCol = Color3.fromRGB(m.color[1], m.color[2], m.color[3])
    local w, h = if multi then 186 else 276, if multi then 246 else 310
    local vpSz = if multi then 150 else 210
    local card = Instance.new("Frame")
    card.Size, card.BackgroundColor3, card.ZIndex, card.Parent = UDim2.fromOffset(w, h), UiTheme.BG_DARK, 92, row
    UiTheme.corner(card, 18)
    UiTheme.stroke(card, mCol, 3.5)
    UiTheme.gloss(card, UiTheme.BG_DARK)
    local eggVp = ViewportPreview.attach(
        card,
        { kind = "egg", id = b.id, color = col },
        UDim2.fromOffset(vpSz, vpSz),
        UDim2.new(0.5, -vpSz / 2, 0, 10)
    )
    eggVp.ZIndex = 93
    local info = Instance.new("TextLabel")
    info.Size, info.Position, info.BackgroundTransparency = UDim2.new(1, -14, 0, 62), UDim2.new(0, 7, 1, -68), 1
    info.Font, info.TextScaled, info.TextColor3 = Enum.Font.GothamBlack, true, UiTheme.TEXT
    info.TextStrokeTransparency, info.ZIndex, info.Text, info.Parent = 0.25, 94, "...", card
    return {
        card = card,
        eggVp = eggVp,
        info = info,
        b = b,
        m = m,
        col = col,
        mCol = mCol,
        vpSz = vpSz,
        sold = item.sold or 0,
    }
end

function HatchCard.reveal(c: any)
    c.eggVp:Destroy()
    HatchVfx.sunburst(c.card, c.mCol)
    HatchVfx.confetti(c.card, c.mCol)
    local petVp = ViewportPreview.attach(
        c.card,
        { kind = "pet", id = c.b.id, color = c.col },
        UDim2.fromOffset(c.vpSz, c.vpSz),
        UDim2.new(0.5, -c.vpSz / 2, 0, 8)
    )
    petVp.ZIndex = 94
    local flash = Instance.new("Frame")
    flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency = UDim2.fromScale(1, 1), c.mCol, 0.3
    flash.ZIndex, flash.Parent = 95, c.card
    UiTheme.corner(flash, 18)
    TweenService:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
    local loc = LocalizationService.RobloxLocaleId
    local cps = math.floor(c.b.baseCps * c.m.mult)
    local tail = if c.sold > 0 then `+{NumberFormat.compact(c.sold)}` else `+{NumberFormat.compact(cps)}/s`
    local glyph = ({
        gold = "★",
        ice = "❄",
        neon = "⚡",
        rainbow = "🌈",
        galaxy = "✦",
        glitch = "◆",
        normal = "●",
    } :: {
        [string]: string,
    })[c.m.id]
    c.info.Text = `{string.upper(c.b.name)}\n{c.b.rarity} {glyph} {LocalePack.t(loc, c.m.nameKey)} ({tail})`
    c.info.TextColor3 = c.mCol
end

return HatchCard
