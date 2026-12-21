--!strict
-- ModalKit: official TIENDA/PREMIOS modal shell with LB/RB tabs and Esc/ButtonB close.

local UserInputService = game:GetService("UserInputService")

local ModalChrome = require(script.Parent.ModalChrome)
local ModalTabs = require(script.Parent.ModalTabs)

local ModalKit = {}

function ModalKit.create(parent: Instance, title: string, tabs: { ModalTabs.TabDef }, onTab: (id: string) -> ())
    local overlay = Instance.new("TextButton")
    overlay.Name = "ModalKitOverlay"
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = Color3.fromRGB(7, 8, 22)
    overlay.BackgroundTransparency = 0.42
    overlay.BorderSizePixel = 0
    overlay.Text = ""
    overlay.AutoButtonColor = false
    overlay.Visible = false
    overlay.ZIndex = 40
    overlay.Parent = parent

    local function close()
        overlay.Visible = false
    end

    local panel, header, refreshScale = ModalChrome.build(overlay, title, close)

    local body = Instance.new("ScrollingFrame")
    body.Name = "Body"
    body.Position = UDim2.fromOffset(22, 110)
    body.Size = UDim2.new(1, -44, 1, -130)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 6
    body.ScrollBarImageColor3 = Color3.fromHex("#bc88ff")
    body.ZIndex = 42
    body.Parent = panel

    local tabCtrl = ModalTabs.build(panel, tabs, onTab)
    overlay.Activated:Connect(close)
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not overlay.Visible then
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
            close()
        elseif input.KeyCode == Enum.KeyCode.ButtonL1 then
            tabCtrl.step(-1)
        elseif input.KeyCode == Enum.KeyCode.ButtonR1 then
            tabCtrl.step(1)
        end
    end)

    return {
        overlay = overlay,
        panel = panel,
        body = body,
        header = header,
        open = function(tabId: string?)
            refreshScale()
            overlay.Visible = true
            tabCtrl.selectId(tabId)
        end,
        close = close,
        setTitle = function(text: string)
            header.Text = text
        end,
    }
end

return ModalKit
