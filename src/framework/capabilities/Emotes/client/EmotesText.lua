--!strict
-- Optional game-level LocalePack bridge for the reusable Emotes capability.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmotesText = {}
local pack: any = nil
pcall(function()
    local g = ReplicatedStorage:FindFirstChild("Games")
    local gameFolder = g and g:FindFirstChild("GrowBrainrotEgg")
    local mod = gameFolder and gameFolder:FindFirstChild("LocalePack")
    if mod then
        pack = require(mod)
    end
end)

local function locale(): string
    local plr = Players.LocalPlayer
    local pref = plr and plr:GetAttribute("PreferredLocale")
    if type(pref) == "string" and #pref > 0 then
        return pref
    end
    return game:GetService("LocalizationService").RobloxLocaleId or "en"
end

function EmotesText.t(key: string, fallback: string): string
    if pack and type(pack.t) == "function" then
        local val = pack.t(locale(), key)
        if val ~= key then
            return val
        end
    end
    return fallback
end

function EmotesText.onChange(fn: () -> ())
    local plr = Players.LocalPlayer
    if plr then
        plr:GetAttributeChangedSignal("PreferredLocale"):Connect(fn)
    end
end

return EmotesText
