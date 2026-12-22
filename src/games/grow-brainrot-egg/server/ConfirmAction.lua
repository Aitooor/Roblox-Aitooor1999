--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Journey = require(shared.Journey)
local Math = require(shared.MeteorMath)
local State = require(script.Parent.PlayerState)
local pending: { [Player]: any } = {}
local Confirm = {}

function Confirm.ask(player: Player, r: any, details: any, run: () -> ())
    local now = os.clock()
    local old = pending[player]
    if old and now - old.created < 0.6 then
        return
    end
    local id = game.HttpService:GenerateGUID(false)
    pending[player] = { id = id, created = now, run = run }
    r.ConfirmAction:FireClient(player, id, details)
end

function Confirm.rebirth(player: Player, r: any)
    local p = State.get(player)
    local level = p.rebirths
    local cost = Math.rebirthCost(level)
    if p.challengeDone and p.coins < cost then
        require(script.Parent.FallbackOffers).send(player, r, "rebirth", "rebirth", cost)
        return
    end
    Confirm.ask(player, r, {
        kind = "rebirth",
        level = level + 1,
        cost = cost,
        count = #p.creatures,
        balance = p.coins,
        challenge = Journey.target(level),
        ready = p.challengeDone,
        factor = Math.rebirthMultiplier(level + 1),
        damage = require(shared.RebirthZones).multiplierFor(level + 1),
    }, function()
        if Journey.ascend(p, level, cost) then
            require(script.Parent.FunnelTracker).step(player, 5, "FirstRebirth")
            require(script.Parent.AnalyticsHub).custom(player, "RebirthCompleted", p.rebirths)
            if p.rebirths == 2 then
                require(script.Parent.JourneyMetrics)(player, p, "SecondRebirth")
            end
            State.sync(player)
            r.ToastMsg:FireClient(player, "R" .. p.rebirths .. "  •  +1 💎")
        end
    end)
end

function Confirm.start(r: any)
    r.DoRebirth.OnServerEvent:Connect(function(player: Player)
        Confirm.rebirth(player, r)
    end)
    r.ConfirmAction.OnServerEvent:Connect(function(player: Player, id: any, ok: any)
        local entry = pending[player]
        if not entry or id ~= entry.id then
            return
        end
        pending[player] = nil
        if ok == true and os.clock() - entry.created <= 20 and State.peek(player) then
            entry.run()
        end
    end)
    game.Players.PlayerRemoving:Connect(function(player)
        pending[player] = nil
    end)
end
return Confirm
