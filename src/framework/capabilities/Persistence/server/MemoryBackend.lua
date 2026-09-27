--!strict
-- The in-memory backend: the game keeps playing when Roblox cannot store anything.
-- It implements the same interface as the DataStore one, minus locks and errors.

local MemoryBackend = {}
MemoryBackend.__index = MemoryBackend

export type Backend = {
    name: string,
    data: { [string]: any },
    load: (self: Backend, key: string) -> (any, string?),
    save: (self: Backend, key: string, value: any) -> (boolean, string?),
    release: (self: Backend, key: string) -> (),
}

function MemoryBackend.new(): Backend
    return setmetatable({ name = "Memory", data = {} }, MemoryBackend)
end

function MemoryBackend.load(self: Backend, key: string): (any, string?)
    return self.data[key], nil
end

function MemoryBackend.save(self: Backend, key: string, value: any): (boolean, string?)
    self.data[key] = value
    return true, nil
end

function MemoryBackend.release(_self: Backend, _key: string) end

return MemoryBackend
