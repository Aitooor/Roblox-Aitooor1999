--!strict
-- Topbar (client): declarative TopbarPlus adapter with clean ScreenGui pill fallback.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.Topbar.Spec)

local Topbar = { Id = "Topbar" }

local function tryLoadTopbarPlus(): any?
    local ok, mod = pcall(function()
        local pkgs = ReplicatedStorage:FindFirstChild("Packages")
        local pkg = if pkgs then pkgs:FindFirstChild("TopbarPlus") else nil
        return if pkg and pkg:IsA("ModuleScript") then require(pkg) else nil
    end)
    return if ok then mod else nil
end

local function createFallbackButton(gui: ScreenGui, item: Spec.TopbarItem, idx: number, onClick: () -> ()): TextButton
    local btn = Instance.new("TextButton")
    btn.Name, btn.Size = `TopbarBtn_{item.id}`, UDim2.fromOffset(92, 32)
    btn.AnchorPoint, btn.Position = Vector2.new(1, 0), UDim2.new(1, -12 - (idx - 1) * 100, 0, 10)
    btn.BackgroundColor3, btn.BackgroundTransparency, btn.BorderSizePixel = Color3.fromRGB(27, 22, 62), 0.08, 0
    btn.Font, btn.TextSize, btn.TextColor3, btn.Text =
        Enum.Font.GothamBold, 13, Color3.fromRGB(255, 255, 255), item.label
    btn.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = Color3.fromRGB(188, 136, 255), 2
    stroke.Parent = btn
    btn.Activated:Connect(onClick)
    return btn
end

function Topbar.Start(ctx: any): any
    local items = Spec.resolve(if ctx and ctx.Config then ctx.Config.Topbar else nil)
    local handlers: { [string]: () -> () } = {}
    local iconLib = tryLoadTopbarPlus()
    local fallbackGui: ScreenGui? = nil

    local function dispatch(action: string)
        if handlers[action] then
            handlers[action]()
        end
    end

    if not iconLib and #items > 0 then
        local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
        local existing = pg:FindFirstChild("FrameworkTopbarGui")
        if existing and existing:IsA("ScreenGui") then
            fallbackGui = existing
        else
            local gui = Instance.new("ScreenGui")
            gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "FrameworkTopbarGui", false, 25
            gui.Parent = pg
            fallbackGui = gui
        end
    end

    for i, item in items do
        if iconLib and type(iconLib.new) == "function" then
            local ic = iconLib.new():setLabel(item.label):align(item.align)
            if item.icon then
                ic:setImage(item.icon)
            end
            ic:bindEvent("selected", function()
                dispatch(item.action)
                ic:deselect()
            end)
        elseif fallbackGui then
            createFallbackButton(fallbackGui, item, i, function()
                dispatch(item.action)
            end)
        end
    end

    return {
        onAction = function(action: string, fn: () -> ())
            handlers[action] = fn
        end,
    }
end

return Topbar
