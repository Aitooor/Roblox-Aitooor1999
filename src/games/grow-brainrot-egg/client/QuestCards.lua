--!strict
-- Renders Daily Quest cards inside the Rewards tab with live progress and 1-click claim.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

local QuestCards = {}
type AddCard = (string, Color3, (() -> ())?) -> ()

local function rewardPreview(q: any, t: (string) -> string): string
    local parts: { string } = {}
    if type(q.coins) == "number" and q.coins > 0 then
        table.insert(parts, "+" .. NumberFormat.compact(q.coins) .. " " .. t("coins"))
    end
    if type(q.eggId) == "string" and (q.eggQty or 0) > 0 then
        local egg = Eggs.byId(q.eggId)
        local eggName = if egg then t(egg.nameKey) else q.eggId
        table.insert(parts, "+" .. tostring(q.eggQty) .. " " .. eggName)
    end
    if type(q.freeSpins) == "number" and q.freeSpins > 0 then
        table.insert(parts, "+" .. tostring(q.freeSpins) .. " " .. t("spins"))
    end
    return table.concat(parts, " · ")
end

function QuestCards.unchanged(a: any, b: any): boolean
    local qa, qb = a and a.quests, b and b.quests
    if type(qa) ~= "table" or type(qb) ~= "table" then
        return qa == qb
    end
    if #qa ~= #qb then
        return false
    end
    for i, item in ipairs(qa) do
        local other = qb[i]
        if
            not other
            or item.id ~= other.id
            or item.progress ~= other.progress
            or item.ready ~= other.ready
            or item.claimed ~= other.claimed
        then
            return false
        end
    end
    return true
end

function QuestCards.render(state: any, remotes: { [string]: RemoteEvent }, t: (string) -> string, addCard: AddCard)
    local quests = state.quests
    if type(quests) ~= "table" then
        return
    end
    for _, q in ipairs(quests) do
        local target = math.max(1, tonumber(q.target) or 1)
        local prog = math.min(tonumber(q.progress) or 0, target)
        local claimed = q.claimed == true
        local ready = q.ready == true and not claimed
        local status = if claimed then t("claimed") elseif ready then t("claim") else `{prog}/{target}`
        local color = if ready then UiTheme.GREEN elseif claimed then UiTheme.BG_DARK else UiTheme.BG_TOP
        local title = t(q.titleKey or q.id)
        addCard(
            `{title} ({status})\n{rewardPreview(q, t)}`,
            color,
            if ready
                then function()
                    remotes.ClaimQuest:FireServer(q.id)
                end
                else nil
        )
    end
end

return QuestCards
