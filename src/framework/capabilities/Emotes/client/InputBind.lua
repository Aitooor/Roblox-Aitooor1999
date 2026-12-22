--!strict
-- Keyboard & gamepad bindings for the Emotes wheel and catalog menu.

local UserInputService = game:GetService("UserInputService")

local NUMBER_KEYS: { [Enum.KeyCode]: number } = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four] = 4,
    [Enum.KeyCode.Five] = 5,
    [Enum.KeyCode.Six] = 6,
    [Enum.KeyCode.Seven] = 7,
    [Enum.KeyCode.Eight] = 8,
}

type BindHandlers = {
    wheel: any,
    menu: any,
    toggleWheel: () -> (),
}

return function(h: BindHandlers): RBXScriptConnection
    return UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
        if gameProcessed then
            return
        end
        local key = input.KeyCode
        if key == Enum.KeyCode.B or key == Enum.KeyCode.DPadDown then
            h.toggleWheel()
            return
        end
        if key == Enum.KeyCode.Escape or key == Enum.KeyCode.ButtonB then
            if h.menu.isOpen() then
                h.menu.setOpen(false)
            elseif h.wheel.isOpen() then
                h.wheel.setOpen(false)
            end
            return
        end
        if h.wheel.isOpen() then
            local slot = NUMBER_KEYS[key]
            if slot then
                h.wheel.triggerSlot(slot)
                return
            end
        end
        if h.menu.isOpen() then
            if key == Enum.KeyCode.ButtonL1 then
                h.menu.cycleTab(-1)
            elseif key == Enum.KeyCode.ButtonR1 then
                h.menu.cycleTab(1)
            end
        end
    end)
end
