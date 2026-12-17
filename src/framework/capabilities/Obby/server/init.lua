--!strict
-- Obby (server): builds deterministic 3D course in Workspace.Obby (platforms,
-- killbricks, jump pads, checkpoints), saves highest checkpoint in Persistence,
-- teleports on lava touch, and grants coins on new checkpoints/finish.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Course = require(ReplicatedStorage.Framework.Capability.Obby.Course)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Obby = { Id = "Obby" }

local function makePart(name: string, position: { number }, size: { number }, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Anchored = true
    part.Parent = parent
    return part
end

local function buildCheckpointTag(cp: Course.Checkpoint, parent: Part)
    local gui = Instance.new("BillboardGui")
    gui.Name = "CheckpointTag"
    gui.Size = UDim2.fromOffset(150, 50)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.Parent = parent

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = if cp.IsFinish then Color3.fromRGB(255, 220, 80) else Color3.fromRGB(120, 235, 255)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = if cp.IsFinish
        then `FINISH\n+{cp.Reward} Coins`
        elseif cp.Reward > 0 then `Checkpoint {cp.Index}\n+{cp.Reward} Coins`
        else `Start (CP {cp.Index})`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label
end

function Obby.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local course = Course.normalise(ctx.Config)
    local checkpointReached = Signal.new()

    local folder = Instance.new("Folder")
    folder.Name = "Obby"
    folder.Parent = Workspace

    local lavaDebounce: { [Player]: boolean } = {}
    local jumpDebounce: { [Player]: boolean } = {}

    local function highestCheckpointFor(player: Player): number
        local stats = persistence.get(player).stats
        local saved = stats[Course.STAGE_COUNTER]
        if type(saved) == "number" and saved >= 1 then
            return saved
        end
        return 1
    end

    local function teleportToCheckpoint(player: Player, index: number)
        local character = player.Character
        if not character then
            return
        end
        local pos = Course.checkpointPosition(course, index)
        character:PivotTo(CFrame.new(pos[1], pos[2], pos[3]))
    end

    for _, platform in ipairs(course.Platforms) do
        local part = makePart(`Platform_{platform.Id}`, platform.Position, platform.Size, folder)
        part.Color = Color3.fromRGB(platform.Color[1], platform.Color[2], platform.Color[3])
        part.Material = Enum.Material.SmoothPlastic
    end

    for _, killbrick in ipairs(course.Killbricks) do
        local part = makePart(`Killbrick_{killbrick.Id}`, killbrick.Position, killbrick.Size, folder)
        part.Color = Color3.fromRGB(255, 65, 45)
        part.Material = Enum.Material.Neon
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player or lavaDebounce[player] then
                return
            end
            lavaDebounce[player] = true
            teleportToCheckpoint(player, highestCheckpointFor(player))
            task.delay(0.5, function()
                lavaDebounce[player] = nil
            end)
        end)
    end

    for _, jumpPad in ipairs(course.JumpPads) do
        local part = makePart(`JumpPad_{jumpPad.Id}`, jumpPad.Position, jumpPad.Size, folder)
        part.Color = Color3.fromRGB(80, 255, 175)
        part.Material = Enum.Material.Neon
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player or jumpDebounce[player] or not character then
                return
            end
            local root = character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                jumpDebounce[player] = true
                local vel = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(vel.X, jumpPad.BoostVelocity, vel.Z)
                task.delay(0.35, function()
                    jumpDebounce[player] = nil
                end)
            end
        end)
    end

    for _, cp in ipairs(course.Checkpoints) do
        local part = makePart(`Checkpoint_{cp.Index}`, cp.Position, cp.Size, folder)
        part.Color = if cp.IsFinish then Color3.fromRGB(255, 205, 60) else Color3.fromRGB(75, 210, 255)
        part.Material = Enum.Material.Neon
        part.CanCollide = false
        buildCheckpointTag(cp, part)

        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            local current = highestCheckpointFor(player)
            if Course.canAdvanceCheckpoint(current, cp.Index) then
                persistence.setCounter(player, Course.STAGE_COUNTER, cp.Index)
                if cp.Reward > 0 then
                    economy.add(player, cp.Reward, `obby_cp_{cp.Index}`)
                end
                if cp.IsFinish and not persistence.hasReward(player, "obby_finish") then
                    persistence.markReward(player, "obby_finish")
                end
                checkpointReached:fire(player, cp.Index, cp.IsFinish)
            end
        end)
    end

    local function bindCharacter(player: Player)
        player.CharacterAdded:Connect(function()
            task.wait(0.1)
            teleportToCheckpoint(player, highestCheckpointFor(player))
        end)
        if player.Character then
            task.spawn(function()
                task.wait(0.1)
                teleportToCheckpoint(player, highestCheckpointFor(player))
            end)
        end
    end

    Players.PlayerAdded:Connect(bindCharacter)
    for _, player in ipairs(Players:GetPlayers()) do
        bindCharacter(player)
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        lavaDebounce[player] = nil
        jumpDebounce[player] = nil
    end)

    return {
        course = course,
        checkpointReached = checkpointReached,
        highestCheckpointFor = highestCheckpointFor,
        teleportToCheckpoint = teleportToCheckpoint,
        folder = folder,
    }
end

function Obby.Destroy(_ctx: any, api: any)
    if api.folder then
        api.folder:Destroy()
    end
end

return Obby
