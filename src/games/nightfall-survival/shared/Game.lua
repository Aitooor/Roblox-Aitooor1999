--!strict
-- Nightfall Survival: generated via roblox-gamefactory using the 'survival-horror' preset.

return {
    Name = "NightfallSurvival",
    Capabilities = {
        "Persistence",
        "Progress",
        "Ui",
        "ResourceMeter",
        "Enemies",
        "Combat",
        "Abilities",
        "Economy",
        "Boosts",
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
        "PlaytimeRewards",
        "DayEvents",
        "VipChat",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },
        Worldgen = {
            Mode = "Bounded",
            Style = "Dungeon",
            MapRadius = 85,
            IslandCount = 0,
            CentralRadius = 42,
            CentralHeight = 4,
        },
        ActionCamera = { Mode = "FirstPersonBob", AllowSwitch = true, ShowAimRing = false },
        Environment = {
            Preset = "Dungeon",
            DayLengthSeconds = 240,
            Day = {
                Atmosphere = { 152, 96, 138 },
                Ambient = { 110, 88, 120 },
            },
        },
        ResourceMeter = {},
        Enemies = {
            BaseCount = 3,
            CountPerWave = 2,
            BaseHp = 40,
            HpGrowth = 1.25,
            BaseSpeed = 10,
            SpeedPerWave = 0.4,
            RewardCoins = 15,
            ContactDamage = 18,
            WaveDelaySeconds = 3,
            SpawnRadius = 22,
        },
        Combat = { PvpEnabled = false },
        Boosts = {},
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
                { Code = "SURVIVE", Coins = 250 },
            },
        },
        Achievements = {
            Items = {
                {
                    Id = "first_blood",
                    Title = "First Blood",
                    Counter = "enemies_killed",
                    Target = 1,
                    RewardCoins = 50,
                },
                {
                    Id = "survivor",
                    Title = "Night Survivor",
                    Counter = "coins",
                    Target = 500,
                    RewardCoins = 250,
                },
            },
        },
        PlaytimeRewards = {},
        DayEvents = {},
        VipChat = {},
        Monetization = {
            Passes = {},
            Products = {},
        },
        Leaderboard = { Counter = "coins", PublishSeconds = 30, TopCount = 10 },
        Feedback = {
            Title = "Nightfall Survival",
            Rows = {
                {
                    Id = "coins",
                    Label = "coins",
                    Color = { 255, 214, 92 },
                    Size = 22,
                },
                {
                    Id = "enemies_killed",
                    Label = "kills",
                    Color = { 255, 110, 72 },
                    Size = 18,
                },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "enemies_killed", Source = "Progress", Counter = "enemies_killed" },
            },
        },
        Analytics = {
            Name = "NightfallSurvival",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },
        DailyRewards = {
            Cycle = { 50, 100, 250, 500, 1000 },
            AutoClaim = false,
        },
        Ui = {
            Accent = { 255, 110, 72 },
            Background = { 16, 12, 20 },
            Surface = { 32, 22, 36 },
            Text = { 245, 236, 230 },
            Muted = { 164, 146, 160 },
            Disabled = { 96, 82, 98 },
            Corner = 6,
            Font = "Merriweather",
            Style = "Ornate",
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
                { Capability = "Enemies", Signal = "killed", Sfx = "Hit" },
                { Capability = "Shop", Signal = "purchased", Sfx = "Pickup" },
            },
        },
    },
}
