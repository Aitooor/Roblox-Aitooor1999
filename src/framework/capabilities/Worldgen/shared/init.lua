--!strict
-- Worldgen's descriptor: identity and composition facts for every realm.
--
-- Its priority is negative so it initialises before anything that wants to live in
-- the world (collectables), even though those capabilities do not depend on it.

return {
    Id = "Worldgen",
    Depends = {},
    Priority = -10,
}
