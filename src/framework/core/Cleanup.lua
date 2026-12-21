--!strict
-- Thin lifecycle cleanup wrapper: uses Wally Janitor in Roblox when available,
-- with a pure Luau fallback so headless unit tests run cleanly without Roblox globals.

export type Task = () -> () | { Destroy: (self: any) -> () } | { Disconnect: (self: any) -> () }

export type Cleanup = {
    add: (self: Cleanup, item: any, methodName: string?) -> any,
    cleanup: (self: Cleanup) -> (),
    destroy: (self: Cleanup) -> (),
    count: (self: Cleanup) -> number,
}

local function tryLoadJanitor(): any?
    if type(game) ~= "userdata" then
        return nil
    end
    local ok, mod = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local pkgs = rs:FindFirstChild("Packages")
        local pkg = if pkgs then pkgs:FindFirstChild("Janitor") else nil
        if pkg and pkg:IsA("ModuleScript") then
            return require(pkg)
        end
        return nil
    end)
    return if ok then mod else nil
end

local function releaseItem(item: any, methodName: string?)
    if item == nil then
        return
    end
    local kind = type(item)
    if kind == "function" then
        item()
    elseif kind == "table" or kind == "userdata" then
        if methodName and type(item[methodName]) == "function" then
            item[methodName](item)
        elseif type(item.Disconnect) == "function" then
            item:Disconnect()
        elseif type(item.Destroy) == "function" then
            item:Destroy()
        elseif type(item.destroy) == "function" then
            item:destroy()
        end
    end
end

local CleanupModule = {}

function CleanupModule.new(): Cleanup
    local janitorLib = tryLoadJanitor()
    local janitor = if janitorLib and type(janitorLib.new) == "function" then janitorLib.new() else nil
    local entries: { { item: any, method: string? } } = {}

    local bucket = {} :: Cleanup

    function bucket:add(item: any, methodName: string?): any
        if item == nil then
            return nil
        end
        if janitor then
            janitor:Add(item, methodName)
        end
        table.insert(entries, { item = item, method = methodName })
        return item
    end

    function bucket:cleanup()
        if janitor then
            janitor:Cleanup()
        else
            for i = #entries, 1, -1 do
                releaseItem(entries[i].item, entries[i].method)
            end
        end
        table.clear(entries)
    end

    function bucket:destroy()
        self:cleanup()
        if janitor then
            janitor:Destroy()
        end
    end

    function bucket:count(): number
        return #entries
    end

    return bucket
end

return CleanupModule
