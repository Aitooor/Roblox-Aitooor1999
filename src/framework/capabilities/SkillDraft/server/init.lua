--!strict
-- SkillDraft (server): authoritative 3-card roguelike draft between waves.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cards = require(ReplicatedStorage.Framework.Capability.SkillDraft.Cards)

local SkillDraft = { Id = "SkillDraft" }
local DEFINITION = { Folder = "SkillDraft", Events = { "Offer", "Pick" }, Functions = {} }

function SkillDraft.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local offerEvent = remotes.Offer :: RemoteEvent
    local pickEvent = remotes.Pick :: RemoteEvent

    local pending: { [Player]: { [string]: boolean } } = {}

    return {
        offerEvent = offerEvent,
        pickEvent = pickEvent,
        pending = pending,
    }
end

function SkillDraft.Start(ctx: any, api: any)
    local enemies = ctx.get("Enemies")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    local function offerTo(player: Player)
        local rolled = Cards.roll(3, math.random)
        local allowed: { [string]: boolean } = {}
        for _, card in ipairs(rolled) do
            allowed[card.Id] = true
        end
        api.pending[player] = allowed
        api.offerEvent:FireClient(player, rolled)
    end

    api.pickEvent.OnServerEvent:Connect(function(player: Player, cardId: any)
        if type(cardId) ~= "string" then
            return
        end
        local allowed = api.pending[player]
        if not allowed or not allowed[cardId] then
            return
        end
        local card = Cards.find(cardId)
        if not card then
            return
        end
        api.pending[player] = nil

        if card.Effect == "coins" then
            if economy then
                economy.add(player, card.Amount, "skill_draft")
            end
        elseif string.sub(card.Effect, 1, 8) == "upgrade_" then
            if progress then
                progress.add(player, card.Effect, card.Amount)
            end
        elseif card.Effect == "walk_speed" then
            local char = player.Character
            local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
            if hum then
                hum.WalkSpeed += card.Amount
            end
        elseif card.Effect == "heal_max" then
            local char = player.Character
            local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
            if hum then
                hum.MaxHealth += card.Amount
                hum.Health = hum.MaxHealth
            end
        end
    end)

    if enemies then
        enemies.waveCleared:connect(function(_attacker: Player?, _wave: number)
            for _, player in ipairs(Players:GetPlayers()) do
                offerTo(player)
            end
        end)
    end

    if ctx.Players then
        ctx.Players.leaving:connect(function(player: Player)
            api.pending[player] = nil
        end)
    end
end

function SkillDraft.Destroy(_ctx: any, api: any)
    table.clear(api.pending)
end

return SkillDraft
