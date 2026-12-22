--!strict
local Journey = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.Journey)
local routes = require(script.Parent.ZoneRoutes)
local prompt = require(script.Parent.RoutePrompt)
local travel = require(script.Parent.SafeTravel)
local state = require(script.Parent.PlayerState)
local confirm = require(script.Parent.ConfirmAction)
local Gates = {}
local cooldown: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local function near(player: Player, part: BasePart): boolean
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    return root ~= nil and root:IsA("BasePart") and (root.Position - part.Position).Magnitude <= 16
end

local function enter(player: Player, part: BasePart, route: any, remotes: any)
    if not near(player, part) or (cooldown[player] or 0) > os.clock() then
        return
    end
    cooldown[player] = os.clock() + 1
    local p = state.get(player)
    local gate = { id = route.id, rebirth = route.zone.reqRebirths, cost = route.cost }
    local function move()
        if not near(player, part) then
            return
        end
        if not Journey.access(p, gate) and p.coins < gate.cost then
            return
        end
        if travel.move(player, route.target) then
            Journey.unlock(p, gate)
            state.sync(player)
        else
            remotes.ToastMsg:FireClient(player, "Landing blocked. Try again.")
        end
    end
    if Journey.access(p, gate) then
        move()
    elseif p.coins < gate.cost then
        require(script.Parent.FallbackOffers).send(player, remotes, "zone_" .. route.id, route.zone.title, gate.cost)
    else
        confirm.ask(player, remotes, {
            kind = "zone",
            name = route.zone.title,
            cost = gate.cost,
            balance = p.coins,
            level = gate.rebirth,
        }, move)
    end
end

function Gates.start(remotes: any)
    local physical = workspace:FindFirstChild("PhysicalMap")
    local world = workspace:FindFirstChild("BrainrotWorld")
    if not world then
        return
    end
    local list = routes.list()
    local scenery = require(script.Parent.ZoneScenery)
    for i, route in list do
        scenery.build(world, route.target - Vector3.new(6, 0, 12), ({ "crystal", "volcano", "galaxy" })[i])
        local gate: BasePart?
        if route.generated then
            local host = world:FindFirstChild("RebirthZones")
            local folder = host and host:FindFirstChild("Zone_" .. route.zone.id)
            local found = folder and folder:FindFirstChild("GateBarrier")
            gate = if found and found:IsA("BasePart") then found else nil
        elseif i < 3 and physical then
            local found = physical:FindFirstChild("ZoneGateBarrier_" .. tostring(route.id))
            gate = if found and found:IsA("BasePart") then found else nil
        elseif physical then
            local island = Instance.new("Folder")
            island.Name, island.Parent = "GalaxyIsland", world
            require(script.Parent.GalaxyIsland).build(island, route.target)
            gate =
                prompt.pad(world, list[2].target + Vector3.new(-10, 0, 0), Color3.fromRGB(191, 99, 255), "GalaxyGate")
        end
        if gate then
            local part = gate
            prompt.attach(part, "Enter", route.zone.title, function(player)
                enter(player, part, route, remotes)
            end)
            local back = if route.generated
                then part.Position - Vector3.new(part.Position.X, 0, part.Position.Z).Unit * 16
                elseif i < 3 then part.Position + Vector3.new(0, -5, 18)
                else list[2].target
            local pad =
                prompt.pad(world, route.target + Vector3.new(0, 0, 7), Color3.fromRGB(74, 236, 208), "ReturnPad")
            prompt.attach(pad, "Return", "Previous area", function(player)
                if near(player, pad) and travel.move(player, back) then
                    cooldown[player] = os.clock() + 1
                end
            end)
        end
    end
end

return Gates
