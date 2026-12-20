--!strict
-- Composition: Escapa de este pueblo v25 test clone running 100% on GameFramework.
-- FloatingText displays confirmed grants independently from persistent balances.

return {
    Name = "EscapaPuebloTest",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Timers",
        "MatchPhases",
        "Locale",
        "Pathfinding",
        "RoomVote",
        "ReceiptLedger",
        "FlightController",
        "StalkerAI",
        "HidingSpots",
        "CustomHudKit",
        "SurvivalGames",
        "FloatingText",
    },
    Config = {
        Persistence = {
            Backend = "Memory",
            Store = "EscapaPuebloTest_v1",
            AutosaveSeconds = 42,
        },
        Progress = {
            Milestones = { 1, 5, 10, 25, 100 },
        },
        MatchPhases = {
            InitialPhase = "Plaza",
        },
        Locale = {
            Languages = { "ES", "EN", "PT" },
            Codes = { "es", "en", "pt" },
        },
        Timers = {},
    },
}
