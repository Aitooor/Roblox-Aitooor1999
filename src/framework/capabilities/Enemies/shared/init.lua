--!strict
-- Enemies' descriptor: identity and composition facts for every realm.
--
-- Server-authoritative wave spawner and enemy chase loop. Collaborates with
-- Economy and Progress lazily in `Start` so it composes into any arena or dungeon.

return {
    Id = "Enemies",
    Depends = {},
    Priority = 0,
}
