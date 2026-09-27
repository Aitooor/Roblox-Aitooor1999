--!strict
-- Timers' descriptor: identity and composition facts for every realm.
--
-- A clock is something a game wants and no game should write: a round, a cooldown, a
-- respawn window. The maths is pure in `Countdown`; the server part is the only ticker.

return {
    Id = "Timers",
    Depends = {},
    Priority = 0,
}
