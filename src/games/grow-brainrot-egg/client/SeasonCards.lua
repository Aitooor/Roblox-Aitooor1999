--!strict
local shared = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Season = require(shared.Season)
local Eggs = require(shared.Eggs)
local QuestCards = require(script.Parent.QuestCards)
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
        and QuestCards.unchanged(a, b)
end
function Cards.render(s: any, r: any, t: any, card: any, navigate: (string) -> ())
    local xp = s.passXp or 0
    local max = Season.tiers * Season.step
    card((t("pass")) .. "\n" .. xp .. " / " .. max .. " XP", theme.GOLD)
    if not s.passPremium then
        card("Premium", theme.BG_TOP, function()
            navigate("product:season_pass_premium")
        end, "avatars")
    end
    if xp < max then
        card(t("skip"), theme.BG_TOP, function()
            navigate("product:skip_pass_tier")
        end, "auto")
    end
    for i = 1, Season.tiers do
        for _, paid in { false, true } do
            local egg, qty = Season.reward(i, paid)
            local got = (s.seasonClaims or {})[Season.key(i, paid)]
            local ready = xp >= i * Season.step and (not paid or s.passPremium) and not got
            local title = if paid then "Premium" else t("free")
            local spec = assert(Eggs.byId(egg))
            local label = if got then t("claimed") else "×" .. qty .. " · " .. i * Season.step .. " XP"
            local color = if ready then theme.GREEN elseif got then theme.BG_DARK else theme.BG_TOP
            card(
                title .. " " .. i .. "\n" .. label,
                color,
                if ready
                    then function()
                        r.ClaimSeason:FireServer(i, paid)
                    end
                    else nil,
                { kind = "egg", id = egg, color = Color3.fromRGB(spec.color[1], spec.color[2], spec.color[3]) }
            )
        end
    end
end
return Cards
