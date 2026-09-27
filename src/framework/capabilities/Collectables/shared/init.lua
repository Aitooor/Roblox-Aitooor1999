--!strict
-- Collectables' descriptor: identity and composition facts for every realm.
--
-- `Worldgen` is deliberately **not** declared: `Mode = "Disc"` needs nothing from the
-- world, and a game that does not compose `Worldgen` must still boot. `World` mode
-- looks it up lazily and refuses clearly if it is missing; `Worldgen` boots first
-- because it has a lower priority.

return {
    Id = "Collectables",
    Depends = { "Economy", "Progress" },
    Priority = 0,
}
