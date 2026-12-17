--!strict
-- Gacha's descriptor: identity and composition facts for every realm.
-- Inventory is resolved lazily in Start so Gacha does not hard-depend on it.

return {
    Id = "Gacha",
    Depends = { "Persistence", "Economy", "Ui" },
    Priority = 0,
}
