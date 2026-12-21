--!strict
-- Supply a Janitor instance from the host, or use the built-in LIFO stack.
export type Task = () -> () | { Destroy: (self: any) -> () } | { Disconnect: (self: any) -> () }

export type Cleanup = {
    add: (self: Cleanup, item: any, methodName: string?) -> any,
    cleanup: (self: Cleanup) -> (),
    destroy: (self: Cleanup) -> (),
    count: (self: Cleanup) -> number,
}

local function releaseItem(item: any, methodName: string?)
    if item == nil then
        return
    end
    if type(item) == "function" then
        (item :: () -> ())()
    elseif type(item) == "table" or type(item) == "userdata" then
        local obj: any = item
        for _, name in { methodName or "", "Disconnect", "Destroy", "destroy" } do
            local ok, method = pcall(function()
                return obj[name]
            end)
            if ok and type(method) == "function" then
                (method :: (any) -> ())(obj)
                return
            end
        end
    end
end

local CleanupModule = {}

function CleanupModule.new(janitor: any?): Cleanup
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
