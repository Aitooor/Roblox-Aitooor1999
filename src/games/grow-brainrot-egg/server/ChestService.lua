--!strict
-- Builds glowing 3D plaza reward chests (Free Hourly + VIP Gold) and handles claims.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ChestRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.ChestRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local MeshHelper = require(script.Parent.MeshHelper)
local PlayerState = require(script.Parent.PlayerState)
local WP = require(script.Parent.WorldPrimitives)

local ChestService = {}
local v, rgb, NEON = Vector3.new, Color3.fromRGB, Enum.Material.Neon
local VIP_OFFER = { itemId = "vip", label = "VIP Tag+Aura", coinCost = 0, robuxPrice = 349 }

local function formatWait(seconds: number): string
    local mins, secs = math.floor(seconds / 60), math.floor(seconds % 60)
    return if mins > 0 then `{mins}m {secs}s` else `{secs}s`
end

local function buildChest(root: Instance, name: string, pos: Vector3, bodyC: Color3, glowC: Color3, title: string)
    WP.part(root, name .. "Pedestal", v(5.4, 1.2, 4.4), pos + v(0, 0.6, 0), rgb(32, 22, 68))
    WP.part(root, name .. "Trim", v(5.7, 0.24, 4.7), pos + v(0, 1.26, 0), glowC, NEON)
    local body = WP.part(root, name, v(4.2, 2.0, 3.0), pos + v(0, 2.3, 0), bodyC)
    if MeshHelper.clone("RewardChest", body, CFrame.new(pos + v(0, 2.75, 0)), glowC, 0.95) then
        body.Transparency = 1
    else
        WP.part(root, name .. "Lid", v(4.4, 0.9, 3.2), pos + v(0, 3.65, 0), glowC, NEON)
        local clasp = WP.part(root, name .. "Clasp", v(0.7, 0.9, 0.4), pos + v(0, 3.1, 1.6), rgb(255, 255, 255), NEON)
        clasp.CanCollide, clasp.CanTouch, clasp.CanQuery = false, false, false
    end
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = glowC, 2.2, 16, body
    WP.sign(body, title, glowC, 3.2)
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
    local freeP =
        buildChest(world, "FreeChest", center + v(-10, 0, 14), rgb(36, 98, 128), rgb(82, 255, 198), "FREE CHEST")
    local vipP = buildChest(world, "VipChest", center + v(10, 0, 14), rgb(120, 82, 18), rgb(255, 212, 68), "VIP CHEST")
    freeP.Triggered:Connect(function(player: Player)
        handleClaim(player, "free_chest", remotes)
    end)
    vipP.Triggered:Connect(function(player: Player)
        handleClaim(player, "vip_chest", remotes)
    end)
end

return ChestService
