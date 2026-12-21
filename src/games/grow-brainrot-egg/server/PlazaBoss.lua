--!strict
-- Hybrid Mega-Meteor Boss in the central plaza: rewards all hitters + Top 3 bonus eggs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local BossArenaVfx = require(script.Parent.BossArenaVfx)
local PlayerState = require(script.Parent.PlayerState)
local QuestService = require(script.Parent.QuestService)
local PlazaBoss = {}
local activePart: BasePart?, cleanupVfx: (() -> ())? = nil, nil
local hp, maxHp, timeLeft = 0, 1200, 20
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
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MegaMeteorBoss", Enum.PartType.Ball, Vector3.new(14, 14, 14)
    part.Position, part.Anchored, part.Material = center + Vector3.new(0, 4.5, 0), true, Enum.Material.Neon
    part.Color = Color3.fromRGB(255, 76, 178)
    part:SetAttribute("IsMeteor", true)
    part:SetAttribute("IsBoss", true)
    part.Parent, activePart = Workspace, part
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
                PlayerState.addCoins(target, r.coins)
                local p = PlayerState.get(target)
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
        while true do
            task.wait(1)
            if not activePart then
                timeLeft -= 1
                if timeLeft <= 0 then
                    PlazaBoss.spawn(center, remotes, reg)
                end
            end
            broadcast(remotes)
        end
    end)
end
return PlazaBoss
