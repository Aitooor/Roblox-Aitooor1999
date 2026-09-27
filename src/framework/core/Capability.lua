--!strict
-- Pure capability registry maths: contract types, validation, dependency
-- ordering, realm module resolution and boot. The realm runners bind Roblox and
-- call Capability.assemble + Capability.boot with the modules they loaded.

local Capability = {}

-- What validate/order need: the composition facts.
export type Composition = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
}

-- What a capability module returns in one realm (spec §5.1). A capability that
-- only has shared code contributes no behaviour in a realm, so Init is optional.
export type Part = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
    Init: ((ctx: any) -> any)?,
    Start: ((ctx: any, api: any) -> ())?,
    Destroy: ((ctx: any, api: any) -> ())?,
}

-- Minimal shape of the logger a boot context may expose.
export type Reporter = {
    error: (self: Reporter, message: string) -> (),
}

-- Lookups used to resolve a capability in one realm.
export type Lookups = {
    shared: (id: string) -> any,
    realm: (id: string) -> any,
}

local function report(context: any, message: string)
    local logger = context.Logger :: Reporter?
    if logger then
        logger:error(message)
    end
end

-- Returns an error message when the composition is invalid, or nil when valid.
function Capability.validate(definitions: { Composition }): string?
    local byId: { [string]: Composition } = {}
    for _, definition in ipairs(definitions) do
        if byId[definition.Id] then
            return `duplicate capability id: {definition.Id}`
        end
        byId[definition.Id] = definition
    end
    for _, definition in ipairs(definitions) do
        for _, dependency in ipairs(definition.Depends or {}) do
            if not byId[dependency] then
                return `capability {definition.Id} depends on {dependency}, which is not composed`
            end
        end
    end
    return nil
end

-- Orders capabilities so every dependency boots before its dependent.
-- Ties fall back to Priority, then to id order. Throws on a cycle.
function Capability.order(definitions: { Composition }): { Composition }
    local problem = Capability.validate(definitions)
    if problem then
        error(problem, 2)
    end

    local byId: { [string]: Composition } = {}
    for _, definition in ipairs(definitions) do
        byId[definition.Id] = definition
    end

    local sorted: { Composition } = {}
    local state: { [string]: string } = {}

    local function visit(definition: Composition, stack: { string })
        local current = state[definition.Id]
        if current == "done" then
            return
        end
        if current == "visiting" then
            table.insert(stack, definition.Id)
            error(`dependency cycle: {table.concat(stack, " -> ")}`, 2)
        end

        state[definition.Id] = "visiting"
        table.insert(stack, definition.Id)

        local dependencies = table.clone(definition.Depends or {})
        table.sort(dependencies)
        for _, dependency in ipairs(dependencies) do
            visit(byId[dependency], stack)
        end

        table.remove(stack)
        state[definition.Id] = "done"
        table.insert(sorted, definition)
    end

    local seeded = table.clone(definitions)
    table.sort(seeded, function(a: Composition, b: Composition): boolean
        local priorityA = a.Priority or 0
        local priorityB = b.Priority or 0
        if priorityA ~= priorityB then
            return priorityA < priorityB
        end
        return a.Id < b.Id
    end)

    for _, definition in ipairs(seeded) do
        visit(definition, {})
    end

    return sorted
end

