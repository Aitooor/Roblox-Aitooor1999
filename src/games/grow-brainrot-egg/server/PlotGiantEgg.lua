--!strict
-- Personal Giant Egg gameplay logic: feed essences to grow 5 stages, mutate, and hatch!
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local GiantEggRules = require(RS.Games.GrowBrainrotEgg.GiantEggRules)
local Mutations = require(RS.Games.GrowBrainrotEgg.Mutations)
local PetInventory = require(RS.Games.GrowBrainrotEgg.PetInventory)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)
local buildNest = require(script.Parent.PlotGiantEggModel)
local QuestService = require(script.Parent.QuestService)

local PlotGiantEgg = {}
local nests: { [Player]: any } = {}
local feedCd: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
local rollRareBrainrot = require(script.Parent.GiantEggRoll)

local updateVisual = require(script.Parent.GiantEggVisual)

local function feed(plr: Player, remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    local root = plr.Character and plr.Character.PrimaryPart
    if not root or not nests[plr] or (root.Position - nests[plr].ring.Position).Magnitude > 18 then
        return
    end
    if (feedCd[plr] or 0) > os.clock() then
        return
    end
    feedCd[plr] = os.clock() + 0.65
    local p = PlayerState.get(plr)
    local added, bestMut = GiantEggRules.consumeEssences(p.essences, p.giantEggMutation or "normal")
    if added <= 0 then
        remotes.ToastMsg:FireClient(plr, "\u{26A1} ¡Rompe meteoros para conseguir fragmentos!")
        return
    end
    require(RS.Games.GrowBrainrotEgg.Journey).record(p, "nest")
    table.clear(p.essences)
    p.giantEggEnergy, p.giantEggMutation = (p.giantEggEnergy or 0) + added, bestMut
    local lv, goal = p.giantEggLevel or 1, GiantEggRules.energyGoal(p.giantEggLevel or 1)
    if p.giantEggEnergy >= goal then
        local mut, b = Mutations.byId(bestMut) or Mutations.list()[1], rollRareBrainrot(bestMut)
        local sold, reward = PetInventory(p, b, mut), GiantEggRules.hatchRewardCoins(lv, mut.mult)
        p.collection[b.id] = true
        PlayerState.addCoins(plr, reward + sold)
        if sold <= 0 and #p.creatures <= 12 then
            CreatureSpawn.place(plr, b, mut, #p.creatures)
        end
        p.giantEggEnergy, p.giantEggLevel, p.giantEggMutation = 0, lv + 1, "normal"
        require(script.Parent.JourneyMetrics)(plr, p, "FirstGiantEgg")
        require(script.Parent.FunnelTracker).step(plr, 3, "FirstEggHatched")
        QuestService.record(plr, "hatch_5", 1)
        remotes.Hatched:FireClient(plr, { { id = b.id, mutation = mut.id, sold = sold } })
        remotes.ToastMsg:FireClient(plr, string.format("\u{1F95A} ¡ECLOSIÓN Nv.%d! +%d", lv, reward))
        if announceFn and (b.rarity == "Epic" or b.rarity == "Mythic") then
            announceFn("epic", "HUEVO GIGANTE", plr.DisplayName .. " -> " .. b.name)
        end
    else
        remotes.ToastMsg:FireClient(plr, string.format("+\u{26A1}%d • %d/%d", added, p.giantEggEnergy, goal))
    end
    updateVisual(nests[plr], p)
    PlayerState.sync(plr)
end

function PlotGiantEgg.start(remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    remotes.FeedGiantEgg.OnServerEvent:Connect(function(plr: Player)
        feed(plr, remotes, announceFn)
    end)
    local function mount(plr: Player)
        task.defer(function()
            local plot = PlotBuilder.assign(plr)
            if not plot or nests[plr] then
                return
            end
            local view = buildNest(plot.folder, plot.origin)
            view.prompt.Triggered:Connect(function(p2)
                if p2 == plr then
                    feed(plr, remotes, announceFn)
                end
            end)
            plr:SetAttribute("NestPosition", view.ring.Position)
            view.ring:SetAttribute("NestOwner", plr.UserId)
            nests[plr] = view
            updateVisual(nests[plr], PlayerState.get(plr))
        end)
    end
    Players.PlayerAdded:Connect(mount)
    Players.PlayerRemoving:Connect(function(plr)
        if nests[plr] then
            nests[plr].model:Destroy()
        end
        nests[plr] = nil
    end)
    for _, plr in ipairs(Players:GetPlayers()) do
        mount(plr)
    end
end

return PlotGiantEgg
