--!strict
-- Renders Collection Book milestone reward cards (5 / 10 / 15 / 20 discovered).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionRewards = require(ReplicatedStorage.Games.GrowBrainrotEgg.CollectionRewards)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local MilestoneCards = {}

function MilestoneCards.render(
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?) -> ()
)
    local collection = state.collection or {}
    local claimed = state.claimedMilestones or {}
    local discovered = CollectionRewards.discoveredCount(collection)
    for _, m in ipairs(CollectionRewards.list()) do
        local isClaimed = claimed[tostring(m.count)] == true
        local ready = CollectionRewards.canClaim(collection, claimed, m.count)
        local rewardTxt = "+" .. NumberFormat.compact(m.coins) .. " " .. t("coins")
        if m.luckBonus and m.luckBonus > 0 then
            rewardTxt ..= " · +" .. tostring(math.floor(m.luckBonus * 100)) .. "% 🍀"
        end
        local status = if isClaimed
            then t("claimed")
            elseif ready then t("claim")
            else tostring(discovered) .. "/" .. tostring(m.count)
        local color = if ready then UiTheme.GREEN elseif isClaimed then UiTheme.BG_DARK else UiTheme.BG_TOP
        addCard(
            m.label .. " (" .. status .. ")\n" .. rewardTxt,
            color,
            if ready
                then function()
                    remotes.ClaimMilestone:FireServer(m.count)
                end
                else nil
        )
    end
end

return MilestoneCards
