--!strict
-- OfflineEarnings (client): the "WELCOME BACK!" modal. It only displays what the server offered.

local Players = game:GetService("Players")

local WelcomeModal = {}

local function label(parent: Instance, text: string, size: number, y: number, height: number): TextLabel
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Size = UDim2.new(1, 0, 0, height)
    item.Position = UDim2.fromOffset(0, y)
    item.Font = Enum.Font.GothamBold
    item.TextSize = size
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Text = text
    item.Parent = parent
    return item
end

function WelcomeModal.format(coins: number): string
    local text = tostring(math.floor(coins))
    while true do
        local replaced, count = text:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
        text = replaced
        if count == 0 then
            return text
        end
    end
end

function WelcomeModal.show(offer: any, onClaim: () -> ()): () -> ()
    local gui = Instance.new("ScreenGui")
    gui.Name = "OfflineEarnings"
    gui.ResetOnSpawn = false

    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(320, 170)
    frame.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
    frame.Parent = gui
    Instance.new("UICorner").Parent = frame

    label(frame, "WELCOME BACK!", 26, 14, 36)
    label(frame, `You were away {offer.Duration}`, 16, 54, 24)

    local button = Instance.new("TextButton")
    button.Position = UDim2.new(0.5, -130, 0, 98)
    button.Size = UDim2.fromOffset(260, 48)
    button.BackgroundColor3 = Color3.fromRGB(46, 190, 110)
    button.Font = Enum.Font.GothamBlack
    button.TextSize = 20
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = `+{WelcomeModal.format(offer.Coins)} COINS â€” CLAIM`
    button.Parent = frame
    Instance.new("UICorner").Parent = button

    local function close()
        gui:Destroy()
    end
    button.Activated:Connect(function()
        close()
        onClaim()
    end)
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    return close
end

return WelcomeModal
