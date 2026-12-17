--!strict
-- Sky Tycoon: generated via roblox-gamefactory using the 'tycoon' preset.

return {
    Name = "SkyTycoon",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Reward",
        "Tycoon",
        "Ui",
        "Pets",
        "Zones",
        "Codes",
        "Gacha",
        "Shop",
        "Rebirth",
        "ActionCamera",
        "AssetKit",
        "Npc",
        "Tutorial",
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
        ActionCamera = { Mode = "ThirdPersonWide", ShowAimRing = false, AllowSwitch = true },
        Worldgen = {
            Mode = "Bounded",
            Style = "Candy",
            MapRadius = 95,
            IslandCount = 4,
            IslandDistance = 50,
            CentralRadius = 34,
            CentralHeight = 4,
            PlatformMinRadius = 12,
            PlatformMaxRadius = 18,
        },
        Environment = {
            DayLengthSeconds = 180,
            Day = {
                Atmosphere = { 242, 184, 138 },
                Ambient = { 150, 126, 116 },
            },
        },
        Progress = {
            Milestones = { 50, 250, 1000, 5000 },
        },
        Reward = {
            Table = {
                [50] = { coins = 50 },
                [250] = { coins = 200 },
                [1000] = { coins = 750 },
                [5000] = { coins = 3500 },
            },
        },
        Shop = {
            Offers = {
                {
                    Id = "Speed",
                    PerLevel = 1,
                    BaseCost = 25,
                    Growth = 1.25,
                    MaxLevel = 25,
                },
                {
                    Id = "Magnet",
                    PerLevel = 2,
                    BaseCost = 40,
                    Growth = 1.3,
                    MaxLevel = 25,
                },
            },
        },
        Codes = {
            Items = {
                { Code = "RELEASE", Coins = 150 },
                { Code = "TYCOON", Coins = 250 },
            },
        },
        Achievements = {
            Items = {
                {
                    Id = "first_coins",
                    Title = "Getting Started",
                    Counter = "coins",
                    Target = 100,
                    RewardCoins = 50,
                },
                {
                    Id = "first_rebirth",
                    Title = "Reborn",
                    Counter = "rebirth_count",
                    Target = 1,
                    RewardCoins = 250,
                },
            },
        },
        Monetization = {
            Passes = {},
            Products = {},
        },
        Rebirth = {
            AutoRebirth = false,
            Levels = {
                { Coins = 2500, Multiplier = 2 },
                { Coins = 25000, Multiplier = 4 },
                { Coins = 250000, Multiplier = 8 },
            },
            Reset = { "upgrade_Speed", "upgrade_Magnet" },
        },
        Leaderboard = { Counter = "rebirth_count", PublishSeconds = 30, TopCount = 10 },
        Feedback = {
            Title = "Sky Tycoon",
            Rows = {
                {
                    Id = "coins",
                    Label = "coins",
                    Color = { 255, 214, 92 },
                    Size = 22,
                },
                {
                    Id = "rebirth_count",
                    Label = "rebirths",
                    Color = { 255, 130, 220 },
                    Size = 20,
                },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "rebirth_count", Source = "Progress", Counter = "rebirth_count" },
            },
        },
        Analytics = {
            Name = "SkyTycoon",
            Funnel = { "join", "first_pickup", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_pickup", Shop = "shop" },
        },
        DailyRewards = {
            Cycle = { 50, 100, 250, 500, 1000 },
            AutoClaim = false,
        },
        Ui = {
            Accent = { 255, 196, 68 },
            Background = { 28, 20, 18 },
            Surface = { 48, 34, 28 },
            Text = { 255, 244, 228 },
            Muted = { 188, 162, 140 },
            Disabled = { 118, 98, 88 },
            Corner = 12,
            Font = "GothamBold",
            Style = "Sleek",
        },
        Help = {
            Title = "HOW TO PLAY",
            Lines = {
                "Step on glowing green pads to buy droppers and earn passive coins.",
                "Press M for Menu -> Pets, Gacha, Quests, Codes or Settings.",
                "Press V (or CAM) to switch between 3rd person, 1st person, and top-down!",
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
