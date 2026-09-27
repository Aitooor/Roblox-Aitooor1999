--!strict
-- Audio's descriptor: identity and composition facts for every realm.
--
-- Audio is a client thing that the server tells what happened, so both realms exist.
-- Nothing here depends on another capability at boot: the hooks resolve lazily.

return {
    Id = "Audio",
    Depends = {},
    Priority = 0,
}
