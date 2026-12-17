--!strict
-- Npc (server): spawns stylized anchored NPC rigs in Workspace.Npcs with floating
-- nameplates and ProximityPrompts that fire Npc/Interact to the interacting player.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Dialog = require(ReplicatedStorage.Framework.Capability.Npc.Dialog)

local Npc = { Id = "Npc" }
local DEFINITION = { Folder = "Npc", Events = { "Interact" }, Functions = {} }
local COOLDOWN_SECONDS = 0.4

local function makePart(
    name: string,
    size: Vector3,
    cframe: CFrame,
    color: Color3,
    parent: Instance,
    canCollide: boolean
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = canCollide
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function buildNameplate(head: BasePart, npc: Dialog.NpcSpec)
    local gui = Instance.new("BillboardGui")
    gui.Name = "Nameplate"
    gui.Size = UDim2.fromOffset(180, 52)
    gui.StudsOffset = Vector3.new(0, 2.2, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 60
    gui.Parent = head

    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.fromScale(1, 1)
    container.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
    container.BackgroundTransparency = 0.15
    container.BorderSizePixel = 0
    container.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(120, 220, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.25
    stroke.Parent = container

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NpcName"
    nameLabel.Size = UDim2.fromScale(1, 0.58)
    nameLabel.Position = UDim2.fromScale(0, 0.04)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextColor3 = Color3.fromRGB(240, 246, 255)
    nameLabel.TextScaled = true
    nameLabel.Text = npc.Name
    nameLabel.Parent = container

    local roleLabel = Instance.new("TextLabel")
    roleLabel.Name = "NpcRole"
    roleLabel.Size = UDim2.fromScale(1, 0.36)
    roleLabel.Position = UDim2.fromScale(0, 0.6)
    roleLabel.BackgroundTransparency = 1
    roleLabel.Font = Enum.Font.GothamBold
    roleLabel.TextColor3 = Color3.fromRGB(120, 220, 255)
    roleLabel.TextScaled = true
    roleLabel.Text = npc.Role
    roleLabel.Parent = container
end

local function spawnNpcRig(npc: Dialog.NpcSpec, parent: Instance): (Model, ProximityPrompt)
    local model = Instance.new("Model")
    model.Name = npc.Id

    local basePos = Vector3.new(npc.Position[1], npc.Position[2], npc.Position[3])
    local rootCf = CFrame.new(basePos)

    local torsoColor = Color3.fromRGB(54, 110, 200)
    local limbColor = Color3.fromRGB(36, 48, 76)
    local skinColor = Color3.fromRGB(238, 200, 170)
    local accentColor = Color3.fromRGB(255, 200, 80)

    local torso = makePart("Torso", Vector3.new(2, 2, 1), rootCf, torsoColor, model, true)
    local head = makePart("Head", Vector3.new(1.3, 1.3, 1.3), rootCf * CFrame.new(0, 1.75, 0), skinColor, model, false)
    makePart("Hat", Vector3.new(1.5, 0.35, 1.5), rootCf * CFrame.new(0, 2.55, 0), accentColor, model, false)
    makePart("LeftArm", Vector3.new(0.8, 1.9, 0.8), rootCf * CFrame.new(-1.5, 0, 0), torsoColor, model, false)
    makePart("RightArm", Vector3.new(0.8, 1.9, 0.8), rootCf * CFrame.new(1.5, 0, 0), torsoColor, model, false)
    makePart("LeftLeg", Vector3.new(0.9, 2, 0.9), rootCf * CFrame.new(-0.5, -2, 0), limbColor, model, true)
    makePart("RightLeg", Vector3.new(0.9, 2, 0.9), rootCf * CFrame.new(0.5, -2, 0), limbColor, model, true)

    model.PrimaryPart = torso
    buildNameplate(head, npc)

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TalkPrompt"
    prompt.ActionText = "Talk"
    prompt.ObjectText = npc.Name
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = torso

    model.Parent = parent
    return model, prompt
end

function Npc.Init(ctx: any): any
    local npcs = Dialog.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local interactEvent = remotes.Interact :: RemoteEvent

    local folder = Instance.new("Folder")
    folder.Name = "Npcs"
    folder.Parent = Workspace

    local connections: { RBXScriptConnection } = {}
    local lastUsed: { [Player]: number } = {}

    for _, npc in ipairs(npcs) do
        local _model, prompt = spawnNpcRig(npc, folder)
        local conn = prompt.Triggered:Connect(function(player: Player)
            local now = os.clock()
            if lastUsed[player] and now - lastUsed[player] < COOLDOWN_SECONDS then
                return
            end
            lastUsed[player] = now
            interactEvent:FireClient(player, {
                Id = npc.Id,
                Name = npc.Name,
                Role = npc.Role,
                OpenTab = npc.OpenTab,
                Greeting = npc.Greeting,
            })
        end)
        table.insert(connections, conn)
    end

    return {
        folder = folder,
        connections = connections,
        count = #npcs,
    }
end

function Npc.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" then
        return
    end
    if type(api.connections) == "table" then
        for _, conn in ipairs(api.connections) do
            conn:Disconnect()
        end
        api.connections = {}
    end
    if api.folder then
        api.folder:Destroy()
        api.folder = nil
    end
end

return Npc
