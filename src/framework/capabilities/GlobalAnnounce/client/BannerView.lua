--!strict
-- BannerView (client): queued top-center ribbon with slide-in tween, glowing accent bar, auto-dismiss.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Banner = require(ReplicatedStorage.Framework.Capability.GlobalAnnounce.Banner)

local BannerView = {}

local function label(parent: Instance, y: number, h: number, size: number, color: Color3, text: string)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Position = UDim2.fromOffset(16, y)
    l.Size = UDim2.new(1, -24, 0, h)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = parent
end

function BannerView.new(maxQueue: number)
    local gui = Instance.new("ScreenGui")
    gui.Name = "GlobalAnnounce"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 50
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    local queue: { Banner.Item } = {}
    local busy, alive = false, true

    local function play(item: Banner.Item)
        local color = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
        local ribbon = Instance.new("Frame")
        ribbon.AnchorPoint = Vector2.new(0.5, 0)
        ribbon.Position = UDim2.new(0.5, 0, 0, -90)
        ribbon.Size = UDim2.fromOffset(460, 72)
        ribbon.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
        ribbon.Parent = gui
        Instance.new("UICorner").Parent = ribbon
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 6, 1, 0)
        bar.BackgroundColor3 = color
        bar.Parent = ribbon
        local glow = Instance.new("UIStroke")
        glow.Color = color
        glow.Thickness = 2
        glow.Parent = ribbon
        label(ribbon, 8, 26, 20, color, item.title)
        label(ribbon, 36, 26, 16, Color3.new(1, 1, 1), item.message)
        local info = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(ribbon, info, { Position = UDim2.new(0.5, 0, 0, 16) }):Play()
        TweenService:Create(
            glow,
            TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Thickness = 5 }
        ):Play()
        task.wait(item.duration)
        local out = TweenService:Create(ribbon, TweenInfo.new(0.3), { Position = UDim2.new(0.5, 0, 0, -90) })
        out:Play()
        out.Completed:Wait()
        ribbon:Destroy()
    end

    local function pump()
        if busy then
            return
        end
        busy = true
        task.spawn(function()
            while alive do
                local item = Banner.dequeue(queue)
                if not item then
                    break
                end
                play(item)
            end
            busy = false
        end)
    end

    return {
        push = function(item: Banner.Item)
            Banner.enqueue(queue, item, maxQueue)
            pump()
        end,
        destroy = function()
            alive = false
            gui:Destroy()
        end,
    }
end

return BannerView
