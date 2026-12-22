--!strict
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local buildShell = require(script.Parent.WheelShell)
local makeSlot = require(script.Parent.WheelSlotView)

type Callbacks = { onPlay: (string) -> (), onStop: () -> (), onOpenMenu: () -> () }

return function(gui: ScreenGui, cb: Callbacks)
    local backdrop, _, dial, menuButton, stopButton, closeButton = buildShell(gui)
    local slots, rows = {}, {}
    local activeId: string? = nil
    local selected = 1
    local function close()
        backdrop.Visible = false
        if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(backdrop) then
            GuiService.SelectedObject = nil
        end
    end
    local function afterClose(action: () -> ())
        return function()
            close()
            action()
        end
    end
    local catalog, stop = afterClose(cb.onOpenMenu), afterClose(cb.onStop)
    local function fireSlot(index: number)
        local row = rows[index]
        close()
        if row then
            cb.onPlay(row.Id)
        else
            cb.onOpenMenu()
        end
    end
    local function highlight(index: number)
        selected = index
        for i, slot in ipairs(slots) do
            local row = rows[i]
            slot.set(row, row ~= nil and row.Id == activeId, i == selected)
        end
        local row = rows[selected]
        dial.show(row, row ~= nil and row.Id == activeId)
    end
    for i = 1, WheelSlots.MAX_SLOTS do
        slots[i] = makeSlot(dial.container, i, function()
            fireSlot(i)
        end, function()
            highlight(i)
        end)
    end
    local function choose()
        if activeId and rows[selected] and rows[selected].Id == activeId then
            stop()
            return
        end
        fireSlot(selected)
    end
    backdrop.Activated:Connect(close)
    closeButton.Activated:Connect(close)
    menuButton.Activated:Connect(catalog)
    stopButton.Activated:Connect(stop)
    dial.button.Activated:Connect(choose)
    return {
        isOpen = function(): boolean
            return backdrop.Visible
        end,
        setOpen = function(open: boolean)
            if open then
                highlight(1)
                backdrop.Visible = true
                GuiService.SelectedObject = slots[1].button
            else
                close()
            end
        end,
        step = function(delta: number)
            highlight(((selected - 1 + delta) % WheelSlots.MAX_SLOTS) + 1)
            GuiService.SelectedObject = slots[selected].button
        end,
        choose = choose,
        catalog = catalog,
        stop = stop,
        triggerSlot = fireSlot,
        render = function(state: any)
            activeId = state and state.ActiveId or nil
            stopButton.Visible = activeId ~= nil
            local byId: { [string]: any } = {}
            for _, row in ipairs(state and state.Emotes or {}) do
                byId[row.Id] = row
            end
            local wheel = state and state.Wheel or {}
            for i = 1, WheelSlots.MAX_SLOTS do
                rows[i] = byId[wheel[i] or ""]
            end
            highlight(selected)
        end,
    }
end
