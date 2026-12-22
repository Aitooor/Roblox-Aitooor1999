--!strict
-- Pure action handlers triggered when a player steps onto a physical floor pad.
local G = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Brainrots, Eggs, FusionRules = require(G.Brainrots), require(G.Eggs), require(G.FusionRules)
local MeteorMath, Mutations, Tools = require(G.MeteorMath), require(G.Mutations), require(G.Tools)
local inventory, Hub, L = require(G.PetInventory), require(script.Parent.AnalyticsHub), require(G.LocalePack)
local CreatureSpawn, FriendBoostService =
    require(script.Parent.CreatureSpawn), require(script.Parent.FriendBoostService)
local FunnelTracker, PlayerState, QuestService =
    require(script.Parent.FunnelTracker), require(script.Parent.PlayerState), require(script.Parent.QuestService)
local FloorPadActions, rng = {}, Random.new()

function FloorPadActions.hatch(plr: Player, egg: Eggs.Egg, remotes: { [string]: RemoteEvent }, countOpt: number?)
    local count = if countOpt == 3 then 3 else 1
    local p, price = PlayerState.get(plr), Eggs.quote(egg, workspace:GetServerTimeNow())
    if p.hasPaidCurrency and not require(script.Parent.PurchasePolicy).randomAllowed(plr) then
        remotes.ToastMsg:FireClient(plr, L.t(PlayerState.locale(plr), "toast_paid_random"))
        return
    end
    local free = p.starterEgg and egg.id == "meteor_egg" and count == 1 and (p.eggs[egg.id] or 0) > 0
    local total = if free then 0 else price * count
    if free then
        p.starterEgg = false
        p.eggs[egg.id] -= 1
    end
    if p.coins < total then
        require(script.Parent.FallbackOffers).send(plr, remotes, egg.id, egg.nameKey, total)
        return
    end
    p.coins -= total
    if total > 0 then
        Hub.coinSink(plr, total, p.coins, nil, egg.id)
    end
    require(G.Journey).record(p, "hatch", count)
    local luck = PlayerState.luck(p, FriendBoostService.count(plr))
    local results = {}
    for _ = 1, count do
        local roll = MeteorMath.hatchRoll(egg, Brainrots.list(), Mutations.list(), function()
            return rng:NextNumber()
        end, luck, nil)
        local b = Brainrots.byId(roll.creatureId) or Brainrots.list()[1]
        local m = Mutations.byId(roll.mutationId) or Mutations.list()[1]
        Hub.rareHatch(plr, b, m)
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
                Hub.coinSink(plr, tool.cost, p.coins, nil, tool.id)
                FunnelTracker.step(plr, 4, "FirstToolUpgraded")
                remotes.ToastMsg:FireClient(plr, L.t(PlayerState.locale(plr), "toast_new_pickaxe"))
                PlayerState.sync(plr)
            else
                require(script.Parent.FallbackOffers).send(plr, remotes, tool.id, tool.nameKey, tool.cost)
            end
            return
        end
    end
    remotes.ToastMsg:FireClient(plr, L.t(PlayerState.locale(plr), "toast_max_pickaxe"))
end

function FloorPadActions.fuse(plr: Player, remotes: { [string]: RemoteEvent })
    local p = PlayerState.get(plr)
    for _, e in ipairs(p.creatures) do
        local b, nMut = Brainrots.byId(e.creatureId), FusionRules.nextMutation(e.mutationId)
        local m = if nMut then Mutations.byId(nMut) else nil
        if b and m then
            local ok, nextList = FusionRules.apply(p.creatures, b.id, e.mutationId, b.baseCps, m.mult)
            if ok and nextList then
                p.creatures = nextList :: any
                require(G.Journey).record(p, "fusion")
                CreatureSpawn.refresh(plr, p.creatures)
                QuestService.record(plr, "fuse_1", 1)
                remotes.ToastMsg:FireClient(plr, `Fused {b.name}!`)
                PlayerState.sync(plr)
                return
            end
        end
    end
    remotes.ToastMsg:FireClient(plr, L.t(PlayerState.locale(plr), "toast_need_fuse"))
end

function FloorPadActions.rebirth(plr: Player, remotes: { [string]: RemoteEvent })
    require(script.Parent.ConfirmAction).rebirth(plr, remotes)
end

return FloorPadActions
