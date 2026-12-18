--!strict
-- Realm module validation and capability part assembly.

local Types = require("./CapabilityTypes")

type Part = Types.Part
type Lookups = Types.Lookups

local CapabilityResolve = {}

local function mergedDepends(sharedDepends: { string }?, own: { string }?): { string }?
    local merged: { string } = {}
    local seen: { [string]: boolean } = {}
    for _, list in ipairs({ sharedDepends or {}, own or {} }) do
        for _, dependency in ipairs(list) do
            if not seen[dependency] then
                seen[dependency] = true
                table.insert(merged, dependency)
            end
        end
    end
    return if #merged > 0 then merged else nil
end

-- Resolves a capability's realm module through a lookup (a FindFirstChild-like
-- function returning the required module, or nil). Fails with a clear message
-- when the id has no module, when the module's Id does not match the id it was
-- resolved from (spec §5.1: "Id is the folder name"), or when it has no Init.
function CapabilityResolve.resolveModule(lookup: (id: string) -> any, id: string): Part
    local module = lookup(id)
    if module == nil then
        error(`capability {id} has no module in this realm`, 2)
    end
    if type(module) ~= "table" then
        error(`capability {id} did not return a table`, 2)
    end
    if module.Id ~= id then
        error(`capability {id} returns Id {tostring(module.Id)}, which does not match its folder`, 2)
    end
    if type(module.Init) ~= "function" then
        error(`capability {id} must expose an Init function`, 2)
    end
    return module :: Part
end

-- Resolves the parts to boot in one realm. A capability is identified by its id
-- (its folder name). When the realm has a module for it, that module is the part
-- and must satisfy the realm contract; when only shared code exists, the
-- capability contributes no behaviour here; when neither exists, boot fails
-- naming the id.
function CapabilityResolve.assemble(ids: { string }, lookups: Lookups): { Part }
    local parts: { Part } = {}
    for _, id in ipairs(ids) do
        -- The shared descriptor carries the composition facts for **every** realm, so it is read
        -- even when the realm has a module so Depends and Priority are never lost.
        local sharedModule = lookups.shared(id)
        if sharedModule ~= nil and type(sharedModule) ~= "table" then
            error(`capability {id} shared module did not return a table`, 2)
        end
        local shared: { Depends: { string }?, Priority: number? } = (
            sharedModule :: { Depends: { string }?, Priority: number? }?
        ) or {}

        local realmModule = lookups.realm(id)
        if realmModule ~= nil then
            local part = CapabilityResolve.resolveModule(function()
                return realmModule
            end, id)
            part.Depends = mergedDepends(shared.Depends, part.Depends)
            part.Priority = part.Priority or shared.Priority
            parts[#parts + 1] = part
        elseif sharedModule ~= nil then
            parts[#parts + 1] = {
                Id = id,
                Depends = mergedDepends(shared.Depends, nil),
                Priority = shared.Priority,
            }
        else
            error(`capability {id} has no module in this realm`, 2)
        end
    end
    return parts
end

return CapabilityResolve
