--!strict
local Players = game:GetService("Players")
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Rules = require(shared.GiantEggRules)
local Mutations = require(shared.Mutations)
local Inventory = require(shared.PetInventory)
local State = require(script.Parent.PlayerState)
local Plots = require(script.Parent.PlotBuilder)
local Milestones = require(script.Parent.PlotMilestones)
local Confirm = require(script.Parent.ConfirmAction)
local buildNest = require(script.Parent.PlotGiantEggModel)
local updateVisual = require(script.Parent.GiantEggVisual)
local roll = require(script.Parent.GiantEggRoll)
local nests: { [Player]: any } = {}
local cooldown: { [Player]: number } = {}
local GiantEgg = {}

local function nearby(player: Player): boolean
    local root = player.Character and player.Character.PrimaryPart
    return root ~= nil and nests[player] ~= nil and (root.Position - nests[player].ring.Position).Magnitude <= 18
end

local function feed(player: Player, id: string, count: number, remotes: any, announce: any)
    if not nearby(player) or (cooldown[player] or 0) > os.clock() then
        return
    end
    local p = State.get(player)
    if id ~= "reserve" then
        if count <= 0 or count > (p.essences[id] or 0) or Rules.energyOf(id) == 0 then
            return
        end
    elseif count ~= 0 then
        return
    end
    cooldown[player] = os.clock() + 0.65
    local reserve = Rules.reserve(p)
    if id ~= "reserve" then
        Rules.add(reserve, id, count)
        p.essences[id] -= count
    end
    require(shared.Journey).record(p, "nest")
    local reveals = {}
    local lv = p.giantEggLevel or 1
    for _ = 1, 5 do
        local mutation = Rules.hatch(reserve, lv)
        if not mutation then
            break
        end
        local mut = Mutations.byId(mutation) or Mutations.list()[1]
        local b = roll(mutation)
        local sold = Inventory(p, b, mut)
        p.collection[b.id] = true
        State.addCoins(player, Rules.hatchRewardCoins(lv, mut.mult) + sold)
        table.insert(reveals, { id = b.id, mutation = mut.id, sold = sold })
        if announce and (b.rarity == "Epic" or b.rarity == "Mythic") then
            announce("epic", "HUEVO GIGANTE", player.DisplayName .. " -> " .. b.name)
        end
        lv += 1
    end
    p.giantEggReserve, p.giantEggLevel = reserve, lv
    p.giantEggEnergy = Rules.total(reserve)
    p.giantEggMutation = Rules.dominant(reserve)
    if #reveals > 0 then
        require(script.Parent.CreatureSpawn).refresh(player, p.creatures)
        require(script.Parent.JourneyMetrics)(player, p, "FirstGiantEgg")
        require(script.Parent.FunnelTracker).step(player, 3, "FirstEggHatched")
        require(script.Parent.QuestService).record(player, "hatch_5", #reveals)
        remotes.Hatched:FireClient(player, reveals)
    end
    updateVisual(nests[player], p)
    State.sync(player)
end

function GiantEgg.start(remotes: any, announce: any)
    remotes.FeedGiantEgg.OnServerEvent:Connect(function(player: Player, id: any, count: any)
        if
            not nearby(player)
            or type(id) ~= "string"
            or type(count) ~= "number"
            or count ~= math.floor(count)
            or count < 0
            or count > 10000
            or (id ~= "reserve" and (Rules.energyOf(id) == 0 or count == 0))
        then
            return
        end
        local p = State.get(player)
        if id ~= "reserve" and (p.essences[id] or 0) < count then
            return
        end
        local energy = Rules.energyOf(id) * count
        if energy == 0 and Rules.total(Rules.reserve(p)) < Rules.energyGoal(p.giantEggLevel or 1) then
            return
        end
        Confirm.ask(player, remotes, {
            kind = "feed",
            name = id,
            count = count,
            energy = energy,
            cost = 0,
            balance = p.coins,
        }, function()
            feed(player, id, count, remotes, announce)
        end)
    end)
    local function mount(player: Player)
        task.defer(function()
            local plot = Plots.assign(player)
            if not plot or nests[player] then
                return
            end
            local view = buildNest(plot.folder, plot.origin)
            nests[player] = view
            Milestones.mount(player, plot.folder, view.ring.Position)
            Milestones.update(player, State.get(player).collection)
            view.prompt.Triggered:Connect(function(who)
                if who == player then
                    remotes.FeedGiantEgg:FireClient(player)
                end
            end)
            player:SetAttribute("NestPosition", view.ring.Position)
            view.ring:SetAttribute("NestOwner", player.UserId)
            updateVisual(view, State.get(player))
        end)
    end
    Players.PlayerAdded:Connect(mount)
    Players.PlayerRemoving:Connect(function(player)
        Milestones.remove(player)
        if nests[player] then
            nests[player].model:Destroy()
        end
        nests[player], cooldown[player] = nil, nil
    end)
    for _, player in Players:GetPlayers() do
        mount(player)
    end
end

return GiantEgg
