--!strict
local Theme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)
local Format = require(script.Parent.NumberFormat)
local Gold = Theme.GOLD
local blue = Theme.BG_TOP
local sections = {
    { "daily", "rewards" },
    { "wheel", "wheel" },
    { "quests", "book" },
    { "season", "avatars" },
    { "codes", "book" },
    { "mastery", "pets" },
    { "playtime", "rewards" },
}
local milestones = { "2m", "5m", "10m", "15m", "25m", "45m" }

return function(tab: string, state: any, remotes: any, t: any, add: any, navigate: any)
    if tab == "rewards" then
        for i, section in ipairs(sections) do
            local id, art = section[1], section[2]
            local sub = if id == "wheel" then "\n×" .. tostring(state.freeSpins or 0) else ""
            add(text(id) .. sub, if i <= 2 then Gold else blue, function()
                navigate(id)
            end, art)
        end
    elseif tab == "wheel" then
        local spins = state.freeSpins or 0
        local left = math.max(0, math.ceil((state.nextFreeSpin or 0) - workspace:GetServerTimeNow()))
        if spins > 0 or left == 0 then
            add(t("spin_now") .. "\n" .. (if spins > 0 then "×" .. spins else t("free")), Gold, function()
                remotes.SpinWheel:FireServer()
            end, "wheel")
        else
            add(text("next_spin") .. "\n" .. Format.timer(left), blue, nil, "wheel")
            add(text("five_spins"), blue, function()
                navigate("product:spins_x5")
            end, "coins")
        end
        add(t("odds"), blue, function()
            navigate("spin_odds")
        end, "book")
    elseif tab == "quests" then
        require(script.Parent.QuestCards).render(state, remotes, t, add)
    elseif tab == "mastery" then
        require(script.Parent.MasteryCards).render(state, remotes, t, add)
    elseif tab == "playtime" then
        for i, label in ipairs(milestones) do
            local claimed = state.claimedPlaytime and state.claimedPlaytime[tostring(i)]
            add(
                label .. "\n" .. (if claimed then t("claimed") else t("claim")),
                if claimed then Theme.GREEN else blue,
                function()
                    remotes.ClaimPlaytime:FireServer(i)
                end
            )
        end
    elseif tab == "season" then
        require(script.Parent.SeasonCards).render(state, remotes, t, add, navigate)
    else
        return tab == "daily" or tab == "codes"
    end
    return true
end
