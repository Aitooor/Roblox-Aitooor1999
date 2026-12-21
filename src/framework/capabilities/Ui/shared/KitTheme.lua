--!strict
-- Official visual theme tokens for UiKit (TIENDA / PREMIOS reference standard).

local KitTheme = {}

KitTheme.Colors = {
    BgTop = Color3.fromHex("#45277a"),
    BgBottom = Color3.fromHex("#111331"),
    Border = Color3.fromHex("#bc88ff"),
    CardBg = Color3.fromHex("#1f1947"),
    CardBorder = Color3.fromHex("#5c4b9e"),
    TabActive = Color3.fromHex("#ffd84d"),
    TabInactive = Color3.fromHex("#2c2459"),
    CloseRed = Color3.fromHex("#ff4d6d"),
    CloseDark = Color3.fromHex("#b51f3b"),
    TextPrimary = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(204, 198, 236),
    Success = Color3.fromHex("#37e083"),
    Warning = Color3.fromHex("#ffb703"),
    AccentCyan = Color3.fromHex("#49d3ff"),
}

KitTheme.RarityColors = {
    common = Color3.fromHex("#9aa5ce"),
    rare = Color3.fromHex("#49d3ff"),
    epic = Color3.fromHex("#c77dff"),
    legendary = Color3.fromHex("#ffd84d"),
    mythic = Color3.fromHex("#ff4d94"),
    cosmic = Color3.fromHex("#5efce8"),
}

function KitTheme.rarityColor(rarity: string?): Color3
    if type(rarity) ~= "string" then
        return KitTheme.RarityColors.common
    end
    local key = string.lower(rarity)
    return KitTheme.RarityColors[key] or KitTheme.RarityColors.common
end

function KitTheme.computeScale(viewportW: number, viewportH: number): number
    local baseW, baseH = 1280, 720
    local scale = math.min(viewportW / baseW, viewportH / baseH)
    if viewportW <= 760 or viewportH <= 430 then
        return math.clamp(scale * 1.12, 0.56, 0.78)
    end
    return math.clamp(scale, 0.72, 1.12)
end

return KitTheme
