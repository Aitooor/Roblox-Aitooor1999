--!strict
-- Spawns collectible crystal meteors in the Plaza during Meteor Shower events.
local Players, ReplicatedStorage = game:GetService("Players"), game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ShowerRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.ShowerRules)
local PlayerState = require(script.Parent.PlayerState)
local MeteorShower = {}
local function grant(player: Player, pos: Vector3, remotes: { [string]: RemoteEvent })
    local p = PlayerState.peek(player)
    if not p then
        return
    end
    local r, msg, mutId = ShowerRules.rollReward(math.random), "", "gold"
    if r.kind == "coins" then
        PlayerState.addCoins(player, r.amount)
        msg = "Meteor: +" .. r.amount .. " Coins"
    elseif r.kind == "essence" then
        p.essence, msg, mutId = (p.essence or 0) + r.amount, "Meteor: +" .. r.amount .. " Essence", "neon"
    else
        local eggId = r.eggId or "meteor_egg"
        p.eggs[eggId], mutId = (p.eggs[eggId] or 0) + 1, "galaxy"
        msg = "Meteor: +1 " .. (if eggId == "neon_egg" then "Neon Egg!" else "Meteor Egg!")
    end
    remotes.HitVfx:FireClient(player, pos, r.amount, mutId, r.kind == "egg")
    remotes.ToastMsg:FireClient(player, msg)
    PlayerState.sync(player)
end
local function spawnCrystal(folder: Folder, center: Vector3, remotes: { [string]: RemoteEvent }, onDone: () -> ())
    local dx, dz = ShowerRules.spawnOffset(math.random)
    local land, part = center + Vector3.new(dx, 1.8, dz), Instance.new("Part")
    local color = if math.random() < 0.35 then Color3.fromRGB(0, 240, 255) else Color3.fromRGB(196, 112, 255)
    local light, prompt = Instance.new("PointLight"), Instance.new("ProximityPrompt")
    part.Name, part.Shape, part.Size = "ShowerMeteor", Enum.PartType.Ball, Vector3.new(3.2, 3.2, 3.2)
    part.Position, part.Anchored, part.CanCollide = land + Vector3.new(0, 34, 0), true, false
    part.Material, part.Color, part.Parent = Enum.Material.Neon, color, folder
    light.Color, light.Brightness, light.Range, light.Parent = color, 2.5, 16, part
    prompt.ActionText, prompt.ObjectText, prompt.MaxActivationDistance = "Collect", "Shower Meteor", 12
    prompt.HoldDuration, prompt.RequiresLineOfSight, prompt.Parent = 0, false, part
    TweenService:Create(part, TweenInfo.new(0.65), { Position = land }):Play()
    local claimed = false
    local function claim(player: Player?)
        if claimed then
            return
        end
        claimed = true
        if player and part.Parent then
            grant(player, part.Position, remotes)
        end
        onDone()
        part:Destroy()
    end
    prompt.Triggered:Connect(claim)
    part.Touched:Connect(function(hit: BasePart)
        local plr = hit.Parent and Players:GetPlayerFromCharacter(hit.Parent)
        if plr then
            claim(plr)
        end
    end)
    task.delay(25, claim, nil)
end
function MeteorShower.start(center: Vector3, remotes: { [string]: RemoteEvent }, announceFn: any): (Player?) -> ()
    local folder, active, endAt, running = Instance.new("Folder"), 0, 0, false
    folder.Name, folder.Parent = "MeteorShower", workspace
    local function dec()
        active = math.max(0, active - 1)
    end
    local function trigger(summoner: Player?)
        local msg = if summoner then summoner.DisplayName .. " summoned a Meteor Shower!" else "Meteor Shower in Plaza!"
        if announceFn then
            announceFn("legendary", "METEOR SHOWER!", msg)
        elseif remotes.GlobalAnnounce then
            remotes.GlobalAnnounce:FireAllClients("legendary", "METEOR SHOWER!", msg)
        end
        endAt = math.max(endAt, os.clock()) + ShowerRules.DURATION
        if running then
            return
        end
        running = true
        task.spawn(function()
            while os.clock() < endAt do
                if active < ShowerRules.MAX_ACTIVE then
                    active += 1
                    spawnCrystal(folder, center, remotes, dec)
                end
                task.wait(ShowerRules.INTERVAL)
            end
            running = false
        end)
    end
    task.spawn(function()
        while true do
            task.wait(ShowerRules.AUTO_EVERY)
            trigger(nil)
        end
    end)
    return trigger
end
return MeteorShower
