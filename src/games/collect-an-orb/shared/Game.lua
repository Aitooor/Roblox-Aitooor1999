--!strict
-- Collect An Orb: a simulator, which is the genre Roblox's charts reward most. Collect orbs,
-- buy upgrades, and **rebirth** — reset the farm for a permanent multiplier — then do it
-- faster. This game holds **no logic at all**: it is a manifest, two generated hosts, and
-- numbers. The prestige, the shop, the pickups, the board and the HUD are capabilities.

return {
    Name = "CollectAnOrb",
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
        "Rebirth",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },

        -- A compact farm: a simulator's map is small and learnable, not an endless world.
        Worldgen = {
            Mode = "Bounded",
            MapRadius = 80,
            IslandCount = 4,
            IslandDistance = 45,
            CentralRadius = 30,
            CentralHeight = 4,
            PlatformMinRadius = 10,
            PlatformMaxRadius = 16,
        },

        Environment = {
            DayLengthSeconds = 180,
            -- A soft violet dusk, like the orb crowning its totem.
            Day = { Atmosphere = { 202, 162, 236 }, Ambient = { 130, 120, 146 } },
        },

        -- Orbs come back fast and are worth little per orb: the growth is the multiplier.
        Collectables = {
            Mode = "World",
            PerPlatform = { 2, 4 },
            RareChance = 0.08,
            CommonValue = 1,
            RareValue = 10,
            RespawnSeconds = 2,
        },

        Progress = { Milestones = { 10, 100, 1000, 10000 } },

        Reward = {
            Table = {
                [10] = { coins = 50 },
                [100] = { coins = 250 },
                [1000] = { coins = 1500 },
                [10000] = { coins = 15000 },
            },
        },

        -- A long ladder of small steps: the shop is the grind, the rebirth is the payoff.
        Shop = {
            Offers = {
                { Id = "Speed", PerLevel = 1, BaseCost = 25, Growth = 1.22, MaxLevel = 30 },
                { Id = "Magnet", PerLevel = 2, BaseCost = 40, Growth = 1.25, MaxLevel = 30 },
            },
        },

        Monetization = { Passes = {}, Products = {} },

        -- The prestige loop, and the only thing this game configures about it: what resets.
        -- `rebirth_count` is deliberately absent — `Prestige.KEEP` refuses to reset the record
        -- of the prestige itself, and the board below ranks exactly that counter.
        Rebirth = {
            AutoRebirth = true,
            Levels = {
                { Coins = 1000, Multiplier = 2 },
                { Coins = 10000, Multiplier = 4 },
                { Coins = 100000, Multiplier = 8 },
                { Coins = 1000000, Multiplier = 16 },
                { Coins = 10000000, Multiplier = 32 },
            },
            Reset = { "upgrade_Speed", "upgrade_Magnet" },
        },

        -- The board ranks how many times a player has prestiged: the simulator's brag.
        Leaderboard = { Counter = "rebirth_count", PublishSeconds = 30, TopCount = 10 },

        Feedback = {
            Title = "Collect An Orb",
            Rows = {
                { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
                { Id = "rebirth_count", Label = "rebirths", Color = { 255, 130, 220 }, Size = 20 },
                { Id = "upgrade_Speed", Label = "speed", Color = { 120, 220, 255 }, Size = 18 },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },

        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "rebirth_count", Source = "Progress", Counter = "rebirth_count" },
                { Id = "upgrade_Speed", Source = "Progress", Counter = "upgrade_Speed" },
            },
        },

        Analytics = {
            Name = "CollectAnOrb",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },

        -- The Ui capability draws a claim screen, so the player presses the button.
        DailyRewards = { Cycle = { 50, 100, 250, 500, 1000 }, AutoClaim = false },

        -- The look of this game's screens: the same shell as the others, its own colours.
        -- Collect An Orb is pink-violet, like the orb on top of its totem.
        Ui = { Accent = { 220, 120, 255 } },

        -- What the HOW TO PLAY tab says. Short lines: the tab is a reminder, not a manual.
        Help = {
            Title = "HOW TO PLAY",
            Lines = {
                "Run into orbs to collect them and buy upgrades.",
                "Rebirth trades your farm for a permanent multiplier.",
                "Each run reaches further than the last.",
            },
        },

        Audio = {},
    },
}
