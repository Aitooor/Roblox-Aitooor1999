--!strict
local Icons = require(script.Parent.UiIcons)
local Preview = require(script.Parent.ViewportPreview)
local Theme = require(script.Parent.UiTheme)

local DEFAULT = {
    pets = "pets",
    eggs = "eggs",
    egg = "eggs",
    egg_options = "auto",
    pet_options = "pets",
    tools = "tools",
    book = "book",
    fuse = "fuse",
    avatars = "avatars",
    rewards = "rewards",
    wheel = "wheel",
    quests = "book",
    mastery = "rewards",
    playtime = "rewards",
    season = "rewards",
    codes = "book",
    rebirth = "rebirth",
    trade = "trade",
    store = "store",
    passes = "avatars",
    upgrades = "fuse",
    coin_packs = "coins",
    robux = "coins",
    odds = "eggs",
    spin_odds = "wheel",
    enchant_odds = "fuse",
    settings = "auto",
}

return function(parent: GuiObject, tab: string, preview: any, tint: Color3)
    local art = Instance.new("Frame")
    art.Name, art.Size, art.Position = "CardArt", UDim2.fromOffset(93, 93), UDim2.fromOffset(7, 7)
    art.BackgroundColor3, art.ZIndex, art.Parent = Color3.fromRGB(20, 15, 48):Lerp(tint, 0.26), 6, parent
    Theme.corner(art, 15)
    Theme.gloss(art, art.BackgroundColor3)
    local size, pos = UDim2.new(1, -8, 1, -8), UDim2.fromOffset(4, 4)
    if type(preview) == "table" then
        local viewport = Preview.attach(art, preview, size, pos)
        viewport.ZIndex = 8
    else
        local icon = if type(preview) == "string" then preview else DEFAULT[tab] or DEFAULT[tab:match("^(%a+):") or ""]
        Icons.tileIcon(art, icon or "store", size, pos, 8)
    end
end
