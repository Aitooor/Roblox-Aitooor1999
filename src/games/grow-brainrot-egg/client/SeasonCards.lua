--!strict
local shared = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Season = require(shared.Season)
local Eggs = require(shared.Eggs)
local theme = require(script.Parent.UiTheme)

local Cards = {}
local function same(a: any, b: any): boolean
    for key, value in a or {} do
        if not b or b[key] ~= value then
            return false
        end
    end
    return true
end
function Cards.unchanged(a: any, b: any): boolean
    return a.passXp == b.passXp
        and a.passPremium == b.passPremium
        and a.freeSpins == b.freeSpins
        and same(b.daily, a.daily)
        and same(b.seasonClaims, a.seasonClaims)
        and same(b.claimedPlaytime, a.claimedPlaytime)
end
function Cards.render(s: any, r: any, t: any, card: any)
    local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
    local xp = s.passXp or 0
    local max = Season.tiers * Season.step
    card((if es then "PASE" else "PASS") .. "\n" .. xp .. " / " .. max .. " XP", theme.GOLD)
    if not s.passPremium then
        card("Premium + #7\nR$ 299", theme.BG_TOP, function()
            r.BuyRobuxItem:FireServer("season_pass_premium")
        end)
    end
    if xp < max then
        card((if es then "Saltar nivel" else "Skip tier") .. "\nR$ 39", theme.BG_TOP, function()
            r.BuyRobuxItem:FireServer("skip_pass_tier")
        end)
    end
    for i = 1, Season.tiers do
        card((if es then "Nivel " else "Tier ") .. i .. "\n" .. i * Season.step .. " XP", theme.BG_DARK)
        for _, paid in { false, true } do
            local egg, qty = Season.reward(i, paid)
            local got = (s.seasonClaims or {})[Season.key(i, paid)]
            local ready = xp >= i * Season.step and (not paid or s.passPremium) and not got
            local title = if paid then "Premium" elseif es then "Gratis" else "Free"
            local label = if got then t("owned") else t(assert(Eggs.byId(egg)).nameKey) .. " x" .. qty
            local color = if ready then theme.GREEN elseif got then theme.BG_DARK else theme.BG_TOP
            card(
                title .. " " .. i .. "\n" .. label,
                color,
                if ready
                    then function()
                        r.ClaimSeason:FireServer(i, paid)
                    end
                    else nil
            )
        end
    end
end
return Cards
