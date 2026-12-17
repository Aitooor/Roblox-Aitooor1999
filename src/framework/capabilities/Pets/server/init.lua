--!strict
-- Pets (server): validates pet purchases/equips via Remotes and spawns a floating
-- 3D companion part with neon eyes that smoothly follows the player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Pets = { Id = "Pets" }
local DEFINITION = { Folder = "Pets", Events = { "State" }, Functions = { "Buy", "Equip" } }
local EQUIPPED_COUNTER = "pet_equipped_index"

type Companion = {
    model: Model,
    body: Part?,
    leftEye: Part?,
    rightEye: Part?,
    isCustomModel: boolean,
    pet: Catalog.Pet,
    currentCFrame: CFrame?,
}

local function hasModelKey(config: any, key: string): boolean
    if type(config) ~= "table" or type(config.AssetKit) ~= "table" or type(config.AssetKit.Models) ~= "table" then
        return false
    end
    return config.AssetKit.Models[key] ~= nil
end

local function makePart(name: string, size: Vector3, color: { number }, material: Enum.Material): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = Color3.fromRGB(color[1], color[2], color[3])
    part.Material = material
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    return part
end

function Pets.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local catalog = Catalog.normalise(ctx.Config)
    local changed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction
    local equipFunction = remotes.Equip :: RemoteFunction

    local folder = Instance.new("Folder")
    folder.Name = "Pets"
    folder.Parent = Workspace

    local companions: { [Player]: Companion } = {}
    local equippedByPlayer: { [Player]: string? } = {}
    local sent: { [Player]: string } = {}
    local watched: { [Player]: { any } } = {}
    local assetKit: any = nil
    local kitConfig: any = nil

    local function destroyCompanion(player: Player)
        local existing = companions[player]
        if existing then
            existing.model:Destroy()
            companions[player] = nil
        end
    end

    local function spawnCompanion(player: Player, pet: Catalog.Pet)
        destroyCompanion(player)

        local startCFrame: CFrame? = nil
        local character = player.Character
        local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
        if root and root:IsA("BasePart") then
            startCFrame = root.CFrame * CFrame.new(3, 2.2, 2.5)
        end

        if assetKit and type(assetKit.spawn) == "function" then
            local key = if hasModelKey(kitConfig, pet.Id)
                then pet.Id
                elseif hasModelKey(kitConfig, "Pet") then "Pet"
                else nil
            if key then
                local customModel = assetKit.spawn(key, startCFrame, folder)
                if customModel ~= nil then
                    customModel.Name = `Pet_{player.UserId}`
                    companions[player] = {
                        model = customModel,
                        body = nil,
                        leftEye = nil,
                        rightEye = nil,
                        isCustomModel = true,
                        pet = pet,
                        currentCFrame = startCFrame,
                    }
                    return
                end
            end
        end

        local model = Instance.new("Model")
        model.Name = `Pet_{player.UserId}`

        local s = pet.Size
        local body = makePart("Body", Vector3.new(s, s, s), pet.Color, Enum.Material.SmoothPlastic)
        body.Parent = model

        local eyeSize = Vector3.new(s * 0.2, s * 0.24, s * 0.12)
        local leftEye = makePart("LeftEye", eyeSize, pet.EyeColor, Enum.Material.Neon)
        leftEye.Parent = model
        local rightEye = makePart("RightEye", eyeSize, pet.EyeColor, Enum.Material.Neon)
        rightEye.Parent = model

        model.PrimaryPart = body
        model.Parent = folder

        companions[player] = {
            model = model,
            body = body,
            leftEye = leftEye,
            rightEye = rightEye,
            isCustomModel = false,
            pet = pet,
            currentCFrame = startCFrame,
        }
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local ownedMap: { [string]: boolean } = {}
        local parts: { string } = {}
        for _, pet in ipairs(catalog) do
            local owned = persistence.hasReward(player, Catalog.ownedKey(pet))
            if owned then
                ownedMap[pet.Id] = true
            end
            table.insert(parts, `{pet.Id}={tostring(owned)}`)
        end
        local equippedId = equippedByPlayer[player]
        local coins = economy.get(player)
        table.insert(parts, `eq={equippedId or "none"}`)
        table.insert(parts, `coins={coins}`)
        return table.concat(parts, ","),
            {
                Pets = Catalog.snapshot(catalog, ownedMap, equippedId),
                Equipped = equippedId,
                Coins = coins,
            }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function equip(player: Player, id: string): (boolean, string?)
        local pet, index = Catalog.find(catalog, id)
        if not pet or not index then
            return false, "unknown pet"
        end
        local owned = persistence.hasReward(player, Catalog.ownedKey(pet))
        local ok, reason = Catalog.canEquip(pet, owned, equippedByPlayer[player])
        if not ok then
            return false, reason
        end
        equippedByPlayer[player] = pet.Id
        persistence.setCounter(player, EQUIPPED_COUNTER, index)
        spawnCompanion(player, pet)
        changed:fire(player, pet.Id)
        push(player)
        return true, nil
    end

    local function purchase(player: Player, id: string): (boolean, string?)
        local pet, index = Catalog.find(catalog, id)
        if not pet or not index then
            return false, "unknown pet"
        end
        local owned = persistence.hasReward(player, Catalog.ownedKey(pet))
        local ok, reason = Catalog.canBuy(pet, owned, economy.get(player))
        if not ok then
            return false, reason
        end

        economy.add(player, -pet.Price, `pet_{pet.Id}`)
        persistence.markReward(player, Catalog.ownedKey(pet))
        equippedByPlayer[player] = pet.Id
        persistence.setCounter(player, EQUIPPED_COUNTER, index)
        spawnCompanion(player, pet)
        changed:fire(player, pet.Id)
        push(player)
        return true, nil
    end

    persistence.loaded:connect(function(player: Player)
        local idx = persistence.get(player).stats[EQUIPPED_COUNTER] or 0
        local pet = if idx >= 1 and idx <= #catalog then catalog[idx] else nil
        if pet and persistence.hasReward(player, Catalog.ownedKey(pet)) then
            equippedByPlayer[player] = pet.Id
            spawnCompanion(player, pet)
        end
        push(player)
        watched[player] = {
            economy.changed:connect(function(changedPlayer: Player)
                if changedPlayer == player then
                    push(player)
                end
            end),
        }
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        destroyCompanion(player)
        equippedByPlayer[player] = nil
        sent[player] = nil
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end)

    local heartbeat = RunService.Heartbeat:Connect(function(dt: number)
        local alpha = math.clamp(dt * 7, 0, 1)
        local bob = math.sin(os.clock() * 3) * 0.45
        for player, companion in pairs(companions) do
            local character = player.Character
            local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
            if root and root:IsA("BasePart") then
                local target = root.CFrame * CFrame.new(3, 2.2 + bob, 2.5)
                local current = companion.currentCFrame or target
                local nextCFrame = current:Lerp(target, alpha)
                companion.currentCFrame = nextCFrame

                if companion.isCustomModel then
                    companion.model:PivotTo(nextCFrame)
                elseif companion.body and companion.leftEye and companion.rightEye then
                    local s = companion.pet.Size
                    companion.body.CFrame = nextCFrame
                    companion.leftEye.CFrame = nextCFrame * CFrame.new(-s * 0.22, s * 0.12, -s * 0.48)
                    companion.rightEye.CFrame = nextCFrame * CFrame.new(s * 0.22, s * 0.12, -s * 0.48)
                end
            end
        end
    end)

    buyFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown pet"
        end
        return purchase(player, id)
    end

    equipFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown pet"
        end
        return equip(player, id)
    end

    return {
        catalog = catalog,
        changed = changed,
        purchase = purchase,
        equip = equip,
        push = push,
        folder = folder,
        heartbeat = heartbeat,
        setAssetKit = function(kit: any, config: any)
            assetKit = kit
            kitConfig = config
        end,
    }
end

function Pets.Start(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    if type(api) == "table" and type(api.setAssetKit) == "function" then
        api.setAssetKit(assetKit, ctx.Config)
    end
end

function Pets.Destroy(_ctx: any, api: any)
    if api.heartbeat then
        api.heartbeat:Disconnect()
    end
    if api.folder then
        api.folder:Destroy()
    end
end

return Pets
