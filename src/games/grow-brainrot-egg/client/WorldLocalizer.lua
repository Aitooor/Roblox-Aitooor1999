--!strict
-- Translates 3D labels/buttons/ProximityPrompts marked with LocaleKey attributes on the client.

local Workspace = game:GetService("Workspace")
local ClientLocale = require(script.Parent.ClientLocale)

local WorldLocalizer = {}
local tracked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function applyOne(inst: Instance)
    if inst:IsA("TextLabel") or inst:IsA("TextButton") then
        local key = inst:GetAttribute("LocaleKey")
        if type(key) == "string" and #key > 0 then
            inst.Text = ClientLocale.t(key)
        end
    elseif inst:IsA("ProximityPrompt") then
        local act = inst:GetAttribute("LocaleActionKey")
        if type(act) == "string" and #act > 0 then
            inst.ActionText = ClientLocale.t(act)
        end
        local obj = inst:GetAttribute("LocaleObjectKey")
        if type(obj) == "string" and #obj > 0 then
            inst.ObjectText = ClientLocale.t(obj)
        end
    end
end

local function inspect(inst: Instance)
    if
        (inst:IsA("TextLabel") or inst:IsA("TextButton")) and type(inst:GetAttribute("LocaleKey")) == "string"
        or (
            inst:IsA("ProximityPrompt")
            and (
                type(inst:GetAttribute("LocaleActionKey")) == "string"
                or type(inst:GetAttribute("LocaleObjectKey")) == "string"
            )
        )
    then
        tracked[inst] = true
        applyOne(inst)
    end
end

local started = false
function WorldLocalizer.start()
    if started then
        return
    end
    started = true
    for _, desc in Workspace:GetDescendants() do
        inspect(desc)
    end
    Workspace.DescendantAdded:Connect(inspect)
    ClientLocale.onChange(function()
        for inst in tracked do
            if inst.Parent then
                applyOne(inst)
            end
        end
    end)
end

return WorldLocalizer
