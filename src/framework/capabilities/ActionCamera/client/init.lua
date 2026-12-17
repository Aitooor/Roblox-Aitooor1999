--!strict
-- ActionCamera (client): multi-view camera (TopDown, Isometric, ThirdPerson, OverShoulder,
-- ThirdPersonWide, FirstPerson, FirstPersonBob) with ground aim ring and optional view switcher.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local ActionCamera = { Id = "ActionCamera" }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local MODE_LABELS: { [CameraSpec.CameraMode]: string } = {
    TopDown = "Top-Down",
    Isometric = "Isometric",
    ThirdPerson = "Third-Person",
    OverShoulder = "Over-Shoulder",
    ThirdPersonWide = "Third-Person Wide",
    FirstPerson = "First-Person",
    FirstPersonBob = "First-Person Bob",
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function makeAimRing(radius: number): Part
    local ring = Instance.new("Part")
    ring.Name = "ActionAimRing"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.CastShadow = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 196, 72)
    ring.Transparency = 0.65
    ring.Size = Vector3.new(0.12, radius * 2, radius * 2)
    ring.Parent = Workspace
    return ring
end

local function buildCamButton(theme: Theme.Spec): (ScreenGui, TextButton)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "ActionCameraUi"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local btn = Instance.new("TextButton")
    btn.Name = "CamToggle"
    btn.AnchorPoint = Vector2.new(1, 1)
    btn.Position = UDim2.new(1, -184, 1, -24)
    btn.Size = UDim2.fromOffset(76, 48)
    btn.BackgroundColor3 = colour(theme.Surface)
    btn.BorderSizePixel = 0
    btn.Text = "CAM"
    btn.Font = fontEnum(theme.Font)
    btn.TextSize = theme.ButtonSize
    btn.TextColor3 = colour(theme.Text)
    btn.Selectable = true
    btn.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner))
    corner.Parent = btn

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = colour(theme.Accent)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.25
        stroke.Parent = btn
    end

    return gui, btn
end

local function isScriptableMode(mode: CameraSpec.CameraMode): boolean
    return mode == "TopDown" or mode == "Isometric"
end

local function applyPlayerModeDefaults(player: Player, mode: CameraSpec.CameraMode, spec: CameraSpec.Spec)
    local preset = CameraSpec.PRESETS[mode]
    local cam = Workspace.CurrentCamera
    local fov = if mode == spec.Mode then spec.Fov else preset.Fov
    local minZoom = if mode == spec.Mode then spec.MinZoom else preset.MinZoom
    local maxZoom = if mode == spec.Mode then spec.MaxZoom else preset.MaxZoom

    if cam then
        cam.FieldOfView = fov
        if isScriptableMode(mode) then
            cam.CameraType = Enum.CameraType.Scriptable
        else
            cam.CameraType = Enum.CameraType.Custom
        end
    end

    if mode == "FirstPerson" or mode == "FirstPersonBob" then
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    else
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = minZoom
        player.CameraMaxZoomDistance = maxZoom
    end

    local char = player.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if hum then
        if mode == "OverShoulder" then
            hum.CameraOffset = Vector3.new(2.2, 1.5, 0)
        else
            hum.CameraOffset = Vector3.zero
        end
    end
end

function ActionCamera.Init(ctx: any): any
    local spec = CameraSpec.resolve(ctx.Config)
    local theme = Theme.normalise(ctx.Config)
    local ring = if spec.ShowAimRing then makeAimRing(spec.RingRadius) else nil

    local camGui: ScreenGui? = nil
    local camBtn: TextButton? = nil
    if spec.AllowSwitch then
        local g, b = buildCamButton(theme)
        camGui = g
        camBtn = b
    end

    local currentMode: CameraSpec.CameraMode = spec.Mode
    local player = Players.LocalPlayer

    local api: any = {
        spec = spec,
        ring = ring,
        camGui = camGui,
        camBtn = camBtn,
        connections = {} :: { RBXScriptConnection },
        running = true,
        bobPhase = 0,
        feedback = nil :: any,
    }

    local function setMode(mode: CameraSpec.CameraMode)
        if not CameraSpec.isValidMode(mode) then
            return
        end
        currentMode = mode
        applyPlayerModeDefaults(player, currentMode, spec)
    end

    local function getMode(): CameraSpec.CameraMode
        return currentMode
    end

    api.setMode = setMode
    api.getMode = getMode

    return api
end

