--!strict
-- 8-slot radial quick wheel controller for equipped favorite emotes.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local buildShell = require(script.Parent.WheelShell)
local makeSlot = require(script.Parent.WheelSlotView)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

type Callbacks = { onPlay: (string) -> (), onStop: () -> (), onOpenMenu: () -> () }

return function(gui: ScreenGui, cb: Callbacks)
    local backdrop, hub, center, menuBtn = buildShell(gui)
    local slots, slotEmotes, activeId = {}, {}, nil :: string?
    local function close()
        backdrop.Visible = false
    end
    local function fireSlot(i: number)
        local id = slotEmotes[i]
        close()
        if id then
            cb.onPlay(id)
        else
            cb.onOpenMenu()
        end
    end
    for i = 1, WheelSlots.MAX_SLOTS do
        slots[i] = makeSlot(hub, i, function()
            fireSlot(i)
        end)
    end
    backdrop.Activated:Connect(close)
    center.Activated:Connect(function()
        close()
        if activeId then
            cb.onStop()
        else
            cb.onOpenMenu()
        end
    end)
    menuBtn.Activated:Connect(function()
        close()
        cb.onOpenMenu()
    end)

    return {
        isOpen = function(): boolean
            return backdrop.Visible
        end,
        setOpen = function(open: boolean)
            backdrop.Visible = open
            if open then
                GuiService.SelectedObject = slots[1].button
            end
        end,
        triggerSlot = fireSlot,
        render = function(state: any)
            activeId = state and state.ActiveId or nil
            center.Text = if activeId then "\u{23F9} PARAR" else "\u{2630} MEN\u{00DA}"
            center.BackgroundColor3 = if activeId then Color3.fromRGB(224, 62, 86) else rgb(Theme.Surface)
            local byId: { [string]: any } = {}
            for _, row in ipairs(state and state.Emotes or {}) do
                byId[row.Id] = row
            end
            local wheel = state and state.Wheel or {}
            for i = 1, WheelSlots.MAX_SLOTS do
                local id = wheel[i]
                slotEmotes[i] = id
                slots[i].set(if id then byId[id] else nil, activeId)
            end
        end,
    }
end
