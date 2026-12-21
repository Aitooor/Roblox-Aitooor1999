--!strict
-- Renders permanent Mastery / Achievement cards inside the Rewards tab.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local MasteryCatalog = require(ReplicatedStorage.Games.GrowBrainrotEgg.MasteryCatalog)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local MasteryCards = {}
type AddCard = (string, Color3, (() -> ())?) -> ()

local function rewardText(reward: MasteryCatalog.MasteryReward, t: (string) -> string): string
    local parts: { string } = {}
    if reward.coins and reward.coins > 0 then
        table.insert(parts, "+" .. NumberFormat.compact(reward.coins) .. " " .. t("coins"))
    end
    if reward.eggId and reward.eggCount and reward.eggCount > 0 then
        local egg = Eggs.byId(reward.eggId)
        local eggName = if egg then t(egg.nameKey) else reward.eggId
        table.insert(parts, "+" .. tostring(reward.eggCount) .. " " .. eggName)
    end
    if reward.spins and reward.spins > 0 then
        table.insert(parts, "+" .. tostring(reward.spins) .. " " .. t("spins"))
    end
    return table.concat(parts, " · ")
end

function MasteryCards.render(state: any, remotes: { [string]: RemoteEvent }, t: (string) -> string, addCard: AddCard)
    local claimedMap = if type(state) == "table" and type(state.claimedMastery) == "table"
        then state.claimedMastery
        else {}
    local summary = if type(state) == "table" and type(state.mastery) == "table" then state.mastery else nil
    for _, spec in ipairs(MasteryCatalog.list()) do
        local row = if summary then summary[spec.id] else nil
        local prog = if row then tonumber(row.progress) or 0 else MasteryCatalog.progress(state, spec)
        prog = math.min(prog, spec.goal)
        local claimed = if row then row.claimed == true else claimedMap[spec.id] == true
        local ready = if row then row.ready == true and not claimed else not claimed and prog >= spec.goal
        local status = if claimed
            then t("claimed")
            elseif ready then t("claim")
            else NumberFormat.compact(prog) .. "/" .. NumberFormat.compact(spec.goal)
        local color = if ready then UiTheme.GREEN elseif claimed then UiTheme.BG_DARK else UiTheme.BG_TOP
        addCard(
            `{spec.label} ({status})\n{rewardText(spec.reward, t)}`,
            color,
            if ready
                then function()
                    remotes.ClaimMastery:FireServer(spec.id)
                end
                else nil
        )
    end
end

return MasteryCards
