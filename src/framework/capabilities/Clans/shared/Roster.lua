--!strict
-- Pure clan roster state transitions and group counts.

local Roster = {}

export type Group = {
    Id: string,
    Name: string,
}

export type Members = { [string]: string }

local DEFAULT_GROUPS: { Group } = {
    { Id = "crimson", Name = "Crimson" },
    { Id = "azure", Name = "Azure" },
    { Id = "verdant", Name = "Verdant" },
    { Id = "gold", Name = "Gold" },
}

function Roster.defaultGroups(): { Group }
    local copy: { Group } = {}
    for _, group in ipairs(DEFAULT_GROUPS) do
        table.insert(copy, { Id = group.Id, Name = group.Name })
    end
    return copy
end

function Roster.groupsOf(config: any): { Group }
    if type(config) ~= "table" or type(config.Clans) ~= "table" or type(config.Clans.Groups) ~= "table" then
        return Roster.defaultGroups()
    end
    local out: { Group } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(config.Clans.Groups) do
        local entry: any = raw
        if type(entry) == "table" and type(entry.Id) == "string" and entry.Id ~= "" and not seen[entry.Id] then
            seen[entry.Id] = true
            local name = if type(entry.Name) == "string" and entry.Name ~= "" then entry.Name else entry.Id
            table.insert(out, { Id = entry.Id, Name = name })
        end
    end
    return if #out > 0 then out else Roster.defaultGroups()
end

function Roster.hasGroup(groups: { Group }, groupId: string): boolean
    for _, group in ipairs(groups) do
        if group.Id == groupId then
            return true
        end
    end
    return false
end

function Roster.joinGroup(members: Members, playerId: string, groupId: string): Members
    if type(playerId) ~= "string" or playerId == "" then
        error("playerId must be a non-empty string", 2)
    end
    if type(groupId) ~= "string" or groupId == "" then
        error("groupId must be a non-empty string", 2)
    end
    local updated = table.clone(members)
    updated[playerId] = groupId
    return updated
end

function Roster.leaveGroup(members: Members, playerId: string): Members
    if type(playerId) ~= "string" or playerId == "" then
        error("playerId must be a non-empty string", 2)
    end
    local updated = table.clone(members)
    updated[playerId] = nil
    return updated
end

function Roster.groupCounts(members: Members, groups: { Group }): { [string]: number }
    local counts: { [string]: number } = {}
    for _, group in ipairs(groups) do
        counts[group.Id] = 0
    end
    for _, groupId in pairs(members) do
        if counts[groupId] ~= nil then
            counts[groupId] += 1
        end
    end
    return counts
end

return Roster
