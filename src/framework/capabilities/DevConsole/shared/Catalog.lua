--!strict
-- Pure command catalog for DevConsole (Cmdr adapter).

export type CommandDef = {
    name: string,
    description: string,
    group: string,
    args: { string },
}

local Catalog = {}

Catalog.DEFAULT_COMMANDS = {
    {
        name = "give-coins",
        description = "Grant coins to the calling developer or a target player",
        group = "Admin",
        args = { "amount:number", "player:Player?" },
    },
    {
        name = "set-stat",
        description = "Set a Progress counter value",
        group = "Admin",
        args = { "key:string", "value:number", "player:Player?" },
    },
    {
        name = "teleport-pad",
        description = "Move player to a named pad inside BrainrotWorld/Plaza",
        group = "Admin",
        args = { "padName:string" },
    },
    {
        name = "trigger-event",
        description = "Trigger a named server event callback",
        group = "Admin",
        args = { "eventId:string" },
    },
    {
        name = "reset-profile",
        description = "Reset caller session profile in Studio only",
        group = "Debug",
        args = {},
    },
} :: { CommandDef }

function Catalog.isAuthorized(userId: number, creatorId: number, isStudio: boolean): boolean
    if isStudio then
        return true
    end
    return creatorId > 0 and userId == creatorId
end

function Catalog.find(name: string): CommandDef?
    for _, cmd in Catalog.DEFAULT_COMMANDS do
        if cmd.name == name then
            return cmd
        end
    end
    return nil
end

return Catalog
