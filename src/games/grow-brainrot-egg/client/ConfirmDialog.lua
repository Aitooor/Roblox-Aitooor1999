--!strict
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Theme = require(script.Parent.UiTheme)
local ClientLocale = require(script.Parent.ClientLocale)
local dialog = require(script.Parent.Parent.Parent.Framework.Capability.Ui.DialogSurface)
local describe = require(script.Parent.ConfirmText)

return function(gui: ScreenGui, remote: RemoteEvent)
    local close: ((boolean) -> ())? = nil
    Input.InputBegan:Connect(function(i)
        if close and (i.KeyCode == Enum.KeyCode.ButtonB or i.KeyCode == Enum.KeyCode.Escape) then
            close(false)
        end
    end)
    remote.OnClientEvent:Connect(function(id: string, d: any)
        local es = ClientLocale.get() == "es"
        if close then
            close(false)
        end
        local prev = Gui.SelectedObject
        local shield, card = dialog(gui, describe(d), {
            dark = Theme.BG_DARK,
            surface = Theme.BG_TOP,
            border = Theme.BORDER,
            text = Theme.TEXT,
        })
        local size = UDim2.fromOffset(204, 58)
        local cancel =
            Theme.pillButton(card, if es then "Volver" else "Back", Theme.CLOSE_RED, UDim2.fromOffset(20, 228), size)
        local enabled = d.balance >= d.cost and d.ready ~= false
        local ok = Theme.pillButton(
            card,
            if enabled then (if es then "Confirmar" else "Confirm") else "🔒",
            if enabled then Theme.GREEN else Theme.BG_DARK,
            UDim2.fromOffset(246, 228),
            size
        )
        ok.ZIndex, cancel.ZIndex, ok.Selectable = 122, 122, enabled
        card.SelectionGroup = true
        local function finish(accept: boolean)
            if not shield.Parent then
                return
            end
            close = nil
            Gui.SelectedObject = if prev and prev:IsDescendantOf(gui) then prev else nil
            shield:Destroy()
            remote:FireServer(id, accept)
        end
        close = finish
        cancel.Activated:Connect(function()
            finish(false)
        end)
        if enabled then
            ok.Activated:Connect(function()
                finish(true)
            end)
        end
        if Input.PreferredInput == Enum.PreferredInput.Gamepad then
            Gui.SelectedObject = cancel
        end
        task.delay(19, function()
            finish(false)
        end)
    end)
end
