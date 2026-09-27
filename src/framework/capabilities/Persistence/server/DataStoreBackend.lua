--!strict
-- The DataStore backend. Nothing has to be created beforehand: Roblox creates the
-- store on first write. Failures are returned, never thrown, so the capability can
-- decide whether to degrade or to refuse.

local DataStoreService = game:GetService("DataStoreService")

local DataStoreBackend = {}
DataStoreBackend.__index = DataStoreBackend

export type Backend = {
    name: string,
    store: DataStore,
    load: (self: Backend, key: string) -> (any, string?),
    save: (self: Backend, key: string, value: any) -> (boolean, string?),
}

function DataStoreBackend.new(storeName: string): Backend
    local ok, store = pcall(function()
        return DataStoreService:GetDataStore(storeName)
    end)
    if not ok then
        error(`could not open the DataStore: {store}`, 2)
    end
    return setmetatable({ name = "DataStore", store = store :: DataStore }, DataStoreBackend)
end

function DataStoreBackend.load(self: Backend, key: string): (any, string?)
    local ok, result = pcall(function()
        return self.store:GetAsync(key)
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result, nil
end

function DataStoreBackend.save(self: Backend, key: string, value: any): (boolean, string?)
    local ok, err = pcall(function()
        self.store:SetAsync(key, value)
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, nil
end

return DataStoreBackend
