--!strict
local theme = require(script.Parent.UiTheme)
local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
return function(grid: ScrollingFrame, s: any, r: any, t: any, card: any)
    local daily = s.daily
    if not daily then
        return
    end
    local title = (if es then "Día " else "Day ") .. daily.index .. "/7"
    local reward = if daily.index == 7
        then t("egg_glitch")
        else "+" .. daily.index .. (if es then " giro(s)" else " spin(s)")
    card(
        title .. "\n" .. (if daily.ready then reward else t("owned")),
        if daily.ready then theme.GOLD else theme.BG_DARK,
        function()
            if daily.ready then
                r.DailyReward:FireServer()
            end
        end
    )
    local box = Instance.new("TextBox")
    box.Name = "EventCode"
    box.Text = ""
    box.PlaceholderText = if es then "Código" else "Code"
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderColor3 = Color3.fromRGB(205, 195, 248)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 18
    box.BackgroundColor3 = theme.BG_DARK
    box.ClearTextOnFocus = false
    box.Parent = grid
    box.LayoutOrder = #grid:GetChildren()
    theme.corner(box, 12)
    local function redeem()
        if #box.Text > 0 and #box.Text <= 32 then
            r.RedeemCode:FireServer(box.Text)
        end
    end
    box.FocusLost:Connect(function(enter)
        if enter then
            redeem()
        end
    end)
    card(if es then "Canjear" else "Redeem", theme.GREEN, redeem)
end
