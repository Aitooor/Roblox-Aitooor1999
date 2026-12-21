--!strict
-- Clean vector-style badge emblems (zero OS emojis) for HUD tiles and stat pills.

local UiTheme = require(script.Parent.UiTheme)

local UiIcons = {}

local BADGES: { [string]: { code: string, bg: Color3 } } = {
    tools = { code = "PK", bg = Color3.fromRGB(36, 98, 198) },
    eggs = { code = "EG", bg = Color3.fromRGB(28, 152, 98) },
    fuse = { code = "FX", bg = Color3.fromRGB(168, 42, 214) },
    book = { code = "BK", bg = Color3.fromRGB(116, 48, 198) },
    rebirth = { code = "RB", bg = Color3.fromRGB(204, 102, 18) },
    avatars = { code = "AV", bg = Color3.fromRGB(198, 38, 134) },
    store = { code = "R$", bg = Color3.fromRGB(212, 146, 12) },
    rewards = { code = "RW", bg = Color3.fromRGB(24, 154, 188) },
    trade = { code = "TR", bg = Color3.fromRGB(52, 158, 52) },
    coins = { code = "C", bg = Color3.fromRGB(246, 188, 24) },
    cps = { code = "/S", bg = Color3.fromRGB(48, 206, 128) },
    boss = { code = "B", bg = Color3.fromRGB(238, 54, 156) },
}

function UiIcons.badge(parent: Instance, kind: string, size: UDim2, pos: UDim2): Frame
    local spec = BADGES[kind] or { code = "?", bg = UiTheme.BG_TOP }
    local frame = Instance.new("Frame")
    frame.Name = "Icon_" .. kind
    frame.Size, frame.Position = size, pos
    frame.BackgroundColor3, frame.ZIndex, frame.Parent = spec.bg, 3, parent
    UiTheme.corner(frame, 8)
    UiTheme.stroke(frame, Color3.new(1, 1, 1), 1.5)

    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.Text, lbl.ZIndex, lbl.Parent = 0.35, spec.code, 4, frame
    return frame
end

function UiIcons.diamond(parent: Instance, color: Color3, size: number, pos: UDim2): Frame
    local d = Instance.new("Frame")
    d.Size, d.Position, d.Rotation = UDim2.fromOffset(size, size), pos, 45
    d.AnchorPoint = Vector2.new(0.5, 0.5)
    d.BackgroundColor3, d.ZIndex, d.Parent = color, 3, parent
    UiTheme.corner(d, 3)
    UiTheme.stroke(d, Color3.new(1, 1, 1), 1.5)
    return d
end

return UiIcons
