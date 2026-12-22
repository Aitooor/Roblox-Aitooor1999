--!strict
-- Epic 3D ViewportFrame egg hatching cinematic supporting x1 and simultaneous x3 row reveal.

local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local HatchCard = require(script.Parent.HatchCard)
local HatchVfx = require(script.Parent.HatchVfx)

local HatchCinematic3D = {}

function HatchCinematic3D.play(gui: ScreenGui, items: { any }): TextButton?
    local old = gui:FindFirstChild("HatchCinematicOverlay")
    if old then
        old:Destroy()
    end
    if not items or #items == 0 then
        return nil
    end
    local count, multi = math.min(3, #items), #items > 1
    local overlay = Instance.new("TextButton")
    overlay.Name, overlay.Text, overlay.AutoButtonColor = "HatchCinematicOverlay", "", false
    overlay.Size, overlay.BackgroundColor3, overlay.BackgroundTransparency =
        UDim2.fromScale(1, 1), Color3.fromRGB(10, 8, 28), 0.35
    overlay.ZIndex, overlay.Parent = 90, gui

    local closed = false
    local function dismiss()
        if closed then
            return
        end
        closed = true
        overlay:Destroy()
    end
    overlay.Activated:Connect(dismiss)
    local conn = UserInputService.InputBegan:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.ButtonB then
            dismiss()
        end
    end)

    overlay.Destroying:Once(function()
        closed = true
        conn:Disconnect()
    end)

    local row = Instance.new("Frame")
    row.AnchorPoint, row.Position, row.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1
    row.Size, row.ZIndex, row.Parent = UDim2.fromOffset(if multi then 596 else 290, 320), 92, overlay
    local lay = Instance.new("UIListLayout")
    lay.FillDirection, lay.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 14)
    lay.HorizontalAlignment, lay.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    lay.Parent = row

    local cards = {}
    for i = 1, count do
        table.insert(cards, HatchCard.create(row, items[i], multi))
    end

    task.spawn(function()
        for step = 1, 6 do
            if closed or not overlay.Parent then
                return
            end
            HatchVfx.tick(step)
            for _, c in ipairs(cards) do
                c.eggVp.Rotation = (if step % 2 == 0 then 1 else -1) * (8 + step * 1.8)
            end
            task.wait(0.085)
        end
        if closed or not overlay.Parent then
            return
        end
        HatchVfx.reveal(cards[1].b.rarity)
        for _, c in ipairs(cards) do
            HatchCard.reveal(c)
        end
        Debris:AddItem(overlay, 2.6)
    end)
    return overlay
end

return HatchCinematic3D
