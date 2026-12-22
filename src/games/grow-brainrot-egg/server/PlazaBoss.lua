--!strict
-- Hybrid Mega-Meteor Boss in the central plaza: rewards all hitters + Top 3 bonus eggs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Patterns = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorPatterns)
local BossArenaVfx = require(script.Parent.BossArenaVfx)
local BossVisual = require(script.Parent.BossVisual)
local PlayerState = require(script.Parent.PlayerState)
local QuestService = require(script.Parent.QuestService)
local PlazaBoss = {}
local activePart: BasePart?, cleanupVfx: (() -> ())? = nil, nil
local hp, maxHp, timeLeft = 0, 1200, 20
local epoch, lastPulse = 0, -1
local damageByKey: { [string]: number }, playerByKey: { [string]: Player } = {}, {}
local function broadcast(remotes: { [string]: RemoteEvent })
    local rows: { { name: string, dmg: number } } = {}
    for k, d in pairs(damageByKey) do
        table.insert(rows, { name = if playerByKey[k] then playerByKey[k].DisplayName else k, dmg = d })
    end
    table.sort(rows, function(a, b)
        return a.dmg > b.dmg
    end)
    remotes.BossSync:FireAllClients({
        active = activePart ~= nil,
        hp = math.max(0, hp),
        maxHp = maxHp,
        top3 = { rows[1], rows[2], rows[3] },
        timeLeft = math.max(0, timeLeft),
        phase = Patterns.bossPhase(hp, maxHp),
    })
end
function PlazaBoss.spawn(center: Vector3, remotes: { [string]: RemoteEvent }, reg: (BasePart, number) -> ())
    if activePart then
        return
    end
    maxHp = math.max(800, 500 + #Players:GetPlayers() * 350)
    hp = maxHp
    for _, player in Players:GetPlayers() do
        player:SetAttribute("PlazaDamage", 0)
    end
    table.clear(damageByKey)
    table.clear(playerByKey)
    local part = BossVisual.create(center)
    activePart = part
    epoch, lastPulse = workspace:GetServerTimeNow(), -1
    part:SetAttribute("PulseEpoch", epoch)
    part:SetAttribute("BossPhase", 1)
    cleanupVfx = BossArenaVfx.attach(part, center)
    reg(part, maxHp)
    broadcast(remotes)
end
function PlazaBoss.onHit(plr: Player, dmg: number, remotes: { [string]: RemoteEvent }, clr: (BasePart) -> (), ann: any)
    if not activePart then
        return
    end
    local key = tostring(plr.UserId)
    damageByKey[key] = (damageByKey[key] or 0) + dmg
    plr:SetAttribute("PlazaDamage", damageByKey[key])
    playerByKey[key] = plr
    QuestService.record(plr, "boss_10", 1)
    hp -= dmg
    activePart:SetAttribute("BossPhase", Patterns.bossPhase(hp, maxHp))
    if hp <= 0 then
        local dead, stopVfx = activePart, cleanupVfx
        activePart, cleanupVfx = nil, nil
        if stopVfx then
            stopVfx()
        end
        clr(dead)
        dead:Destroy()
        for k, r in pairs(MeteorMath.bossRewards(damageByKey, 1200)) do
            local target = playerByKey[k]
            if target and target.Parent then
                PlayerState.addCoins(target, r.coins, Enum.AnalyticsEconomyTransactionType.Gameplay.Name, "plaza_boss")
                require(script.Parent.AnalyticsHub).custom(target, "BossDefeated", damageByKey[k])
                local p = PlayerState.get(target)
                require(script.Parent.BossContribution)(target, p, r, damageByKey[k], remotes)
                p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + r.bonusEggs
                PlayerState.sync(target)
                if r.rank == 1 and ann then
                    ann("mythic", "BOSS TOP #1!", target.DisplayName .. " won +3 Crystal Eggs!")
                end
            end
        end
        timeLeft = 240
    end
    broadcast(remotes)
end
function PlazaBoss.startLoop(center: Vector3, remotes: { [string]: RemoteEvent }, reg: (BasePart, number) -> ())
    task.spawn(function()
        local ticks = 0
        while true do
            task.wait(0.25)
            ticks += 1
            if activePart then
                local phase = Patterns.bossPhase(hp, maxHp)
                local cycle, warning, outer = Patterns.pulse(workspace:GetServerTimeNow(), epoch, phase)
                local elapsed = (workspace:GetServerTimeNow() - epoch) % 8
                if not warning and elapsed >= 5 and lastPulse ~= cycle then
                    lastPulse = cycle
                    for _, player in Players:GetPlayers() do
                        local char = player.Character
                        local root = char and char.PrimaryPart
                        local human = char and char:FindFirstChildOfClass("Humanoid")
                        if root and human and human.Health > 0 then
                            local delta = root.Position - center
                            local radius = Vector2.new(delta.X, delta.Z).Magnitude
                            if radius <= 23 and ((outer and radius >= 10) or (not outer and radius < 10)) then
                                human:TakeDamage(12)
                            end
                        end
                    end
                end
            end
            if not activePart then
                timeLeft -= 0.25
                if timeLeft <= 3 and timeLeft > 2.75 then
                    require(script.Parent.ImpactWarning)(center)
                end
                if timeLeft <= 0 then
                    PlazaBoss.spawn(center, remotes, reg)
                end
            end
            if ticks % 4 == 0 then
                broadcast(remotes)
            end
        end
    end)
end
return PlazaBoss
