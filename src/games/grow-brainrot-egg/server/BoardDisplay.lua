--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoardFormat = require(ReplicatedStorage.Games.GrowBrainrotEgg.BoardFormat)

local BoardDisplay = {}
local rgb = Color3.fromRGB
local MEDALS = { "\u{1F947}", "\u{1F948}", "\u{1F949}", "4", "5" }
local ROW_TINTS = { rgb(66, 52, 22), rgb(44, 52, 74), rgb(62, 42, 34), rgb(24, 28, 56), rgb(20, 24, 48) }

local function corner(parent: Instance, r: number)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = parent
end

local function makeLabel(parent: Instance, pos: UDim2, sz: UDim2, col: Color3, align: Enum.TextXAlignment): TextLabel
    local lbl = Instance.new("TextLabel")
    lbl.Position, lbl.Size, lbl.BackgroundTransparency = pos, sz, 1
    lbl.Font, lbl.TextScaled, lbl.TextColor3, lbl.TextXAlignment = Enum.Font.GothamBlack, true, col, align
    lbl.TextTruncate, lbl.Parent = Enum.TextTruncate.AtEnd, parent
    return lbl
end

function BoardDisplay.attach(
    screen: BasePart,
    title: string,
    tint: Color3,
    mode: string,
    localeKey: string?
): (string) -> ()
    local prev = screen:FindFirstChild("LeaderboardGui")
    if prev then
        prev:Destroy()
    end
    local gui = Instance.new("SurfaceGui")
    gui.Name, gui.Face, gui.CanvasSize, gui.LightInfluence =
        "LeaderboardGui", Enum.NormalId.Front, Vector2.new(640, 460), 0
    gui.Adornee, gui.MaxDistance, gui.ZIndexBehavior = screen, 120, Enum.ZIndexBehavior.Sibling
    gui.Parent = screen

    local bg = Instance.new("Frame")
    bg.Size, bg.BackgroundColor3, bg.BorderSizePixel, bg.Parent = UDim2.fromScale(1, 1), rgb(16, 18, 42), 0, gui
    local grad = Instance.new("UIGradient")
    grad.Color, grad.Rotation, grad.Parent = ColorSequence.new(rgb(28, 24, 66), rgb(10, 12, 28)), 90, bg

    local hdr = Instance.new("Frame")
    hdr.Position, hdr.Size, hdr.BackgroundColor3, hdr.BorderSizePixel, hdr.Parent =
        UDim2.fromOffset(14, 12), UDim2.new(1, -28, 0, 68), tint:Lerp(rgb(18, 16, 40), 0.35), 0, bg
    corner(hdr, 14)
    local titleLbl = makeLabel(
        hdr,
        UDim2.fromOffset(16, 8),
        UDim2.new(1, -32, 1, -16),
        Color3.new(1, 1, 1),
        Enum.TextXAlignment.Center
    )
    titleLbl.Text = title
    titleLbl.TextStrokeTransparency = 0.25
    if localeKey then
        titleLbl:SetAttribute("LocaleKey", localeKey)
    end

    local slots = {}
    for i = 1, 5 do
        local row = Instance.new("Frame")
        row.Position, row.Size = UDim2.fromOffset(16, 94 + (i - 1) * 70), UDim2.new(1, -32, 0, 60)
        row.BackgroundColor3, row.BorderSizePixel, row.Parent = ROW_TINTS[i], 0, bg
        corner(row, 10)
        local stroke = Instance.new("UIStroke")
        stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Parent =
            if i == 1 then rgb(255, 215, 83) else tint, if i == 1 then 2.5 else 1.2, if i <= 3 then 0.2 else 0.65, row

        local rank = makeLabel(row, UDim2.fromOffset(10, 8), UDim2.fromOffset(52, 44), tint, Enum.TextXAlignment.Center)
        rank.Text = MEDALS[i]
        local nameCol = if i == 1 then rgb(255, 224, 110) else rgb(236, 236, 255)
        local nameLbl =
            makeLabel(row, UDim2.fromOffset(70, 10), UDim2.new(1, -260, 1, -20), nameCol, Enum.TextXAlignment.Left)
        local valLbl = makeLabel(
            row,
            UDim2.new(1, -184, 0, 10),
            UDim2.fromOffset(170, 40),
            tint:Lerp(Color3.new(1, 1, 1), 0.35),
            Enum.TextXAlignment.Right
        )
        slots[i] = { nameLbl, valLbl }
    end

    return function(attrKey: string)
        local list = Players:GetPlayers()
        table.sort(list, function(a, b)
            local va, vb = tonumber(a:GetAttribute(attrKey)) or 0, tonumber(b:GetAttribute(attrKey)) or 0
            return if va == vb then a.UserId < b.UserId else va > vb
        end)
        for i, pair in slots do
            local plr = list[i]
            if plr then
                local raw = tonumber(plr:GetAttribute(attrKey)) or 0
                pair[1].Text = plr.DisplayName
                pair[2].Text = if mode == "duration" then BoardFormat.duration(raw) else BoardFormat.number(raw)
            else
                pair[1].Text, pair[2].Text = "-", ""
            end
        end
    end
end

return BoardDisplay
