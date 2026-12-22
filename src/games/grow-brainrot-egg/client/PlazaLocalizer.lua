--!strict
-- Localizes 3D Plaza stall signs and ProximityPrompts to the player's locale.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ClientLocale = require(script.Parent.ClientLocale)

local PlazaLocalizer = {}

local STALL_KEYS: { [string]: string } = {
    TOOLSStall = "tools",
    EGGSStall = "eggs",
    WHEELStall = "spin_now",
    AVATARSStall = "avatars",
    REBIRTHStall = "rebirth",
    FUSEStall = "fuse",
}

local function localizeObject(obj: Instance, locale: string, key: string, actionKey: string)
    local title = string.upper(LocalePack.t(locale, key))
    local action = LocalePack.t(locale, actionKey)
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("TextLabel") and d.Parent and d.Parent:IsA("BillboardGui") then
            d.Text = title
        elseif d:IsA("ProximityPrompt") then
            d.ActionText = action
            d.ObjectText = title
        end
    end
end

local function applyAll(world: Instance)
    local locale = ClientLocale.get()
    for _, d in ipairs(world:GetDescendants()) do
        local key = STALL_KEYS[d.Name]
        if key then
            localizeObject(d, locale, key, "open_action")
        elseif d.Name == "Incubator" then
            localizeObject(d, locale, "incubator", "hatch")
        end
    end
end

function PlazaLocalizer.start()
    task.spawn(function()
        local world = Workspace:WaitForChild("BrainrotWorld", 10)
        if not world then
            return
        end
        applyAll(world)
        ClientLocale.onChange(function()
            applyAll(world)
        end)
        task.wait(2)
        applyAll(world)
    end)
end

return PlazaLocalizer
