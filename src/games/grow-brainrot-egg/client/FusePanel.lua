--!strict
-- Renders the Brainrot Fusion panel: 3x identical creatures -> next mutation tier.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local UiTheme = require(script.Parent.UiTheme)

local FusePanel = {}
type AddCard = (string, Color3, (() -> ())?) -> ()

local NEXT_FALLBACK: { [string]: string } = {
    normal = "gold",
    gold = "ice",
    ice = "neon",
    neon = "rainbow",
    rainbow = "galaxy",
    galaxy = "glitch",
}

local function mutLabel(mutId: string, t: (string) -> string): string
    local m = Mutations.byId(mutId)
    return if m then t(m.nameKey) else mutId
end

local function fallbackStacks(creatures: any): { any }
    local byKey: { [string]: any } = {}
    local out: { any } = {}
    if type(creatures) ~= "table" then
        return out
    end
    for _, c in ipairs(creatures) do
        local nextMut = if type(c) == "table" then NEXT_FALLBACK[c.mutationId] else nil
        if nextMut then
            local key = tostring(c.creatureId) .. ":" .. tostring(c.mutationId)
            local entry = byKey[key]
            if not entry then
                entry = {
                    creatureId = c.creatureId,
                    mutationId = c.mutationId,
                    nextMutationId = nextMut,
                    count = 0,
                    ready = false,
                }
                byKey[key] = entry
                table.insert(out, entry)
            end
            entry.count += 1
            entry.ready = entry.count >= 3
        end
    end
    table.sort(out, function(a, b)
        if a.ready ~= b.ready then
            return a.ready
        end
        return a.count > b.count
    end)
    return out
end

function FusePanel.render(state: any, remotes: { [string]: RemoteEvent }, t: (string) -> string, addCard: AddCard)
    local stacks = if type(state.fuseStacks) == "table" then state.fuseStacks else fallbackStacks(state.creatures)
    local readyCount = 0
    for _, stack in ipairs(stacks) do
        if stack.ready or (stack.count or 0) >= 3 then
            readyCount += 1
        end
    end
    if readyCount == 0 then
        addCard("✨ " .. t("fuse_hint"), Color3.fromRGB(112, 48, 146), nil)
    end
    for _, stack in ipairs(stacks) do
        local b = Brainrots.byId(stack.creatureId)
        local name = if b then b.name else tostring(stack.creatureId)
        local curMut = mutLabel(stack.mutationId, t)
        local nextMut = mutLabel(stack.nextMutationId, t)
        local count = stack.count or 0
        if stack.ready or count >= 3 then
            local label = `⚡ {name} ({curMut} x{count})\n→ {string.upper(nextMut)}! · {t("fuse")}`
            addCard(label, UiTheme.GOLD, function()
                remotes.FuseCreature:FireServer(stack.creatureId, stack.mutationId)
            end)
        else
            addCard(`{name} ({curMut})\n{count}/3 → {nextMut}`, UiTheme.BG_TOP, nil)
        end
    end
end

return FusePanel
