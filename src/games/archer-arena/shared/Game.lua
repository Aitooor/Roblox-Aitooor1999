--!strict
-- Archer Arena: generated via roblox-gamefactory using the 'roguelike-arena' preset.

return {
    Name = "ArcherArena",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Reward",
        "Enemies",
        "AutoAttack",
        "ActionCamera",
        "Ui",
        "Abilities",
        "BossBar",
        "SkillDraft",
        "RunLoop",
        "Quests",
        "Codes",
        "Vfx",
        "AssetKit",
        "Npc",
        "Tutorial",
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
        "Settings",
        "Achievements",
    },
    Config = {
        Persistence = { AutosaveSeconds = 30 },
        Worldgen = {
            Mode = "Bounded",
            Style = "Dungeon",
            MapRadius = 85,
            IslandCount = 0,
            CentralRadius = 48,
            CentralHeight = 4,
        },
        ActionCamera = {
            Mode = "TopDown",
            AllowSwitch = true,
            Height = 34,
            BackOffset = 24,
            Fov = 55,
            Smoothness = 10,
            ShowAimRing = true,
            RingRadius = 4.2,
        },
        Environment = {
            DayLengthSeconds = 240,
            Day = {
                Atmosphere = { 152, 96, 138 },
                Ambient = { 110, 88, 120 },
            },
        },
        Enemies = {
            BaseCount = 4,
            CountPerWave = 2,
            BaseHp = 35,
            HpGrowth = 1.25,
            BaseSpeed = 9,
            SpeedPerWave = 0.4,
            RewardCoins = 10,
            ContactDamage = 15,
            WaveDelaySeconds = 2,
            SpawnRadius = 18,
        },
        AutoAttack = {
            BaseDamage = 20,
            DamagePerLevel = 8,
            FireIntervalSeconds = 0.65,
            SpeedPerLevel = 0.04,
            MinIntervalSeconds = 0.18,
            Range = 65,
            ProjectileSpeed = 85,
            StandStillRequired = true,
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
                    BaseCost = 30,
                    Growth = 1.28,
                    MaxLevel = 25,
                },
                {
                    Id = "AttackSpeed",
                    PerLevel = 1,
                    BaseCost = 40,
                    Growth = 1.32,
                    MaxLevel = 15,
                },
                {
                    Id = "Multishot",
                    PerLevel = 1,
                    BaseCost = 120,
                    Growth = 1.75,
                    MaxLevel = 5,
                },
            },
        },
        Monetization = {
            Passes = {},
            Products = {},
        },
        Leaderboard = { Counter = "waves_cleared", PublishSeconds = 30, TopCount = 10 },
        Feedback = {
            Title = "Archer Arena",
            Rows = {
                {
                    Id = "coins",
                    Label = "coins",
                    Color = { 255, 214, 92 },
                    Size = 22,
                },
                {
                    Id = "waves_cleared",
                    Label = "waves",
                    Color = { 255, 110, 72 },
                    Size = 20,
                },
                {
                    Id = "enemies_killed",
                    Label = "kills",
                    Color = { 120, 220, 255 },
                    Size = 18,
                },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "waves_cleared", Source = "Progress", Counter = "waves_cleared" },
                { Id = "enemies_killed", Source = "Progress", Counter = "enemies_killed" },
            },
        },
        Analytics = {
            Name = "ArcherArena",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },
        DailyRewards = {
            Cycle = { 50, 100, 250, 500, 1000 },
            AutoClaim = false,
        },
        Quests = {
            Items = {
                {
                    Id = "slay_10",
                    Title = "Slay 10 Enemies",
                    Counter = "enemies_killed",
                    Target = 10,
                    RewardCoins = 50,
                },
                {
                    Id = "clear_3",
                    Title = "Clear 3 Waves",
                    Counter = "waves_cleared",
                    Target = 3,
                    RewardCoins = 100,
                },
                {
                    Id = "slay_50",
                    Title = "Slay 50 Enemies",
                    Counter = "enemies_killed",
                    Target = 50,
                    RewardCoins = 250,
                },
            },
        },
        Codes = {
            Items = {
                { Code = "RELEASE", Coins = 150 },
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
                    Id = "wave_5",
                    Title = "Wave Survivor",
                    Counter = "waves_cleared",
                    Target = 5,
                    RewardCoins = 150,
                },
            },
        },
        Npc = {
            Npcs = {
                {
                    Id = "shopkeeper",
                    Name = "Shopkeeper",
                    Role = "Shopkeeper",
                    Position = { 14, 4, 14 },
                    OpenTab = "shop",
                    Greeting = "Welcome, warrior! Spend your coins on upgrades.",
                },
            },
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
                "Move to dodge enemies; stand still to auto-shoot.",
                "Press Shift/Q/E for Abilities, 1/2/3 for Skill Cards, and V for Camera.",
                "Press M for Menu -> Upgrades, Quests, Achievements or Settings!",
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
