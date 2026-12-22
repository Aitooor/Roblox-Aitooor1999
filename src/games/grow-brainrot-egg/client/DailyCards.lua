--!strict
local theme = require(script.Parent.UiTheme)
return function(widget: ((Frame) -> GuiObject) -> (), s: any, r: any, t: any, card: any)
    local daily = s.daily
    if not daily then
        return
    end
    local title = (t("day") .. " ") .. daily.index .. "/7"
    local reward = if daily.index == 7 then t("egg_glitch") else "+" .. daily.index .. (" " .. t("spins"))
    card(
        title .. "\n" .. (if daily.ready then reward else t("claimed")),
        if daily.ready then theme.GOLD else theme.BG_DARK,
        function()
            if daily.ready then
                r.DailyReward:FireServer()
            end
        end
    )
    require(script.Parent.CodeEntry)(widget, r, t, card)
end
