--!strict
-- Places stylized 3D reward chests grounded on Terrain (Free Hourly + VIP Gold) on the sunny plaza.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ChestRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.ChestRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local MeshHelper = require(script.Parent.MeshHelper)
local PlayerState = require(script.Parent.PlayerState)
local WP = require(script.Parent.WorldPrimitives)

local ChestService = {}
local v, rgb = Vector3.new, Color3.fromRGB
local VIP_OFFER = { itemId = "vip", label = "VIP Tag+Aura", coinCost = 0, robuxPrice = 349 }

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(x, 60, z), v(0, -120, 0), rp)
    return if hit then hit.Position.Y else fallback
end

local function formatWait(seconds: number): string
    local mins, secs = math.floor(seconds / 60), math.floor(seconds % 60)
    return if mins > 0 then `{mins}m {secs}s` else `{secs}s`
end

local function buildChest(root: Instance, name: string, pos: Vector3, glowC: Color3, title: string)
    WP.part(
        root,
        name .. "Pedestal",
        v(5.4, 0.8, 4.4),
        pos + v(0, 0.4, 0),
        rgb(168, 158, 146),
        Enum.Material.Cobblestone
    )
    local body = WP.part(root, name, v(4.0, 2.2, 3.0), pos + v(0, 1.9, 0), rgb(168, 118, 62), Enum.Material.Wood)
    if MeshHelper.clone("RewardChest", body, CFrame.new(pos + v(0, 2.35, 0)), nil, 1.05) then
        body.Transparency = 1
    else
        WP.part(root, name .. "Lid", v(4.2, 0.8, 3.2), pos + v(0, 3.0, 0), glowC, Enum.Material.SmoothPlastic)
    end
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = glowC, 1.2, 12, body
    WP.sign(body, title, glowC, 3.0)
    local pp = Instance.new("ProximityPrompt")
    pp.ActionText, pp.ObjectText, pp.RequiresLineOfSight = "Claim", title, false
    pp.MaxActivationDistance, pp.HoldDuration, pp.Parent = 12, 0, body
    return pp
end

local function handleClaim(player: Player, chestId: string, remotes: { [string]: RemoteEvent })
    local spec = ChestRules.byId(chestId)
    if not spec then
        return
    end
    local p, now = PlayerState.get(player), os.time()
    local ok, waitLeft, reason = ChestRules.canClaim(p, chestId, now)
    if not ok then
        if reason == "vip" then
            remotes.RobuxPrompt:FireClient(player, VIP_OFFER)
        elseif reason == "cooldown" then
            local loc = player.LocaleId
            local title = LocalePack.t(loc, spec.id)
            remotes.ToastMsg:FireClient(player, `{title}: {LocalePack.t(loc, "chest_wait")} {formatWait(waitLeft)}`)
        end
        return
    end
    local profileAny: any = p
    profileAny.chestClaims = if type(profileAny.chestClaims) == "table" then profileAny.chestClaims else {}
    profileAny.chestClaims[chestId] = now
    local coins = ChestRules.coinReward(spec, p.rebirths)
    PlayerState.addCoins(player, coins)
    p.eggs[spec.eggId] = (p.eggs[spec.eggId] or 0) + 1
    p.freeSpins += spec.spins
    local loc = player.LocaleId
    local coinLbl, spinLbl = LocalePack.t(loc, "coins"), LocalePack.t(loc, "spins")
    remotes.ToastMsg:FireClient(
        player,
        `{LocalePack.t(loc, "chest_claimed")} +{coins} {coinLbl}, +1, +{spec.spins} {spinLbl}`
    )
    PlayerState.sync(player)
end

function ChestService.start(center: Vector3, remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Instance.new("Folder")
    world.Name, world.Parent = "BrainrotWorld", Workspace
    local fx, fz, vx, vz = center.X - 24, center.Z + 18, center.X + 24, center.Z + 18
    local freeP = buildChest(world, "FreeChest", v(fx, groundY(fx, fz, 5.8), fz), rgb(82, 224, 255), "COFRE GRATIS")
    local vipP = buildChest(world, "VipChest", v(vx, groundY(vx, vz, 5.8), vz), rgb(255, 212, 68), "COFRE VIP")
    freeP.Triggered:Connect(function(player: Player)
        handleClaim(player, "free_chest", remotes)
    end)
    vipP.Triggered:Connect(function(player: Player)
        handleClaim(player, "vip_chest", remotes)
    end)
end

return ChestService
