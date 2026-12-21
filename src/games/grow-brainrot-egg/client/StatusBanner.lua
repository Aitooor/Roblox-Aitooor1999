--!strict
-- Live mutant weather pill, active boost timers, friend bonus, and 1-click PLOT/PLAZA teleport.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FriendBoost = require(ReplicatedStorage.Games.GrowBrainrotEgg.FriendBoost)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local StatusBanner = {}

local function makePill(parent: Instance, order: number, color: Color3, stroke: Color3): TextLabel
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.LayoutOrder = UDim2.fromOffset(196, 30), order
    lbl.BackgroundColor3, lbl.TextColor3 = color, UiTheme.TEXT
    lbl.Font, lbl.TextSize, lbl.TextTruncate = Enum.Font.GothamBlack, 13, Enum.TextTruncate.AtEnd
    lbl.Parent = parent
    UiTheme.corner(lbl, 10)
    UiTheme.stroke(lbl, stroke, 2)
    return lbl
end

function StatusBanner.build(gui: ScreenGui, t: (string) -> string, onTeleport: (string) -> ()): any
    local row = Instance.new("Frame")
    row.Name, row.BackgroundTransparency, row.Size = "StatusBanner", 1, UDim2.fromOffset(560, 32)
    row.AnchorPoint, row.Position, row.Parent = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 114), gui

    local list = Instance.new("UIListLayout")
    list.FillDirection, list.Padding, list.Parent = Enum.FillDirection.Horizontal, UDim.new(0, 8), row
    list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center

    local weatherLbl = makePill(row, 1, UiTheme.BG_DARK, UiTheme.BORDER)
    weatherLbl.Text = "☀️ " .. t("climate_clear")
    local boostLbl = makePill(row, 2, Color3.fromRGB(48, 28, 92), UiTheme.GOLD)
    boostLbl.TextColor3, boostLbl.Visible = UiTheme.GOLD, false

    local nextDest = "plot"
    local purple, sz = Color3.fromRGB(84, 52, 168), UDim2.fromOffset(118, 30)
    local tpBtn = UiTheme.pillButton(row, "🏠 " .. t("plot"), purple, UDim2.new(), sz)
    tpBtn.Name, tpBtn.LayoutOrder, tpBtn.TextScaled, tpBtn.TextSize = "TeleportPlotBtn", 3, false, 14
    tpBtn.Visible = false
    tpBtn.Activated:Connect(function()
        onTeleport(nextDest)
        nextDest = if nextDest == "plot" then "plaza" else "plot"
        tpBtn.Text = if nextDest == "plot" then "🏠 " .. t("plot") else "🌟 " .. t("plaza")
    end)

    local coinEnd, luckEnd = 0, 0
    local function refreshBoost()
        local now = os.clock()
        local cLeft, lLeft = math.max(0, math.floor(coinEnd - now)), math.max(0, math.floor(luckEnd - now))
        local friends = (Players.LocalPlayer:GetAttribute("FriendsInServer") :: number?) or 0
        local parts: { string } = {}
        if cLeft > 0 then
            table.insert(parts, "⚡2x " .. NumberFormat.timer(cLeft))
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
        setClimate = function(climate: any)
            if type(climate) ~= "table" then
                return
            end
            local name, mult = t(climate.nameKey or "climate_clear"), tonumber(climate.mult) or 1
            local prefix = if climate.id == "clear" then "☀️ " else "⚡ "
            weatherLbl.Text = prefix .. string.upper(name) .. (if mult > 1 then " x" .. tostring(mult) else "")
            local c = climate.color
            weatherLbl.TextColor3 = if type(c) == "table" and #c >= 3
                then Color3.fromRGB(c[1], c[2], c[3])
                else UiTheme.TEXT
        end,
        setState = function(s: any)
            local now = os.clock()
            coinEnd, luckEnd = now + (tonumber(s.coinBoostLeft) or 0), now + (tonumber(s.luckBoostLeft) or 0)
            refreshBoost()
        end,
    }
end

return StatusBanner
