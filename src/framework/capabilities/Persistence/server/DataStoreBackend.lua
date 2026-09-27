--!strict
-- The DataStore backend. Nothing has to be created beforehand: Roblox creates the
-- store on first write. It writes through UpdateAsync and keeps a session lock, so
-- two servers cannot both own a profile, and it returns failures instead of
-- throwing them, so the capability can decide whether to degrade or to refuse.

local DataStoreService = game:GetService("DataStoreService")

local DataStoreBackend = {}
DataStoreBackend.__index = DataStoreBackend

local LOCK_SECONDS = 30

export type Backend = {
    name: string,
    session: string,
    store: DataStore,
    load: (self: Backend, key: string) -> (any, string?),
    save: (self: Backend, key: string, value: any) -> (boolean, string?),
    release: (self: Backend, key: string) -> (),
}

function DataStoreBackend.new(storeName: string, session: string): Backend
    local ok, store = pcall(function()
        return DataStoreService:GetDataStore(storeName)
    end)
    if not ok then
        error(`could not open the DataStore: {store}`, 2)
    end
    return setmetatable({ name = "DataStore", session = session, store = store :: DataStore }, DataStoreBackend)
end

local function isLockedByAnother(entry: any, session: string): boolean
    local lock = if type(entry) == "table" then entry.lock else nil
    return type(lock) == "table"
        and lock.session ~= session
        and type(lock.expires) == "number"
        and lock.expires > os.time()
end

function DataStoreBackend.load(self: Backend, key: string): (any, string?)
    local locked = false
    local ok, result = pcall(function()
        return self.store:UpdateAsync(key, function(stored: any)
            if isLockedByAnother(stored, self.session) then
                locked = true
                return nil
            end
            local entry = if type(stored) == "table" then stored else {}
            entry.lock = { session = self.session, expires = os.time() + LOCK_SECONDS }
            return entry
        end)
    end)
    if not ok then
        return nil, tostring(result)
    end
    if locked then
        return nil, "another session holds this profile"
    end
    return result, nil
end

function DataStoreBackend.save(self: Backend, key: string, value: any): (boolean, string?)
    local ok, err = pcall(function()
        self.store:UpdateAsync(key, function()
            local entry = table.clone(value :: any)
            entry.lock = { session = self.session, expires = os.time() + LOCK_SECONDS }
            return entry
        end)
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, nil
end

-- Lets the next session take the profile over as soon as this one is done.
function DataStoreBackend.release(self: Backend, key: string)
    pcall(function()
        self.store:UpdateAsync(key, function(stored: any)
            if type(stored) ~= "table" then
                return nil
            end
            if isLockedByAnother(stored, self.session) then
                return nil
            end
            stored.lock = nil
            return stored
        end)
    end)
end

return DataStoreBackend
