--!strict
-- Keyboard & gamepad bindings for the Emotes wheel and catalog menu.

local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GAMEPAD_ACTION = "EmoteWheelControls"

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

return function(h: BindHandlers): () -> ()
    local function onPad(_name: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
        if not h.wheel.isOpen() then
            return Enum.ContextActionResult.Pass
        end
        if state == Enum.UserInputState.Begin then
            local key = input.KeyCode
            if key == Enum.KeyCode.ButtonA then
                h.wheel.choose()
            elseif key == Enum.KeyCode.ButtonY then
                h.wheel.catalog()
            elseif key == Enum.KeyCode.ButtonX then
                h.wheel.stop()
            elseif key == Enum.KeyCode.ButtonB then
                h.wheel.setOpen(false)
            else
                h.wheel.step(if key == Enum.KeyCode.DPadLeft or key == Enum.KeyCode.ButtonL1 then -1 else 1)
            end
        end
        return Enum.ContextActionResult.Sink
    end
    ContextActionService:BindActionAtPriority(
        GAMEPAD_ACTION,
        onPad,
        false,
        Enum.ContextActionPriority.High.Value,
        Enum.KeyCode.ButtonA,
        Enum.KeyCode.ButtonB,
        Enum.KeyCode.ButtonY,
        Enum.KeyCode.ButtonX,
        Enum.KeyCode.ButtonL1,
        Enum.KeyCode.ButtonR1,
        Enum.KeyCode.DPadLeft,
        Enum.KeyCode.DPadRight
    )
    local inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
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
    return function()
        inputConn:Disconnect()
        ContextActionService:UnbindAction(GAMEPAD_ACTION)
    end
end
