--!strict
-- Top-center live weather pill and active boost timers (never overlaps 3D archways).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FriendBoost = require(ReplicatedStorage.Games.GrowBrainrotEgg.FriendBoost)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local StatusBanner = {}

local function makePill(parent: Instance, order: number, color: Color3, stroke: Color3): TextLabel
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.LayoutOrder = UDim2.fromOffset(206, 30), order
    lbl.BackgroundColor3, lbl.TextColor3 = color, UiTheme.TEXT
    lbl.Font, lbl.TextSize, lbl.TextTruncate = Enum.Font.GothamBlack, 13, Enum.TextTruncate.AtEnd
    lbl.Parent = parent
    UiTheme.corner(lbl, 10)
    UiTheme.stroke(lbl, stroke, 2)
    return lbl
end

function StatusBanner.build(gui: ScreenGui, t: (string) -> string, _onTeleport: (string) -> ()): any
    local row = Instance.new("Frame")
    row.Name, row.BackgroundTransparency, row.Size = "StatusBanner", 1, UDim2.fromOffset(440, 32)
    row.AnchorPoint, row.Position, row.Parent = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 68), gui

    local list = Instance.new("UIListLayout")
    list.FillDirection, list.Padding, list.Parent = Enum.FillDirection.Horizontal, UDim.new(0, 8), row
    list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center

    local weatherLbl = makePill(row, 1, UiTheme.BG_DARK, UiTheme.BORDER)
    weatherLbl.Text = "☀️ " .. t("climate_clear")
    local boostLbl = makePill(row, 2, Color3.fromRGB(48, 28, 92), UiTheme.GOLD)
    boostLbl.TextColor3, boostLbl.Visible = UiTheme.GOLD, false

    local coinEnd, luckEnd = 0, 0
    local lastClimate: any = nil
    local function applyClimate(climate: any)
        if type(climate) ~= "table" then
            weatherLbl.Text = "☀️ " .. t("climate_clear")
            return
        end
        lastClimate = climate
        local name, mult = t(climate.nameKey or "climate_clear"), tonumber(climate.mult) or 1
        local prefix = if climate.id == "clear" then "☀️ " else "⚡ "
        weatherLbl.Text = prefix .. string.upper(name) .. (if mult > 1 then " x" .. tostring(mult) else "")
        local c = climate.color
        weatherLbl.TextColor3 = if type(c) == "table" and #c >= 3
            then Color3.fromRGB(c[1], c[2], c[3])
            else UiTheme.TEXT
    end
    local function refreshBoost()
        local now = os.clock()
        local cLeft, lLeft = math.max(0, math.floor(coinEnd - now)), math.max(0, math.floor(luckEnd - now))
        local friends = (Players.LocalPlayer:GetAttribute("FriendsInServer") :: number?) or 0
        local parts: { string } = {}
        if cLeft > 0 then
            table.insert(parts, "⚡5x " .. NumberFormat.timer(cLeft))
        end
        if lLeft > 0 then
            table.insert(parts, "🍀 " .. NumberFormat.timer(lLeft))
        end
        if friends > 0 then
            table.insert(parts, "👥 " .. FriendBoost.label(friends))
        end
        boostLbl.Visible = #parts > 0
        if #parts > 0 then
            boostLbl.Text = table.concat(parts, " | ")
        end
    end
    task.spawn(function()
        while row.Parent do
            task.wait(1)
            refreshBoost()
        end
    end)

    return {
        setClimate = applyClimate,
        refresh = function()
            applyClimate(lastClimate)
            refreshBoost()
        end,
        setState = function(s: any)
            local now = os.clock()
            coinEnd, luckEnd = now + (tonumber(s.coinBoostLeft) or 0), now + (tonumber(s.luckBoostLeft) or 0)
            refreshBoost()
        end,
    }
end

return StatusBanner
