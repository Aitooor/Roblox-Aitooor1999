--!strict
-- Client-side active locale store with auto-detection, live override and change listeners.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)

local ClientLocale = {}
local listeners: { (string) -> () } = {}
local override: string? = nil
local setRemote: RemoteEvent? = nil
local lastLocalSet = 0

local function detect(): string
    local raw = LocalizationService.RobloxLocaleId or "en"
    local code = string.lower(raw):sub(1, 2)
    return if LocalePack.isSupported(code) then code else "en"
end

function ClientLocale.bindRemote(remote: RemoteEvent?)
    setRemote = remote
end

function ClientLocale.isAuto(): boolean
    return override == nil
end

function ClientLocale.get(): string
    return override or detect()
end

function ClientLocale.t(key: string): string
    return LocalePack.t(ClientLocale.get(), key)
end

function ClientLocale.onChange(fn: (string) -> ())
    table.insert(listeners, fn)
end

local function notify()
    local cur = ClientLocale.get()
    for _, fn in listeners do
        task.spawn(fn, cur)
    end
end

function ClientLocale.set(code: string, fromServer: boolean?)
    local norm = string.lower(code)
    if norm == "auto" or norm == "" then
        override = nil
    elseif LocalePack.isSupported(norm) then
        override = norm:sub(1, 2)
    else
        return
    end
    if not fromServer then
        lastLocalSet = os.clock()
        if setRemote then
            setRemote:FireServer(override or "auto")
        end
    end
    notify()
end

local plr = Players.LocalPlayer
if plr then
    local attr = plr:GetAttribute("PreferredLocale")
    if type(attr) == "string" and #attr > 0 and LocalePack.isSupported(attr) then
        override = string.lower(attr):sub(1, 2)
    end
    plr:GetAttributeChangedSignal("PreferredLocale"):Connect(function()
        if os.clock() - lastLocalSet < 1.5 then
            return
        end
        local val = plr:GetAttribute("PreferredLocale")
        ClientLocale.set(if type(val) == "string" and #val > 0 then val else "auto", true)
    end)
end

return ClientLocale
