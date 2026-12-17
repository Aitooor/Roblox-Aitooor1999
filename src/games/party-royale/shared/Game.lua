--!strict
-- Party Royale: generated via roblox-gamefactory using the 'party-minigames' preset.

return {
    Name = "PartyRoyale",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Ui",
        "Minigames",
        "LootTable",
        "Checkpoints",
        "Clans",
        "Boosts",
        "Mounts",
        "SpinWheel",
        "PlaytimeRewards",
        "SeasonPass",
        "DayEvents",
        "VipChat",
        "ActionCamera",
        "Environment",
        "Worldgen",
        "Shop",
        "Codes",
        "Vfx",
        "AssetKit",
        "Feedback",
        "Hud",
        "Reward",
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
            Style = "Candy",
            MapRadius = 85,
            IslandCount = 0,
            CentralRadius = 42,
            CentralHeight = 4,
        },
        ActionCamera = { Mode = "ThirdPersonWide", AllowSwitch = true, ShowAimRing = false },
        Environment = {
            Preset = "Candy",
            DayLengthSeconds = 240,
            Day = {
                Atmosphere = { 190, 224, 255 },
                Ambient = { 156, 164, 186 },
            },
        },
        Minigames = {},
        LootTable = {},
        Checkpoints = {},
        Clans = {},
        Boosts = {},
        Mounts = {},
        SpinWheel = {},
        PlaytimeRewards = {},
        SeasonPass = {},
        DayEvents = {},
        VipChat = {},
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
                    Id = "Speed",
                    PerLevel = 1,
                    BaseCost = 30,
                    Growth = 1.28,
                    MaxLevel = 20,
                },
                {
                    Id = "Magnet",
                    PerLevel = 2,
                    BaseCost = 40,
                    Growth = 1.3,
                    MaxLevel = 20,
                },
            },
        },
        Codes = {
            Items = {
                { Code = "RELEASE", Coins = 150 },
                { Code = "PARTY", Coins = 250 },
            },
        },
        Achievements = {
            Items = {
                {
                    Id = "first_win",
                    Title = "Party Starter",
                    Counter = "wins",
                    Target = 1,
                    RewardCoins = 100,
                },
                {
                    Id = "champion",
                    Title = "Party Champion",
                    Counter = "coins",
                    Target = 500,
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
            Title = "Party Royale",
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
            Name = "PartyRoyale",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },
        DailyRewards = {
            Cycle = { 50, 100, 250, 500, 1000 },
            AutoClaim = false,
        },
        Ui = {
            Accent = { 255, 112, 210 },
            Background = { 24, 30, 56 },
            Surface = { 44, 54, 92 },
            Text = { 250, 250, 255 },
            Muted = { 176, 192, 226 },
            Disabled = { 110, 122, 152 },
            Corner = 18,
            Font = "FredokaOne",
            Style = "Chunky",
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
