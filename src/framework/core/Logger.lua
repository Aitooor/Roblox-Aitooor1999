--!strict
-- Minimal logger with an injectable sink, so it stays pure and testable.
-- The default sink uses `print`, which exists both in Roblox and the `luau` CLI.

local Logger = {}
Logger.__index = Logger

export type Sink = (level: string, message: string) -> ()

export type Logger = typeof(setmetatable({} :: { name: string, sink: Sink }, Logger))

local function defaultSink(level: string, message: string)
    print(`[{level}] {message}`)
end

function Logger.new(name: string, sink: Sink?): Logger
    return setmetatable({ name = name, sink = sink or defaultSink }, Logger)
end

function Logger.info(self: Logger, message: string)
    self.sink("INFO", `{self.name}: {message}`)
end

function Logger.warn(self: Logger, message: string)
    self.sink("WARN", `{self.name}: {message}`)
end

function Logger.error(self: Logger, message: string)
    self.sink("ERROR", `{self.name}: {message}`)
end

return Logger
