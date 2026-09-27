--!strict
-- Rebirth's descriptor: identity and composition facts for every realm.
--
-- A prestige loop is a capability, not a game's business: every simulator wants one, and the
-- rules (what it costs, what it grants, what it resets) are the same everywhere. What must
-- survive a rebirth is the game's to declare (`Rebirth.Keep`).

return {
    Id = "Rebirth",
    -- Only `Persistence`: the reset goes through its counter API, so a game that wants a
    -- prestige does not have to compose `Progress` as well.
    Depends = { "Persistence" },
    Priority = 0,
}
