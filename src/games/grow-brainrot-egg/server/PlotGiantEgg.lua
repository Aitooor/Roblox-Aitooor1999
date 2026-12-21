--!strict
-- Personal Giant Egg gameplay logic: feed essences to grow 5 stages, mutate, and hatch!
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Brainrots = require(RS.Games.GrowBrainrotEgg.Brainrots)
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
local rng = Random.new()

local function updateVisual(plr: Player, p: any)
    local n = nests[plr]
    if not n or not n.model.Parent then
        return
    end
    local lv, en, mutId = p.giantEggLevel or 1, p.giantEggEnergy or 0, p.giantEggMutation or "normal"
    local mut, goal = Mutations.byId(mutId) or Mutations.list()[1], GiantEggRules.energyGoal(lv)
    local stage, scale = GiantEggRules.stageFor(en, goal)
    local col = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    pcall(function()
        if n.egg:IsA("Model") then
            n.egg:ScaleTo(scale * 0.85)
        elseif n.egg:IsA("BasePart") then
            n.egg.Size = Vector3.new(3.2, 4.2, 3.2) * scale
        end
    end)
    n.hl.FillColor, n.light.Color, n.lbl.TextColor3 = col, col, col:Lerp(Color3.new(1, 1, 1), 0.35)
    n.lbl.Text =
        string.format("\u{1F95A} HUEVO Nv.%d\nFase %d/5 • %d/%d \u{26A1} • %s", lv, stage, en, goal, mut.id)
end

local function rollRareBrainrot(mutId: string): Brainrots.Brainrot
    local pool, minRank = {}, GiantEggRules.mutationRank(mutId)
    for _, b in ipairs(Brainrots.list()) do
        if b.rarity == "Rare" or b.rarity == "Epic" or (minRank >= 4 and b.rarity == "Mythic") then
            table.insert(pool, b)
        end
    end
    return if #pool > 0 then pool[rng:NextInteger(1, #pool)] else Brainrots.list()[1]
end

local function feed(plr: Player, remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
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
        QuestService.record(plr, "hatch_5", 1)
        remotes.Hatched:FireClient(plr, { { id = b.id, mutation = mut.id, sold = sold } })
        remotes.ToastMsg:FireClient(plr, string.format("\u{1F95A} ¡ECLOSIÓN Nv.%d! +%d", lv, reward))
        if announceFn and (b.rarity == "Epic" or b.rarity == "Mythic") then
            announceFn("epic", "HUEVO GIGANTE", plr.DisplayName .. " -> " .. b.name)
        end
    else
        remotes.ToastMsg:FireClient(plr, string.format("+\u{26A1}%d • %d/%d", added, p.giantEggEnergy, goal))
    end
    updateVisual(plr, p)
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
            view.ring.Touched:Connect(function(hit)
                if Players:GetPlayerFromCharacter(hit.Parent) == plr then
                    feed(plr, remotes, announceFn)
                end
            end)
            nests[plr] = view
            updateVisual(plr, PlayerState.get(plr))
        end)
    end
    Players.PlayerAdded:Connect(mount)
    Players.PlayerRemoving:Connect(function(plr)
        nests[plr] = nil
    end)
    for _, plr in ipairs(Players:GetPlayers()) do
        mount(plr)
    end
end

return PlotGiantEgg