function ActionCamera.Start(ctx: any, api: any)
    local spec: CameraSpec.Spec = api.spec
    local player = Players.LocalPlayer
    api.feedback = ctx.get("Feedback")

    api.setMode(api.getMode())

    local function cycleView()
        local nextM = CameraSpec.nextMode(api.getMode(), spec.CycleModes)
        api.setMode(nextM)
        if api.feedback and api.feedback.notify then
            api.feedback.notify(`Camera: {MODE_LABELS[nextM] or nextM}`)
        end
    end

    if spec.AllowSwitch then
        if api.camBtn then
            table.insert(api.connections, (api.camBtn :: TextButton).Activated:Connect(cycleView))
        end
        table.insert(
            api.connections,
            UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
                if gameProcessed then
                    return
                end
                if input.KeyCode == Enum.KeyCode.V then
                    cycleView()
                end
            end)
        )
    end

    table.insert(
        api.connections,
        player.CharacterAdded:Connect(function()
            if api.running then
                task.defer(function()
                    if api.running then
                        api.setMode(api.getMode())
                    end
                end)
            end
        end)
    )

    table.insert(
        api.connections,
        RunService.RenderStepped:Connect(function(dt: number)
            if not api.running then
                return
            end
            local mode: CameraSpec.CameraMode = api.getMode()
            local preset = CameraSpec.PRESETS[mode]
            local cam = Workspace.CurrentCamera
            local char = player.Character
            local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
            local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil

            if not cam or not root or not root:IsA("BasePart") then
                return
            end

            if isScriptableMode(mode) then
                cam.CameraType = Enum.CameraType.Scriptable
                cam.FieldOfView = if mode == spec.Mode then spec.Fov else preset.Fov

                local height = if mode == spec.Mode then spec.Height else preset.Height
                local backOffset = if mode == spec.Mode then spec.BackOffset else preset.BackOffset
                local sideOffset = if mode == spec.Mode then spec.SideOffset else preset.SideOffset
                if mode == "Isometric" and sideOffset == 0 then
                    sideOffset = backOffset
                end

                local focusPos = root.Position + Vector3.new(0, 1.5, 0)
                local desiredPos = focusPos + Vector3.new(sideOffset, height, backOffset)
                local desiredCFrame = CFrame.lookAt(desiredPos, focusPos)
                local alpha = math.clamp(dt * spec.Smoothness, 0, 1)
                cam.CFrame = cam.CFrame:Lerp(desiredCFrame, alpha)

                if api.ring then
                    api.ring.Transparency = 0.65
                    api.ring.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.9, root.Position.Z)
                        * CFrame.Angles(0, 0, math.rad(90))
                end
            else
                if api.ring then
                    api.ring.Transparency = 1
                end
                if cam.CameraType ~= Enum.CameraType.Custom then
                    cam.CameraType = Enum.CameraType.Custom
                end
                cam.FieldOfView = if mode == spec.Mode then spec.Fov else preset.Fov

                if hum then
                    if mode == "OverShoulder" then
                        hum.CameraOffset = Vector3.new(2.2, 1.5, 0)
                    elseif mode == "FirstPersonBob" then
                        local horizSpeed =
                            Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
                        local bobIntensity = if mode == spec.Mode then spec.BobIntensity else preset.BobIntensity
                        if horizSpeed > 1.0 and bobIntensity > 0 then
                            api.bobPhase += dt * math.clamp(horizSpeed * 0.65, 6, 14)
                            local bobY = math.sin(api.bobPhase) * bobIntensity
                            local bobX = math.cos(api.bobPhase * 0.5) * bobIntensity * 0.5
                            hum.CameraOffset =
                                hum.CameraOffset:Lerp(Vector3.new(bobX, bobY, 0), math.clamp(dt * 12, 0, 1))
                        else
                            hum.CameraOffset = hum.CameraOffset:Lerp(Vector3.zero, math.clamp(dt * 10, 0, 1))
                        end
                    else
                        hum.CameraOffset = Vector3.zero
                    end
                end
            end
        end)
    )
end

function ActionCamera.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.ring then
        api.ring:Destroy()
        api.ring = nil
    end
    if api.camGui then
        api.camGui:Destroy()
        api.camGui = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
    end
    local player = Players.LocalPlayer
    if player then
        player.CameraMode = Enum.CameraMode.Classic
        local char = player.Character
        local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
        if hum then
            hum.CameraOffset = Vector3.zero
        end
    end
end

return ActionCamera
