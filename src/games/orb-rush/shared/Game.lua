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
        "Shop",
        "Monetization",
        "Analytics",
    },
    Config = {
        Persistence = { AutosaveSeconds = 60 },

        Worldgen = {
            -- Bounded: Orb Rush is one island ring. Flip this to "Infinite" for the
            -- endless procedural world once collectables can stream with it.
            Mode = "Bounded",
            MapRadius = 130,
            IslandCount = 8,
            IslandDistance = 60,
            CentralRadius = 70,
            CentralHeight = 6,
        },

        Environment = { DayLengthSeconds = 240 },

        Collectables = {
            Count = 40,
            MapRadius = 130,
            Height = 3.5,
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
                { Id = "Speed", PerLevel = 2, BaseCost = 150, Growth = 1.6, MaxLevel = 5 },
                { Id = "Magnet", PerLevel = 4, BaseCost = 200, Growth = 1.7, MaxLevel = 5 },
            },
        },

        -- No asset ids yet: the catalogue is empty on purpose until the storefront
        -- exists (Plan 8), and an empty catalogue sells nothing rather than failing.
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

        Analytics = { Name = "OrbRush", Funnel = { "join", "first_collectable", "shop" } },
    },
}
