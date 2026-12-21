--!strict
-- Live mutant weather pill, active boost timers, and 1-click PLOT/PLAZA teleport.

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
    row.Name, row.BackgroundTransparency = "StatusBanner", 1
    row.Size = UDim2.fromOffset(560, 32)
    row.AnchorPoint, row.Position, row.Parent = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 114), gui

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Horizontal
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.VerticalAlignment = Enum.VerticalAlignment.Center
    list.Padding, list.Parent = UDim.new(0, 8), row

    local weatherLbl = makePill(row, 1, UiTheme.BG_DARK, UiTheme.BORDER)
    weatherLbl.Text = "☀️ " .. t("climate_clear")
    local boostLbl = makePill(row, 2, Color3.fromRGB(48, 28, 92), UiTheme.GOLD)
    boostLbl.TextColor3, boostLbl.Visible = UiTheme.GOLD, false

    local nextDest = "plot"
    local tpBtn = UiTheme.pillButton(
        row,
        "🏠 " .. t("plot"),
        Color3.fromRGB(84, 52, 168),
        UDim2.new(),
        UDim2.fromOffset(118, 30)
    )
    tpBtn.Name, tpBtn.LayoutOrder, tpBtn.TextScaled, tpBtn.TextSize = "TeleportPlotBtn", 3, false, 14
    tpBtn.Activated:Connect(function()
        onTeleport(nextDest)
        nextDest = if nextDest == "plot" then "plaza" else "plot"
        tpBtn.Text = if nextDest == "plot" then "🏠 " .. t("plot") else "🌟 " .. t("plaza")
    end)

    local coinEnd, luckEnd = 0, 0
    local function refreshBoost()
        local now = os.clock()
        local cLeft, lLeft = math.max(0, math.floor(coinEnd - now)), math.max(0, math.floor(luckEnd - now))
        local parts: { string } = {}
        if cLeft > 0 then
            table.insert(parts, "⚡2x " .. NumberFormat.timer(cLeft))
        end
        if lLeft > 0 then
            table.insert(parts, "🍀 " .. NumberFormat.timer(lLeft))
        end
        boostLbl.Visible = #parts > 0
        if #parts > 0 then
            boostLbl.Text = table.concat(parts, " | ")
        end
    end
    task.spawn(function()
        while row.Parent do
            task.wait(1)
            if boostLbl.Visible then
                refreshBoost()
            end
        end
    end)

    return {
        setClimate = function(climate: any)
            if type(climate) ~= "table" then
                return
            end
            local name = t(climate.nameKey or "climate_clear")
            local mult = tonumber(climate.mult) or 1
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
