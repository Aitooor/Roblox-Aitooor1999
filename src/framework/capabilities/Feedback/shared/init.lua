--!strict
-- Feedback's descriptor: its identity and its composition facts in every realm.
-- The shared part is what makes a capability resolvable in a realm where it has no
-- part of its own, so a client-only capability still declares its dependencies here.

return {
    Id = "Feedback",
    Depends = {},
    Priority = 0,
}
