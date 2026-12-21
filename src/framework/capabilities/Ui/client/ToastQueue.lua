--!strict
-- ToastQueue: single global non-overlapping animated notification queue.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local ToastQueue = {}

type Entry = { text: string, accent: Color3, duration: number }

local queue: { Entry } = {}
local active = false
local cachedGui: ScreenGui? = nil

local function getGui(): ScreenGui?
    if cachedGui and cachedGui.Parent then
        return cachedGui
    end
    local plr = Players.LocalPlayer
    local pg = if plr then plr:FindFirstChild("PlayerGui") else nil
    if not pg then
        return nil
    end
    local existing = pg:FindFirstChild("FrameworkToastGui")
    if existing and existing:IsA("ScreenGui") then
        cachedGui = existing
        return existing
    end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "FrameworkToastGui", false, 60
    gui.Parent = pg
    cachedGui = gui
    return gui
end

local function showNext()
    if active or #queue == 0 then
        return
    end
    local gui = getGui()
    if not gui then
        return
    end
    active = true
    local entry = table.remove(queue, 1) :: Entry

    local pill = Instance.new("TextLabel")
    pill.AnchorPoint, pill.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, -56)
    pill.Size, pill.BorderSizePixel = UDim2.fromOffset(360, 44), 0
    pill.BackgroundColor3, pill.BackgroundTransparency = Color3.fromRGB(24, 18, 52), 0.08
    pill.Font, pill.TextSize, pill.TextColor3, pill.Text =
        Enum.Font.GothamBlack, 16, Color3.fromRGB(255, 255, 255), entry.text
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = pill
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = entry.accent, 2.8
    stroke.Parent = pill

    TweenService:Create(pill, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 62),
    }):Play()

    task.delay(entry.duration, function()
        local out = TweenService:Create(pill, TweenInfo.new(0.2), {
            Position = UDim2.new(0.5, 0, 0, -56),
            BackgroundTransparency = 1,
            TextTransparency = 1,
        })
        out:Play()
        out.Completed:Wait()
        pill:Destroy()
        active = false
        showNext()
    end)
end

function ToastQueue.push(text: string, accent: Color3?, duration: number?)
    table.insert(queue, {
        text = text,
        accent = accent or Color3.fromHex("#ffd84d"),
        duration = duration or 2.2,
    })
    showNext()
end

return ToastQueue
