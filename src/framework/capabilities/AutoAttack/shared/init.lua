--!strict
-- AutoAttack's descriptor: identity and composition facts for every realm.
--
-- Archero-style server-authoritative auto-archer: fires projectiles at the nearest
-- enemy while the player stands still, scaling with Shop/Progress upgrades.

return {
    Id = "AutoAttack",
    Depends = { "Enemies" },
    Priority = 0,
}
