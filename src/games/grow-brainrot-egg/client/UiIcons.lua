--!strict
-- 3D ViewportFrame sidebar icons and crisp geometric stat badges (zero OS emojis).

local UiTheme = require(script.Parent.UiTheme)
local ViewportPreview = require(script.Parent.ViewportPreview)
local addAtlasIcon = require(script.Parent.HudIconAtlas)

local UiIcons = {}

local TILE_MODELS: { [string]: { kind: any, id: any, color: Color3 } } = {
    pets = { kind = "pet", id = "pet", color = Color3.fromRGB(52, 198, 255) },
    tools = { kind = "tool", id = "tool", color = Color3.fromRGB(82, 232, 255) },
    eggs = { kind = "egg", id = "egg", color = Color3.fromRGB(82, 255, 168) },
    fuse = { kind = "crystal", id = "crystal", color = Color3.fromRGB(218, 86, 255) },
    book = { kind = "book", id = "book", color = Color3.fromRGB(168, 108, 255) },
    rebirth = { kind = "meteor", id = "meteor", color = Color3.fromRGB(255, 148, 56) },
    avatars = { kind = "helmet", id = 7, color = Color3.fromRGB(255, 96, 198) },
    store = { kind = "store", id = "store", color = Color3.fromRGB(255, 206, 56) },
    plot = { kind = "plot", id = "plot", color = Color3.fromRGB(82, 255, 168) },
    auto = { kind = "auto", id = "auto", color = Color3.fromRGB(82, 255, 168) },
    rewards = { kind = "chest", id = "reward", color = Color3.fromRGB(64, 218, 245) },
    wheel = { kind = "auto", id = "wheel", color = Color3.fromRGB(228, 149, 24) },
    trade = { kind = "pet", id = "trade", color = Color3.fromRGB(92, 224, 112) },
}

local BADGES: { [string]: { code: string, bg: Color3 } } = {
    coins = { code = "$", bg = Color3.fromRGB(246, 188, 24) },
    cps = { code = "+/s", bg = Color3.fromRGB(48, 206, 128) },
    rebirth = { code = "R", bg = Color3.fromRGB(142, 83, 242) },
    boss = { code = "!", bg = Color3.fromRGB(238, 54, 156) },
}

function UiIcons.tileIcon(parent: Instance, kind: string, size: UDim2, pos: UDim2, z: number?): Instance
    local spec = TILE_MODELS[kind]
    if spec then
        local vp = ViewportPreview.attach(parent, { kind = spec.kind, id = spec.id, color = spec.color }, size, pos)
        vp.Name = "Icon3D_" .. kind
        vp.ZIndex = z or vp.ZIndex
        addAtlasIcon(vp, kind)
        return vp
    end
    return UiIcons.badge(parent, kind, size, pos, z)
end

function UiIcons.badge(parent: Instance, kind: string, size: UDim2, pos: UDim2, z: number?): Frame
    local spec = BADGES[kind] or { code = "*", bg = UiTheme.BG_TOP }
    local frame = Instance.new("Frame")
    frame.Name, frame.Size, frame.Position = "Icon_" .. kind, size, pos
    frame.BackgroundColor3, frame.ZIndex, frame.Parent = spec.bg, z or 3, parent
    UiTheme.corner(frame, 8)
    UiTheme.stroke(frame, Color3.new(1, 1, 1), 1.5)

    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.Text, lbl.ZIndex, lbl.Parent = 0.35, spec.code, frame.ZIndex + 1, frame
    addAtlasIcon(frame, kind)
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
