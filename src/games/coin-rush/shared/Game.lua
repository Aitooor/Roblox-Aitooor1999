--!strict
-- Coin Rush: a timed round. Grab what you can before the clock runs out, and the arena
-- starts over. The game holds no reusable logic — the arena, the pickups, the data, the
-- shop, the board, the HUD and the clock are capabilities, and this file says which ones
-- and with what values. Its own rule (a round) lives in `server/Round.lua`.

return {
    Name = "CoinRush",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Reward",
        "Collectables",
        "Worldgen",
        "Environment",
        "Feedback",
        "Hud",
        "Shop",
        "Monetization",
        "Analytics",
        "DailyRewards",
        "Leaderboard",
        "Audio",
        "Timers",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },

        -- A small, fixed arena: a round has to be learnable, so the map is not endless
        -- and it is not big.
        Worldgen = {
            Mode = "Bounded",
            MapRadius = 60,
            IslandCount = 5,
            IslandDistance = 30,
            CentralRadius = 40,
            CentralHeight = 4,
        },

        -- A short, bright day, so a round sees more than one mood.
        Environment = { DayLengthSeconds = 120 },

        Collectables = {
            Mode = "Disc",
            Count = 25,
            MapRadius = 55,
            Height = 3.5,
            RareChance = 0.2,
            CommonValue = 2,
            RareValue = 10,
            RespawnSeconds = 4,
        },

        Progress = { Milestones = { 5, 25, 100, 400 } },

        Reward = {
            Table = {
                [5] = { coins = 25 },
                [25] = { coins = 100 },
                [100] = { coins = 400 },
                [400] = { coins = 1500 },
            },
        },

        -- Dearer than Orb Rush's, because a round pays faster.
        Shop = {
            Offers = {
                { Id = "Speed", PerLevel = 3, BaseCost = 250, Growth = 1.8, MaxLevel = 4 },
                { Id = "Magnet", PerLevel = 5, BaseCost = 300, Growth = 1.9, MaxLevel = 4 },
            },
        },

        Monetization = { Passes = {}, Products = {} },

        Feedback = {
            Title = "Coin Rush",
            Rows = {
                { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
                { Id = "rush_score", Label = "round score", Color = { 120, 255, 180 }, Size = 20 },
            },
            Toasts = { Capacity = 4, Ttl = 2 },
        },

        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "rush_score", Source = "Progress", Counter = "rush_score" },
            },
        },

        Analytics = {
            Name = "CoinRush",
            Funnel = { "join", "first_pickup", "round_end" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "round_end" },
        },

        DailyRewards = { Cycle = { 25, 50, 100, 200 } },

        -- The board ranks this game's own score, which is the counter the round counts.
        Leaderboard = { Counter = "rush_score", PublishSeconds = 30, TopCount = 10 },

        Audio = {},
        Timers = {},
    },
}
