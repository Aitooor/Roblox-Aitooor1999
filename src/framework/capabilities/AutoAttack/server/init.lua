--!strict
-- AutoAttack (server): Archero-style server-authoritative auto-archer loop.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Targeting = require(ReplicatedStorage.Framework.Capability.AutoAttack.Targeting)
local PlayerFire = require(script.PlayerFire)
local Projectiles = require(script.Projectiles)

local AutoAttack = { Id = "AutoAttack" }

function AutoAttack.Init(ctx: any): any
    local settings = Targeting.resolve(ctx.Config)
    local folder = Instance.new("Folder")
    folder.Name = "Projectiles"
    folder.Parent = Workspace

    return {
        settings = settings,
        folder = folder,
        running = true,
        connection = nil :: RBXScriptConnection?,
    }
end

function AutoAttack.Start(ctx: any, api: any)
    local enemies = ctx.get("Enemies")
    local progress = ctx.get("Progress")
    if not enemies then
        return
    end

    local settings: Targeting.Settings = api.settings
    local nextShotAt: { [Player]: number } = {}
    local projectiles: { Projectiles.Projectile } = {}

    api.connection = RunService.Heartbeat:Connect(function(dt: number)
        if not api.running then
            return
        end
        Projectiles.stepAll(projectiles, dt, settings.ProjectileSpeed, enemies)
        PlayerFire.stepAll(enemies, progress, settings, api.folder, nextShotAt, projectiles, os.clock())
    end)
end

function AutoAttack.Destroy(_ctx: any, api: any)
    api.running = false
    if api.connection then
        api.connection:Disconnect()
    end
    api.folder:Destroy()
end

return AutoAttack
