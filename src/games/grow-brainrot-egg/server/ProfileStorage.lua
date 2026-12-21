--!strict
local Http = game:GetService("HttpService")
local studio = game:GetService("RunService"):IsStudio()
local storeOk, storeOrErr = pcall(function()
    return game:GetService("DataStoreService"):GetDataStore(if studio then "EggStudio_v1" else "Egg_v1")
end)
local store: DataStore? = if storeOk then storeOrErr else nil
if not store then
    warn("Egg profile DataStore unavailable (memory-only mode):", storeOrErr)
end
local Storage = {}
local leases: { [Player]: string } = {}
local busy: { [Player]: boolean } = {}

local function update(player: Player, transform: any): any
    local activeStore = store
    if not activeStore then
        return nil
    end
    for attempt = 1, 3 do
        local ok, value = pcall(function()
            return activeStore:UpdateAsync("user_" .. player.UserId, transform)
        end)
        if ok then
            return value
        end
        warn("Egg profile write failed", value)
        if studio and string.find(tostring(value), "API access is not enabled", 1, true) then
            return nil
        end
        if attempt < 3 then
            task.wait(2 ^ (attempt - 1))
        end
    end
    return nil
end

function Storage.load(player: Player, profile: any): boolean
    local token = Http:GenerateGUID(false)
    local result = update(player, function(old: any)
        local record = old or {}
        if record.token and record.token ~= token and record.expires > os.time() then
            return nil
        end
        record.token, record.expires = token, os.time() + 180
        return record
    end)
    if not result then
        return false
    end
    leases[player] = token
    for key, value in pairs(result.data or {}) do
        if key == "ownedAvatars" or key == "claimedPlaytime" then
            local flags = {}
            for id, flag in pairs(value) do
                flags[tonumber(id) or 0] = flag
            end
            profile[key] = flags
        elseif profile[key] ~= nil then
            profile[key] = value
        end
    end
    profile.joinTime, profile.lastHit, profile.equippedAvatar = os.time(), 0, 1
    return true
end

function Storage.save(player: Player, profile: any, release: boolean?): boolean
    while busy[player] do
        task.wait()
    end
    local token = leases[player]
    if not token then
        return false
    end
    busy[player] = true
    local data = table.clone(profile)
    data.lastSeen = os.time()
    for _, key in { "ownedAvatars", "claimedPlaytime" } do
        data[key] = require(script.Parent.ProfileFlags)(profile[key])
    end
    local snapshot = Http:JSONDecode(Http:JSONEncode(data))
    local result = update(player, function(old: any)
        if not old or old.token ~= token then
            return nil
        end
        return { token = if release then nil else token, expires = os.time() + 180, data = snapshot }
    end)
    busy[player] = nil
    if release then
        leases[player] = nil
    end
    return result ~= nil
end

return Storage
