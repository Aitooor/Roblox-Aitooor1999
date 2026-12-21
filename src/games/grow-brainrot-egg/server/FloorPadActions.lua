--!strict
-- Pure action handlers triggered when a player steps onto a physical floor pad.

local RS = game:GetService("ReplicatedStorage")
local G = RS.Games.GrowBrainrotEgg
local Brainrots, Eggs, FusionRules = require(G.Brainrots), require(G.Eggs), require(G.FusionRules)
local MeteorMath, Mutations, Tools = require(G.MeteorMath), require(G.Mutations), require(G.Tools)
local inventory = require(G.PetInventory)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local FriendBoostService = require(script.Parent.FriendBoostService)
local FunnelTracker = require(script.Parent.FunnelTracker)
local PlayerState = require(script.Parent.PlayerState)
local QuestService = require(script.Parent.QuestService)

local FloorPadActions = {}
local rng = Random.new()

function FloorPadActions.hatch(plr: Player, egg: Eggs.Egg, remotes: { [string]: RemoteEvent }, countOpt: number?)
    local count = if countOpt == 3 then 3 else 1
    local p, price = PlayerState.get(plr), Eggs.quote(egg, workspace:GetServerTimeNow())
    local total = price * count
    if p.coins < total then
        remotes.ToastMsg:FireClient(plr, `Need {total - p.coins} more coins!`)
        return
    end
    p.coins -= total
    local luck = PlayerState.luck(p, FriendBoostService.count(plr))
    local results = {}
    for _ = 1, count do
        local roll = MeteorMath.hatchRoll(egg, Brainrots.list(), Mutations.list(), function()
            return rng:NextNumber()
        end, luck, nil)
        local b = Brainrots.byId(roll.creatureId) or Brainrots.list()[1]
        local m = Mutations.byId(roll.mutationId) or Mutations.list()[1]
        local sold = inventory(p, b, m)
        p.collection[b.id] = true
        if sold > 0 then
            PlayerState.addCoins(plr, sold)
        elseif #p.creatures <= 12 then
            CreatureSpawn.place(plr, b, m, #p.creatures)
        end
        p.passXp += 1
        table.insert(results, { id = b.id, mutation = m.id, sold = sold })
    end
    QuestService.record(plr, "hatch_5", count)
    FunnelTracker.step(plr, 3, "FirstEggHatched")
    remotes.Hatched:FireClient(plr, results)
    PlayerState.sync(plr)
end

function FloorPadActions.upgradeTool(plr: Player, remotes: { [string]: RemoteEvent })
    local p = PlayerState.get(plr)
    for _, tool in ipairs(Tools.list()) do
        if not p.ownedTools[tool.id] then
            if p.coins >= tool.cost then
                p.coins, p.ownedTools[tool.id], p.equippedTool = p.coins - tool.cost, true, tool.id
                FunnelTracker.step(plr, 4, "FirstToolUpgraded")
                remotes.ToastMsg:FireClient(plr, "New pickaxe equipped!")
                PlayerState.sync(plr)
            else
                remotes.ToastMsg:FireClient(plr, `Need {tool.cost - p.coins} coins for next pickaxe!`)
            end
            return
        end
    end
    remotes.ToastMsg:FireClient(plr, "MAX pickaxe owned!")
end

function FloorPadActions.fuse(plr: Player, remotes: { [string]: RemoteEvent })
    local p = PlayerState.get(plr)
    for _, e in ipairs(p.creatures) do
        local b, nMut = Brainrots.byId(e.id), FusionRules.nextMutation(e.mutation)
        local m = if nMut then Mutations.byId(nMut) else nil
        if b and m then
            local ok, nextList = FusionRules.apply(p.creatures, b.id, e.mutation, b.baseCps, m.mult)
            if ok and nextList then
                p.creatures = nextList :: any
                CreatureSpawn.refresh(plr, p.creatures)
                QuestService.record(plr, "fuse_1", 1)
                remotes.ToastMsg:FireClient(plr, `Fused {b.name}!`)
                PlayerState.sync(plr)
                return
            end
        end
    end
    remotes.ToastMsg:FireClient(plr, "Need 3 matching pets to fuse!")
end

function FloorPadActions.rebirth(plr: Player, remotes: { [string]: RemoteEvent })
    local p, cost = PlayerState.get(plr), MeteorMath.rebirthCost(PlayerState.get(plr).rebirths)
    if p.coins >= cost then
        p.coins, p.rebirths, p.creatures = 75, p.rebirths + 1, {}
        p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
        CreatureSpawn.refresh(plr, p.creatures)
        FunnelTracker.step(plr, 5, "FirstRebirth")
        remotes.ToastMsg:FireClient(plr, `REBIRTH #{p.rebirths}!`)
        PlayerState.sync(plr)
    else
        remotes.ToastMsg:FireClient(plr, `Need {cost - p.coins} coins to Rebirth!`)
    end
end

return FloorPadActions
