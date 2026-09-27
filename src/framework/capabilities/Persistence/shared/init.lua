--!strict
-- Persistence's descriptor: identity and composition facts for every realm.
-- It boots before everything else (a negative priority) because the rest of the
-- data layer depends on the profile being loadable.

return {
    Id = "Persistence",
    Depends = {},
    Priority = -100,
}
