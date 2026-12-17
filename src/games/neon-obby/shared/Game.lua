--!strict
-- Neon Obby: generated via roblox-gamefactory using the 'obby' preset.

return {
    Name = "NeonObby",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Reward",
        "Obby",
        "Ui",
        "Codes",
        "Pets",
        "Shop",
        "Worldgen",
        "Environment",
        "Feedback",
        "Hud",
        "Monetization",
        "Analytics",
        "DailyRewards",
        "Leaderboard",
        "Audio",
        "Settings",
        "Achievements",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },
        Worldgen = {
            Mode = "Bounded",
            Style = "Cyber",
            MapRadius = 100,
            IslandCount = 0,
            CentralRadius = 24,
            CentralHeight = 4,
        },
        Environment = {
            DayLengthSeconds = 240,
            Day = {
                Atmosphere = { 110, 178, 236 },
                Ambient = { 108, 128, 160 },
            },
        },
        Progress = {
            Milestones = { 5, 15, 30, 50 },
        },
        Reward = {
            Table = {
                [5] = { coins = 50 },
                [15] = { coins = 150 },
                [30] = { coins = 500 },
                [50] = { coins = 1500 },
            },
        },
        Shop = {
            Offers = {
                {
                    Id = "Speed",
                    PerLevel = 1,
                    BaseCost = 30,
                    Growth = 1.28,
                    MaxLevel = 20,
                },
            },
        },
        Codes = {
            Items = {
                { Code = "RELEASE", Coins = 150 },
                { Code = "OBBY", Coins = 200 },
            },
        },
        Achievements = {
            Items = {
                {
                    Id = "runner",
                    Title = "Course Runner",
                    Counter = "coins",
                    Target = 100,
                    RewardCoins = 50,
                },
                {
                    Id = "champion",
                    Title = "Obby Champion",
                    Counter = "coins",
                    Target = 1000,
                    RewardCoins = 250,
                },
            },
        },
        Monetization = {
            Passes = {},
            Products = {},
        },
        Leaderboard = { Counter = "coins", PublishSeconds = 30, TopCount = 10 },
        Feedback = {
            Title = "Neon Obby",
            Rows = {
                {
                    Id = "coins",
                    Label = "coins",
                    Color = { 255, 214, 92 },
                    Size = 22,
                },
                {
                    Id = "upgrade_Speed",
                    Label = "speed",
                    Color = { 64, 240, 255 },
                    Size = 18,
                },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "upgrade_Speed", Source = "Progress", Counter = "upgrade_Speed" },
            },
        },
        Analytics = {
            Name = "NeonObby",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },
        DailyRewards = {
            Cycle = { 50, 100, 250, 500, 1000 },
            AutoClaim = false,
        },
        Ui = {
            Accent = { 64, 240, 255 },
            Background = { 8, 14, 28 },
            Surface = { 18, 28, 52 },
            Text = { 232, 248, 255 },
            Muted = { 132, 168, 196 },
            Disabled = { 76, 94, 120 },
            Corner = 4,
            Font = "Michroma",
            Style = "Cyber",
        },
        Help = {
            Title = "HOW TO PLAY",
            Lines = {
                "Jump across neon stages and avoid glowing lava.",
                "Reach checkpoints for coins and unlock Achievements.",
                "Press M for Menu (Pets/Codes/Settings) and V (or CAM) to switch camera views!",
            },
        },
        Audio = {
            Ambient = { SoundId = "rbxassetid://137658646948907", Volume = 0.25 },
            Sfx = {
                Hit = { SoundId = "rbxassetid://9113161406", Volume = 0.5 },
                Pickup = { SoundId = "rbxassetid://93529351909119", Volume = 0.45 },
            },
            Hooks = {
                { Capability = "Shop", Signal = "purchased", Sfx = "Pickup" },
            },
        },
    },
}
