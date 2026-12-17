--!strict
-- Blade Clash: generated via roblox-gamefactory using the 'pvp-arena' preset.

return {
    Name = "BladeClash",
    Capabilities = {
        "Combat",
        "Lobby",
        "Ui",
        "Abilities",
        "ActionCamera",
        "Persistence",
        "Settings",
        "Progress",
        "Achievements",
        "Economy",
        "Shop",
        "Codes",
        "Vfx",
        "AssetKit",
        "Worldgen",
        "Environment",
        "Feedback",
        "Hud",
        "Reward",
        "Monetization",
        "Analytics",
        "DailyRewards",
        "Leaderboard",
        "Audio",
        "SeasonPass",
        "DayEvents",
        "VipChat",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },
        Worldgen = {
            Mode = "Bounded",
            Style = "Cyber",
            MapRadius = 90,
            IslandCount = 0,
            CentralRadius = 42,
            CentralHeight = 4,
        },
        ActionCamera = { Mode = "OverShoulder", AllowSwitch = true, ShowAimRing = false },
        Combat = { PvpEnabled = true },
        Lobby = { MinPlayers = 2, CountdownSeconds = 5 },
        Environment = {
            DayLengthSeconds = 240,
            Day = {
                Atmosphere = { 110, 178, 236 },
                Ambient = { 108, 128, 160 },
            },
        },
        Progress = {
            Milestones = { 5, 25, 100, 500 },
        },
        Reward = {
            Table = {
                [5] = { coins = 50 },
                [25] = { coins = 200 },
                [100] = { coins = 1000 },
                [500] = { coins = 5000 },
            },
        },
        Shop = {
            Offers = {
                {
                    Id = "Damage",
                    PerLevel = 1,
                    BaseCost = 35,
                    Growth = 1.3,
                    MaxLevel = 20,
                },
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
                { Code = "ARENA", Coins = 250 },
            },
        },
        Achievements = {
            Items = {
                {
                    Id = "first_win",
                    Title = "First Victory",
                    Counter = "wins",
                    Target = 1,
                    RewardCoins = 100,
                },
                {
                    Id = "veteran",
                    Title = "Arena Veteran",
                    Counter = "coins",
                    Target = 500,
                    RewardCoins = 250,
                },
            },
        },
        SeasonPass = {},
        DayEvents = {},
        VipChat = {},
        Monetization = {
            Passes = {},
            Products = {},
        },
        Leaderboard = { Counter = "coins", PublishSeconds = 30, TopCount = 10 },
        Feedback = {
            Title = "Blade Clash",
            Rows = {
                {
                    Id = "coins",
                    Label = "coins",
                    Color = { 255, 214, 92 },
                    Size = 22,
                },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
            },
        },
        Analytics = {
            Name = "BladeClash",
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
                "Explore the arena and collect pickups to earn coins.",
                "Spend coins in the shop to upgrade your stats.",
                "Climb the leaderboard and unlock milestones.",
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
