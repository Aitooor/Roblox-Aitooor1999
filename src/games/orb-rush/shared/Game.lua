--!strict
-- Orb Rush: its composition and its numbers. The game holds no reusable logic — the
-- world, lighting, collectables, data, shop, monetization, analytics and the HUD are
-- capabilities, and this file only says which ones and with what values.

return {
    Name = "OrbRush",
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
    },
    Config = {
        Persistence = { AutosaveSeconds = 60 },

        Worldgen = {
            -- Endless: the world streams around the players, one deterministic chunk
            -- at a time, so the game has no edge.
            Mode = "Infinite",
            ChunkSize = 256,
            ViewChunks = 2,
            PlatformsMin = 1,
            PlatformsMax = 3,
        },

        Environment = {
            DayLengthSeconds = 240,
            -- Crisp cool daylight in the colour of its orbs: the first thing that tells the three
            -- games apart is the sky itself.
            Day = { Atmosphere = { 168, 202, 255 }, Ambient = { 122, 132, 144 } },
        },

        Collectables = {
            -- World: the pickups sit on the generated platforms and leave with the
            -- chunk that held them, so an endless game does not pile up Instances.
            Mode = "World",
            PerPlatform = { 2, 4 },
            RareChance = 0.15,
            CommonValue = 1,
            RareValue = 5,
            RespawnSeconds = 6,
        },

        Progress = { Milestones = { 1, 10, 50, 200 } },

        Reward = {
            Table = {
                [1] = { coins = 10 },
                [10] = { coins = 50 },
                [50] = { coins = 250 },
                [200] = { coins = 1000 },
            },
        },

        Shop = {
            Offers = {
                { Id = "Speed", PerLevel = 2, BaseCost = 60, Growth = 1.6, MaxLevel = 15 },
                { Id = "Magnet", PerLevel = 4, BaseCost = 80, Growth = 1.7, MaxLevel = 15 },
            },
        },

        -- No asset ids yet: the catalogue stays empty until the passes and products are
        -- created in the dashboard (an entry needs a real AssetId). Shape once they are,
        -- with the ids filled in:
        --   Passes = { { Id = "DoubleCoins", Name = "x2 coins", AssetId = 123456789,
        --                Effect = "Coins", Value = 2 } },
        --   Products = { { Id = "Coins100", Name = "100 coins", AssetId = 987654321, Coins = 100 } },
        Monetization = { Passes = {}, Products = {} },

        Feedback = {
            Title = "Orb Rush",
            Rows = {
                { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
                { Id = "orbs", Label = "orbs", Color = { 120, 220, 255 }, Size = 20 },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },

        -- What the HUD shows, and where each number comes from.
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "orbs", Source = "Progress", Counter = "orbs" },
            },
        },

        Analytics = {
            Name = "OrbRush",
            Funnel = { "join", "first_collectable", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_collectable", Shop = "shop" },
        },

        -- The Ui capability draws a claim screen, so the player presses the button instead of the
        -- reward arriving silently on join. Without a screen this must stay true, or nobody claims.
        DailyRewards = { Cycle = { 10, 20, 30, 50, 75, 100, 200 }, AutoClaim = false },

        -- The board ranks the coin balance; a Progress counter can be used instead by
        -- setting Counter = "orbs".
        Leaderboard = { PublishSeconds = 60, TopCount = 10 },

        -- No sounds yet: the framework never uploads audio (uploading costs Robux), so
        -- the ids come from Roblox's free catalogue and are yours to pick. Shape:
        --   Ambient = { SoundId = "rbxassetid://<id>", Volume = 0.35 },
        --   Sfx = {
        --       Collect = { SoundId = "rbxassetid://<id>", Volume = 0.6 },
        --       Purchase = { SoundId = "rbxassetid://<id>", Volume = 0.7 },
        --   },
        --   Hooks = {
        --       { Capability = "Collectables", Signal = "collected", Sfx = "Collect" },
        --       { Capability = "Shop", Signal = "purchased", Sfx = "Purchase" },
        --   },
        -- The look of this game's screens: the same shell as the others, its own colours. Orb Rush
        -- is cyan, like its orbs.
        Ui = { Accent = { 120, 220, 255 } },

        -- What the HOW TO PLAY tab says. Short lines: the tab is a reminder, not a manual.
        Help = {
            Title = "HOW TO PLAY",
            Lines = {
                "Run into the glowing orbs to collect them.",
                "Coins buy Speed and Magnet upgrades in UPGRADES.",
                "Come back every day to claim your streak in DAILY.",
            },
        },

        Audio = {},
    },
}
