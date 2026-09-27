--!strict
-- The in-memory backend: the game keeps playing when Roblox cannot store anything.
-- It implements the same interface as the DataStore one, minus the errors.

local MemoryBackend = {}
MemoryBackend.__index = MemoryBackend

export type Backend = {
    name: string,
    data: { [string]: any },
    load: (self: Backend, key: string) -> any,
    save: (self: Backend, key: string, value: any) -> boolean,
}

function MemoryBackend.new(): Backend
    return setmetatable({ name = "Memory", data = {} }, MemoryBackend)
end

function MemoryBackend.load(self: Backend, key: string): any
    return self.data[key]
end

function MemoryBackend.save(self: Backend, key: string, value: any): boolean
    self.data[key] = value
    return true
end

return MemoryBackend
