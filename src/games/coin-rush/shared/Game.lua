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
        "Ui",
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

        -- A small, fixed arena: a round has to be learnable, so the map is not endless.
        -- The numbers keep the central disc and the ring of islands from overlapping.
        Worldgen = {
            Mode = "Bounded",
            MapRadius = 70,
            IslandCount = 5,
            IslandDistance = 40,
            CentralRadius = 26,
            CentralHeight = 4,
            PlatformMinRadius = 8,
            PlatformMaxRadius = 14,
        },

        -- A short, bright day, so a round sees more than one mood.
        Environment = {
            DayLengthSeconds = 120,
            -- A warm golden hour to match its coins.
            Day = { Atmosphere = { 255, 213, 148 }, Ambient = { 150, 134, 118 } },
        },

        -- "World" mode puts the pickups on the arena's actual platforms, so none of them
        -- float over the gap between the disc and the islands.
        Collectables = {
            Mode = "World",
            PerPlatform = { 2, 4 },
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
                { Id = "Speed", PerLevel = 3, BaseCost = 80, Growth = 1.8, MaxLevel = 12 },
                { Id = "Magnet", PerLevel = 5, BaseCost = 100, Growth = 1.9, MaxLevel = 12 },
            },
        },

        Monetization = { Passes = {}, Products = {} },

        Feedback = {
            Title = "Coin Rush",
            Rows = {
                { Id = "rush_score", Label = "this round", Color = { 120, 255, 180 }, Size = 22 },
                { Id = "rush_best", Label = "best round", Color = { 255, 214, 92 }, Size = 20 },
                { Id = "coins", Label = "coins", Color = { 200, 205, 230 }, Size = 18 },
            },
            Toasts = { Capacity = 4, Ttl = 2 },
        },

        Hud = {
            Stats = {
                { Id = "rush_score", Source = "Progress", Counter = "rush_score" },
                { Id = "rush_best", Source = "Progress", Counter = "rush_best" },
                { Id = "coins", Source = "Economy" },
            },
        },

        Analytics = {
            Name = "CoinRush",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },

        -- The Ui capability draws a claim screen, so the player presses the button.
        DailyRewards = { Cycle = { 25, 50, 100, 200 }, AutoClaim = false },

        -- The board ranks the **best round** a player ever had, not the round in progress
        -- (which starts at zero every minute and would wipe a record).
        Leaderboard = { Counter = "rush_best", PublishSeconds = 30, TopCount = 10 },

        -- The look of this game's screens: the same shell as the others, its own colours. Coin Rush
        -- is gold, like its coins.
        Ui = { Accent = { 255, 202, 64 } },

        -- What the HOW TO PLAY tab says. Short lines: the tab is a reminder, not a manual.
        Help = {
            Title = "HOW TO PLAY",
            Lines = {
                "Grab as many coins as you can before the clock runs out.",
                "The arena resets every round — learn it and beat your best.",
                "Spend coins on Speed and Magnet in UPGRADES.",
            },
        },

        Audio = {},
        Timers = {},
    },
}
