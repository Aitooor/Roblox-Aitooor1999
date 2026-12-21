--!strict
-- Places stylized 3D reward chests at MapAnchors (nearby-only signs, Spanish labels).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ChestRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.ChestRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local MeshHelper = require(script.Parent.MeshHelper)
local PlayerState = require(script.Parent.PlayerState)
local WP = require(script.Parent.WorldPrimitives)

local ChestService = {}
local v, rgb = Vector3.new, Color3.fromRGB
local VIP_OFFER = { itemId = "vip", label = "VIP + Aura", coinCost = 0, robuxPrice = 349 }

local function anchorPos(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(name) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(fallback.X, 60, fallback.Z), v(0, -120, 0), rp)
    return if hit then hit.Position else fallback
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
    local gui = WP.sign(body, title, glowC, 3.0)
    if gui and gui:IsA("BillboardGui") then
        gui.MaxDistance = 30
    end
    local pp = Instance.new("ProximityPrompt")
    pp.ActionText, pp.ObjectText, pp.RequiresLineOfSight = "Reclamar", title, false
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
            remotes.ToastMsg:FireClient(
                player,
                `{LocalePack.t(loc, spec.id)}: {LocalePack.t(loc, "chest_wait")} {formatWait(waitLeft)}`
            )
        end
        return
    end
    local pa: any = p
    pa.chestClaims = if type(pa.chestClaims) == "table" then pa.chestClaims else {}
    pa.chestClaims[chestId] = now
    local coins = ChestRules.coinReward(spec, p.rebirths)
    PlayerState.addCoins(player, coins)
    p.eggs[spec.eggId] = (p.eggs[spec.eggId] or 0) + 1
    p.freeSpins += spec.spins
    local loc = player.LocaleId
    remotes.ToastMsg:FireClient(
        player,
        `{LocalePack.t(loc, "chest_claimed")} +{coins} {LocalePack.t(loc, "coins")}, +{spec.spins} {LocalePack.t(
            loc,
            "spins"
        )}`
    )
    PlayerState.sync(player)
end

function ChestService.start(_center: Vector3, remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Instance.new("Folder")
    world.Name, world.Parent = "BrainrotWorld", Workspace
    local freeP =
        buildChest(world, "FreeChest", anchorPos("FreeChest", v(-16, 6, 46)), rgb(82, 224, 255), "COFRE GRATIS")
    local vipP = buildChest(world, "VipChest", anchorPos("VipChest", v(16, 6, 46)), rgb(255, 212, 68), "COFRE VIP")
    freeP.Triggered:Connect(function(player: Player)
        handleClaim(player, "free_chest", remotes)
    end)
    vipP.Triggered:Connect(function(player: Player)
        handleClaim(player, "vip_chest", remotes)
    end)
end

return ChestService
