--!strict
-- Which storage backend to use. Pure, so the automatics that protect a live game
-- are decided by tested code instead of by whoever remembers to read the logs.

local Backend = {}

export type Probe = {
    ok: boolean,
    error: string?,
}

export type Choice = {
    name: string,
    reason: string?,
}

-- `setting` is nil/"Auto" (use Roblox when it works, keep playing when it does
-- not), "DataStore" (Roblox, and refuse to run degraded) or "Memory" (nothing
-- persists). The default is automatic, so nobody has to configure anything.
function Backend.resolve(setting: any, probe: Probe): Choice
    if type(probe) ~= "table" or type(probe.ok) ~= "boolean" then
        error("a probe must report whether the DataStore worked", 2)
    end

    local requested = setting
    if requested == nil then
        requested = "Auto"
    end
    if type(requested) ~= "string" then
        error("the persistence backend must be a string", 2)
    end

    if requested == "Memory" then
        return { name = "Memory" }
    end

    if requested == "Auto" then
        if probe.ok then
            return { name = "DataStore" }
        end
        return { name = "Memory", reason = probe.error or "the DataStore reported a failure" }
    end

    if requested == "DataStore" then
        if probe.ok then
            return { name = "DataStore" }
        end
        error(`the DataStore was requested but is not usable: {probe.error or "unknown failure"}`, 2)
    end

    error(`unknown persistence backend: {requested}`, 2)
end

return Backend