-- Resolves a capability's realm module through a lookup (a FindFirstChild-like
-- function returning the required module, or nil). Fails with a clear message
-- when the id has no module, when the module's Id does not match the id it was
-- resolved from (spec §5.1: "Id is the folder name"), or when it has no Init.
function Capability.resolveModule(lookup: (id: string) -> any, id: string): Part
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
function Capability.assemble(ids: { string }, lookups: Lookups): { Part }
    local parts: { Part } = {}
    for _, id in ipairs(ids) do
        -- The shared descriptor carries the composition facts for **every** realm, so it is read
        -- even when the realm has a module. It used not to be: a capability with a server part
        -- silently lost the Depends and Priority its descriptor declared, so the kernel ordered it
        -- as if it had neither. That is how a world was not ready when the pickups asked for it,
        -- and why a dependency could boot after its dependent.
        --
        -- A descriptor is still optional when the realm has a module (the kernel is not the place to
        -- demand one), it just means the part declares its own facts.
        local sharedModule = lookups.shared(id)
        if sharedModule ~= nil and type(sharedModule) ~= "table" then
            error(`capability {id} shared module did not return a table`, 2)
        end
        local shared: { Depends: { string }?, Priority: number? } = (
            sharedModule :: { Depends: { string }?, Priority: number? }?
        ) or {}

        -- A part may declare extra dependencies of its own (a client part that needs another
        -- client-only capability); the capability's own are never dropped, and the part wins on
        -- Priority because it is the more specific statement.
        local function mergedDepends(own: { string }?): { string }?
            local merged: { string } = {}
            local seen: { [string]: boolean } = {}
            for _, list in ipairs({ shared.Depends or {}, own or {} }) do
                for _, dependency in ipairs(list) do
                    if not seen[dependency] then
                        seen[dependency] = true
                        table.insert(merged, dependency)
                    end
                end
            end
            return if #merged > 0 then merged else nil
        end

        local realmModule = lookups.realm(id)
        if realmModule ~= nil then
            local part = Capability.resolveModule(function()
                return realmModule
            end, id)
            part.Depends = mergedDepends(part.Depends)
            part.Priority = part.Priority or shared.Priority
            parts[#parts + 1] = part
        elseif sharedModule ~= nil then
            parts[#parts + 1] = {
                Id = id,
                Depends = mergedDepends(nil),
                Priority = shared.Priority,
            }
        else
            error(`capability {id} has no module in this realm`, 2)
        end
    end
    return parts
end

-- Boots the composed capabilities in dependency order: Init all, then Start only
-- the ones that initialised. A capability that throws is reported and skipped; it
-- never brings down the rest (spec §5.2.6). The public API each capability returns
-- from Init is exposed through `context.get(id)`, passed to its Start, and returned.
function Capability.boot(parts: { Part }, context: any): { [string]: any }
    local byId: { [string]: Part } = {}
    local compositions: { Composition } = {}
    for _, part in ipairs(parts) do
        byId[part.Id] = part
        compositions[#compositions + 1] = { Id = part.Id, Depends = part.Depends, Priority = part.Priority }
    end

    if type(context.apis) ~= "table" then
        context.apis = {}
    end
    local apis: { [string]: any } = context.apis
    if type(context.get) ~= "function" then
        context.get = function(id: string): any
            return apis[id]
        end
    end

    local ordered = Capability.order(compositions)
    local initialised: { [string]: boolean } = {}

    -- A capability whose dependency did not initialise cannot work: skip it and
    -- say so, instead of handing it a context with a hole in it.
    local function missingDependency(composition: Composition): string?
        for _, dependency in ipairs(composition.Depends or {}) do
            if not initialised[dependency] then
                return dependency
            end
        end
        return nil
    end

    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part then
            local missing = missingDependency(composition)
            if missing then
                report(context, `capability {composition.Id} skipped: {missing} did not initialise`)
            elseif not part.Init then
                initialised[part.Id] = true
            else
                local ok, result = pcall(part.Init, context)
                if ok then
                    apis[part.Id] = result or true
                    initialised[part.Id] = true
                else
                    report(context, `capability {part.Id} failed to Init: {result}`)
                end
            end
        end
    end

    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part and initialised[part.Id] and part.Start then
            local ok, err = pcall(part.Start, context, apis[part.Id])
            if not ok then
                report(context, `capability {part.Id} failed to Start: {err}`)
            end
        end
    end

    return apis
end

-- Tears the composed capabilities down in reverse **boot** order (the order `boot`
-- computes from Depends and Priority, not the order the manifest happens to list), so
-- whatever was built last goes first. A capability that throws is reported and does not
-- stop the rest; this is the other half of the contract `Init`/`Start` open.
function Capability.destroy(parts: { Part }, context: any, apis: { [string]: any })
    local compositions: { Composition } = {}
    local byId: { [string]: Part } = {}
    for _, part in ipairs(parts) do
        compositions[#compositions + 1] = { Id = part.Id, Depends = part.Depends, Priority = part.Priority }
        byId[part.Id] = part
    end

    local ordered = Capability.order(compositions)
    for index = #ordered, 1, -1 do
        local id = ordered[index].Id
        local part = byId[id]
        if part and part.Destroy then
            local ok, err = pcall(part.Destroy, context, apis[id])
            if not ok then
                report(context, `capability {id} failed to Destroy: {err}`)
            end
        end
    end
end

return Capability
