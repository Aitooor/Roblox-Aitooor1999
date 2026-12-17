// Ready-to-use, Charts-oriented game blueprints so any AI can scaffold a full,
// balanced game in one call and only customize theme, numbers, and new mechanics.

export const THEMES = {
    "dark-dungeon": {
        description: "Dark roguelike dungeon (Archero / Doors / Dungeon Quest).",
        ui: {
            Background: [16, 12, 20],
            Surface: [32, 22, 36],
            Accent: [255, 110, 72],
            Text: [245, 236, 230],
            Muted: [164, 146, 160],
            Disabled: [96, 82, 98],
            Corner: 6,
            Font: "Merriweather",
            Style: "Ornate",
        },
        day: { Atmosphere: [152, 96, 138], Ambient: [110, 88, 120] },
    },
    "candy-pop": {
        description: "Vibrant playful simulator (Pet Simulator / Adopt Me / Grow a Garden).",
        ui: {
            Background: [24, 30, 56],
            Surface: [44, 54, 92],
            Accent: [255, 112, 210],
            Text: [250, 250, 255],
            Muted: [176, 192, 226],
            Disabled: [110, 122, 152],
            Corner: 18,
            Font: "FredokaOne",
            Style: "Chunky",
        },
        day: { Atmosphere: [190, 224, 255], Ambient: [156, 164, 186] },
    },
    "cyber-neon": {
        description: "High-contrast neon arena (Blade Ball / BedWars / Anime Defenders).",
        ui: {
            Background: [8, 14, 28],
            Surface: [18, 28, 52],
            Accent: [64, 240, 255],
            Text: [232, 248, 255],
            Muted: [132, 168, 196],
            Disabled: [76, 94, 120],
            Corner: 4,
            Font: "Michroma",
            Style: "Cyber",
        },
        day: { Atmosphere: [110, 178, 236], Ambient: [108, 128, 160] },
    },
    "sunset-adventure": {
        description: "Warm adventure & tycoon (Blox Fruits / Brookhaven).",
        ui: {
            Background: [28, 20, 18],
            Surface: [48, 34, 28],
            Accent: [255, 196, 68],
            Text: [255, 244, 228],
            Muted: [188, 162, 140],
            Disabled: [118, 98, 88],
            Corner: 12,
            Font: "GothamBold",
            Style: "Sleek",
        },
        day: { Atmosphere: [242, 184, 138], Ambient: [150, 126, 116] },
    },
};

export const PRESETS = {
    simulator: {
        description:
            "Bounded farm + collectables + shop upgrades + rebirth prestige + leaderboard + daily rewards + HUD/UI (zero custom Luau required).",
        capabilities: [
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
            "Crafting",
            "PlaytimeRewards",
            "SpinWheel",
            "Boosts",
            "Mounts",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    MapRadius: 80,
                    IslandCount: 4,
                    IslandDistance: 45,
                    CentralRadius: 30,
                    CentralHeight: 4,
                    PlatformMinRadius: 10,
                    PlatformMaxRadius: 16,
                },
                Environment: {
                    DayLengthSeconds: 180,
                    Day: { Atmosphere: [202, 162, 236], Ambient: [130, 120, 146] },
                },
                Collectables: {
                    Mode: "World",
                    PerPlatform: [2, 4],
                    RareChance: 0.08,
                    CommonValue: 1,
                    RareValue: 10,
                    RespawnSeconds: 2,
                },
                Progress: { Milestones: [10, 100, 1000, 10000] },
                Reward: {
                    Table: {
                        10: { coins: 50 },
                        100: { coins: 250 },
                        1000: { coins: 1500 },
                        10000: { coins: 15000 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Speed", PerLevel: 1, BaseCost: 25, Growth: 1.22, MaxLevel: 30 },
                        { Id: "Magnet", PerLevel: 2, BaseCost: 40, Growth: 1.25, MaxLevel: 30 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Rebirth: {
                    AutoRebirth: true,
                    Levels: [
                        { Coins: 1000, Multiplier: 2 },
                        { Coins: 10000, Multiplier: 4 },
                        { Coins: 100000, Multiplier: 8 },
                        { Coins: 1000000, Multiplier: 16 },
                    ],
                    Reset: ["upgrade_Speed", "upgrade_Magnet"],
                },
                Crafting: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                Boosts: {},
                Mounts: {},
                Leaderboard: { Counter: "rebirth_count", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "rebirth_count", Label: "rebirths", Color: [255, 130, 220], Size: 20 },
                        { Id: "upgrade_Speed", Label: "speed", Color: [120, 220, 255], Size: 18 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "rebirth_count", Source: "Progress", Counter: "rebirth_count" },
                        { Id: "upgrade_Speed", Source: "Progress", Counter: "upgrade_Speed" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Quests: {
                    Items: [
                        { Id: "slay_10", Title: "Slay 10 Enemies", Counter: "enemies_killed", Target: 10, RewardCoins: 50 },
                        { Id: "clear_3", Title: "Clear 3 Waves", Counter: "waves_cleared", Target: 3, RewardCoins: 100 },
                        { Id: "slay_50", Title: "Slay 50 Enemies", Counter: "enemies_killed", Target: 50, RewardCoins: 250 },
                    ],
                },
                Codes: {
                    Items: [{ Code: "RELEASE", Coins: 150 }],
                },
                Achievements: {
                    Items: [
                        { Id: "first_blood", Title: "First Blood", Counter: "enemies_killed", Target: 1, RewardCoins: 50 },
                        { Id: "wave_5", Title: "Wave Survivor", Counter: "waves_cleared", Target: 5, RewardCoins: 150 },
                    ],
                },
                SeasonPass: {},
                DayEvents: {},
                VipChat: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                Npc: {
                    Npcs: [
                        {
                            Id: "shopkeeper",
                            Name: "Shopkeeper",
                            Role: "Shopkeeper",
                            Position: [14, 4, 14],
                            OpenTab: "shop",
                            Greeting: "Welcome, warrior! Spend your coins on upgrades.",
                        },
                    ],
                },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [
                        { Capability: "Enemies", Signal: "killed", Sfx: "Hit" },
                        { Capability: "Shop", Signal: "purchased", Sfx: "Pickup" },
                    ],
                },
            };
        },
    },
    "endless-collectathon": {
        description:
            "Infinite streaming worldgen + collectables + shop upgrades + milestones + leaderboard + daily rewards + HUD/UI.",
        capabilities: [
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
            "SeasonPass",
            "DayEvents",
            "VipChat",
            "PlaytimeRewards",
            "SpinWheel",
            "Matchmaking",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 45 },
                Worldgen: {
                    Mode: "Infinite",
                    ChunkSize: 64,
                    ViewDistance: 2,
                    PlatformsPerChunk: 2,
                },
                Environment: { DayLengthSeconds: 240 },
                Collectables: {
                    Mode: "World",
                    PerPlatform: [1, 3],
                    RareChance: 0.15,
                    CommonValue: 1,
                    RareValue: 5,
                    RespawnSeconds: 6,
                },
                Progress: { Milestones: [10, 50, 250, 1000] },
                Reward: {
                    Table: {
                        10: { coins: 25 },
                        50: { coins: 100 },
                        250: { coins: 500 },
                        1000: { coins: 2500 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Speed", PerLevel: 1, BaseCost: 20, Growth: 1.35, MaxLevel: 20 },
                        { Id: "Magnet", PerLevel: 2, BaseCost: 35, Growth: 1.4, MaxLevel: 20 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "upgrade_Speed", Label: "speed", Color: [120, 220, 255], Size: 18 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "upgrade_Speed", Source: "Progress", Counter: "upgrade_Speed" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [25, 50, 100, 200, 500], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [
                        { Capability: "Enemies", Signal: "killed", Sfx: "Hit" },
                        { Capability: "Shop", Signal: "purchased", Sfx: "Pickup" },
                    ],
                },
            };
        },
    },
    "timed-rounds": {
        description:
            "Bounded arena + server countdown timer + collectables + shop + leaderboard + daily rewards + HUD/UI.",
        capabilities: [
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
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 45 },
                Worldgen: {
                    Mode: "Bounded",
                    MapRadius: 90,
                    IslandCount: 4,
                    IslandDistance: 50,
                    CentralRadius: 28,
                    CentralHeight: 4,
                    PlatformMinRadius: 10,
                    PlatformMaxRadius: 15,
                },
                Environment: { DayLengthSeconds: 120 },
                Collectables: {
                    Mode: "World",
                    PerPlatform: [2, 3],
                    RareChance: 0.12,
                    CommonValue: 2,
                    RareValue: 10,
                    RespawnSeconds: 3,
                },
                Progress: { Milestones: [20, 100, 500] },
                Reward: {
                    Table: {
                        20: { coins: 40 },
                        100: { coins: 200 },
                        500: { coins: 1000 },
                    },
                },
                Shop: {
                    Offers: [{ Id: "Speed", PerLevel: 1, BaseCost: 30, Growth: 1.3, MaxLevel: 20 }],
                },
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [{ Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 }],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [{ Id: "coins", Source: "Economy" }],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 200, 400, 800], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [
                        { Capability: "Enemies", Signal: "killed", Sfx: "Hit" },
                        { Capability: "Shop", Signal: "purchased", Sfx: "Pickup" },
                    ],
                },
            };
        },
    },
    "roguelike-arena": {
        description:
            "Archero-style wave survival arena: stand still to auto-shoot waves of enemies, buy Damage/AttackSpeed/Multishot upgrades, and climb the wave leaderboard.",
        defaultTheme: "dark-dungeon",
        capabilities: [
            "Persistence",
            "Economy",
            "Progress",
            "Reward",
            "Enemies",
            "AutoAttack",
            "ActionCamera",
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
            "Ui",
            "Shop",
            "Monetization",
            "Analytics",
            "DailyRewards",
            "Leaderboard",
            "Audio",
            "Settings",
            "Achievements",
            "SeasonPass",
            "DayEvents",
            "VipChat",
            "PlaytimeRewards",
            "SpinWheel",
            "Matchmaking",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Dungeon",
                    MapRadius: 85,
                    IslandCount: 0,
                    CentralRadius: 48,
                    CentralHeight: 4,
                },
                ActionCamera: {
                    Mode: "TopDown",
                    AllowSwitch: true,
                    Height: 34,
                    BackOffset: 24,
                    Fov: 55,
                    Smoothness: 10,
                    ShowAimRing: true,
                    RingRadius: 4.2,
                },
                Environment: {
                    DayLengthSeconds: 240,
                    Day: { Atmosphere: [152, 96, 138], Ambient: [110, 88, 120] },
                },
                Enemies: {
                    BaseCount: 4,
                    CountPerWave: 2,
                    BaseHp: 35,
                    HpGrowth: 1.25,
                    BaseSpeed: 9,
                    SpeedPerWave: 0.4,
                    RewardCoins: 10,
                    ContactDamage: 15,
                    WaveDelaySeconds: 2,
                    SpawnRadius: 18,
                },
                AutoAttack: {
                    BaseDamage: 20,
                    DamagePerLevel: 8,
                    FireIntervalSeconds: 0.65,
                    SpeedPerLevel: 0.04,
                    MinIntervalSeconds: 0.18,
                    Range: 65,
                    ProjectileSpeed: 85,
                    StandStillRequired: true,
                },
                Progress: { Milestones: [5, 25, 100, 500] },
                Reward: {
                    Table: {
                        5: { coins: 50 },
                        25: { coins: 200 },
                        100: { coins: 1000 },
                        500: { coins: 5000 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Damage", PerLevel: 1, BaseCost: 30, Growth: 1.28, MaxLevel: 25 },
                        { Id: "AttackSpeed", PerLevel: 1, BaseCost: 40, Growth: 1.32, MaxLevel: 15 },
                        { Id: "Multishot", PerLevel: 1, BaseCost: 120, Growth: 1.75, MaxLevel: 5 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "waves_cleared", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "waves_cleared", Label: "waves", Color: [255, 110, 72], Size: 20 },
                        { Id: "enemies_killed", Label: "kills", Color: [120, 220, 255], Size: 18 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "waves_cleared", Source: "Progress", Counter: "waves_cleared" },
                        { Id: "enemies_killed", Source: "Progress", Counter: "enemies_killed" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Quests: {
                    Items: [
                        { Id: "slay_10", Title: "Slay 10 Enemies", Counter: "enemies_killed", Target: 10, RewardCoins: 50 },
                        { Id: "clear_3", Title: "Clear 3 Waves", Counter: "waves_cleared", Target: 3, RewardCoins: 100 },
                        { Id: "slay_50", Title: "Slay 50 Enemies", Counter: "enemies_killed", Target: 50, RewardCoins: 250 },
                    ],
                },
                Codes: {
                    Items: [{ Code: "RELEASE", Coins: 150 }],
                },
                Achievements: {
                    Items: [
                        { Id: "first_blood", Title: "First Blood", Counter: "enemies_killed", Target: 1, RewardCoins: 50 },
                        { Id: "wave_5", Title: "Wave Survivor", Counter: "waves_cleared", Target: 5, RewardCoins: 150 },
                    ],
                },
                SeasonPass: {},
                DayEvents: {},
                VipChat: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                Npc: {
                    Npcs: [
                        {
                            Id: "shopkeeper",
                            Name: "Shopkeeper",
                            Role: "Shopkeeper",
                            Position: [14, 4, 14],
                            OpenTab: "shop",
                            Greeting: "Welcome, warrior! Spend your coins on upgrades.",
                        },
                    ],
                },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [
                        { Capability: "Enemies", Signal: "killed", Sfx: "Hit" },
                        { Capability: "Shop", Signal: "purchased", Sfx: "Pickup" },
                    ],
                },
            };
        },
    },
    tycoon: {
        description:
            "Plot-based tycoon + pets + zones + gacha + codes + shop upgrades + rebirth prestige + leaderboard + daily rewards + HUD/UI.",
        defaultTheme: "sunset-adventure",
        capabilities: [
            "Persistence",
            "Economy",
            "Progress",
            "Reward",
            "Tycoon",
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
            "Ui",
            "Monetization",
            "Analytics",
            "DailyRewards",
            "Leaderboard",
            "Audio",
            "Settings",
            "Achievements",
            "Crafting",
            "PlaytimeRewards",
            "SpinWheel",
            "Boosts",
            "Mounts",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                ActionCamera: {
                    Mode: "ThirdPersonWide",
                    ShowAimRing: false,
                    AllowSwitch: true,
                },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Candy",
                    MapRadius: 95,
                    IslandCount: 4,
                    IslandDistance: 50,
                    CentralRadius: 34,
                    CentralHeight: 4,
                    PlatformMinRadius: 12,
                    PlatformMaxRadius: 18,
                },
                Environment: {
                    DayLengthSeconds: 180,
                    Day: { Atmosphere: [242, 184, 138], Ambient: [150, 126, 116] },
                },
                Progress: { Milestones: [50, 250, 1000, 5000] },
                Reward: {
                    Table: {
                        50: { coins: 50 },
                        250: { coins: 200 },
                        1000: { coins: 750 },
                        5000: { coins: 3500 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Speed", PerLevel: 1, BaseCost: 25, Growth: 1.25, MaxLevel: 25 },
                        { Id: "Magnet", PerLevel: 2, BaseCost: 40, Growth: 1.3, MaxLevel: 25 },
                    ],
                },
                Codes: {
                    Items: [
                        { Code: "RELEASE", Coins: 150 },
                        { Code: "TYCOON", Coins: 250 },
                    ],
                },
                Achievements: {
                    Items: [
                        { Id: "first_coins", Title: "Getting Started", Counter: "coins", Target: 100, RewardCoins: 50 },
                        { Id: "first_rebirth", Title: "Reborn", Counter: "rebirth_count", Target: 1, RewardCoins: 250 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Rebirth: {
                    AutoRebirth: false,
                    Levels: [
                        { Coins: 2500, Multiplier: 2 },
                        { Coins: 25000, Multiplier: 4 },
                        { Coins: 250000, Multiplier: 8 },
                    ],
                    Reset: ["upgrade_Speed", "upgrade_Magnet"],
                },
                Crafting: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                Boosts: {},
                Mounts: {},
                Leaderboard: { Counter: "rebirth_count", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "rebirth_count", Label: "rebirths", Color: [255, 130, 220], Size: 20 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "rebirth_count", Source: "Progress", Counter: "rebirth_count" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [{ Capability: "Shop", Signal: "purchased", Sfx: "Pickup" }],
                },
            };
        },
    },
    obby: {
        description:
            "Checkpoint obstacle course + codes + pets + shop upgrades + leaderboard + daily rewards + HUD/UI.",
        defaultTheme: "cyber-neon",
        capabilities: [
            "Persistence",
            "Economy",
            "Progress",
            "Reward",
            "Obby",
            "Codes",
            "Pets",
            "Shop",
            "Worldgen",
            "Environment",
            "Feedback",
            "Hud",
            "Ui",
            "Monetization",
            "Analytics",
            "DailyRewards",
            "Leaderboard",
            "Audio",
            "Settings",
            "Achievements",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Cyber",
                    MapRadius: 100,
                    IslandCount: 0,
                    CentralRadius: 24,
                    CentralHeight: 4,
                },
                Environment: {
                    Preset: "Cyber",
                    DayLengthSeconds: 240,
                    Day: { Atmosphere: [110, 178, 236], Ambient: [108, 128, 160] },
                },
                Progress: { Milestones: [5, 15, 30, 50] },
                Reward: {
                    Table: {
                        5: { coins: 50 },
                        15: { coins: 150 },
                        30: { coins: 500 },
                        50: { coins: 1500 },
                    },
                },
                Shop: {
                    Offers: [{ Id: "Speed", PerLevel: 1, BaseCost: 30, Growth: 1.28, MaxLevel: 20 }],
                },
                Codes: {
                    Items: [
                        { Code: "RELEASE", Coins: 150 },
                        { Code: "OBBY", Coins: 200 },
                    ],
                },
                Achievements: {
                    Items: [
                        { Id: "runner", Title: "Course Runner", Counter: "coins", Target: 100, RewardCoins: 50 },
                        { Id: "champion", Title: "Obby Champion", Counter: "coins", Target: 1000, RewardCoins: 250 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "upgrade_Speed", Label: "speed", Color: [64, 240, 255], Size: 18 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "upgrade_Speed", Source: "Progress", Counter: "upgrade_Speed" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [{ Capability: "Shop", Signal: "purchased", Sfx: "Pickup" }],
                },
            };
        },
    },
    "pvp-arena": {
        description:
            "Cyber neon PvP arena with lobby ready-up, melee combat, abilities, over-shoulder camera, settings, achievements, and leaderboards.",
        defaultTheme: "cyber-neon",
        capabilities: [
            "Combat",
            "Lobby",
            "Abilities",
            "ActionCamera",
            "Settings",
            "Achievements",
            "Shop",
            "Codes",
            "Vfx",
            "AssetKit",
            "Worldgen",
            "Environment",
            "Feedback",
            "Hud",
            "Ui",
            "Persistence",
            "Economy",
            "Progress",
            "Reward",
            "Monetization",
            "Analytics",
            "DailyRewards",
            "Leaderboard",
            "Audio",
            "SeasonPass",
            "DayEvents",
            "VipChat",
            "PlaytimeRewards",
            "SpinWheel",
            "Matchmaking",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Cyber",
                    MapRadius: 90,
                    IslandCount: 0,
                    CentralRadius: 42,
                    CentralHeight: 4,
                },
                ActionCamera: {
                    Mode: "OverShoulder",
                    AllowSwitch: true,
                    ShowAimRing: false,
                },
                Combat: { PvpEnabled: true },
                Lobby: { MinPlayers: 2, CountdownSeconds: 5 },
                Environment: {
                    Preset: "Cyber",
                    DayLengthSeconds: 240,
                    Day: { Atmosphere: [110, 178, 236], Ambient: [108, 128, 160] },
                },
                Progress: { Milestones: [5, 25, 100, 500] },
                Reward: {
                    Table: {
                        5: { coins: 50 },
                        25: { coins: 200 },
                        100: { coins: 1000 },
                        500: { coins: 5000 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Damage", PerLevel: 1, BaseCost: 35, Growth: 1.3, MaxLevel: 20 },
                        { Id: "Speed", PerLevel: 1, BaseCost: 30, Growth: 1.28, MaxLevel: 20 },
                    ],
                },
                Codes: {
                    Items: [
                        { Code: "RELEASE", Coins: 150 },
                        { Code: "ARENA", Coins: 250 },
                    ],
                },
                Achievements: {
                    Items: [
                        { Id: "first_win", Title: "First Victory", Counter: "wins", Target: 1, RewardCoins: 100 },
                        { Id: "veteran", Title: "Arena Veteran", Counter: "coins", Target: 500, RewardCoins: 250 },
                    ],
                },
                SeasonPass: {},
                DayEvents: {},
                VipChat: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                Matchmaking: {},
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [{ Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 }],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [{ Id: "coins", Source: "Economy" }],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [{ Capability: "Shop", Signal: "purchased", Sfx: "Pickup" }],
                },
            };
        },
    },
    "tower-defense": {
        description:
            "Cyber neon tower defense with isometric camera, wave pathing, tower placement, playtime rewards, spin wheel, season pass, and leaderboards.",
        defaultTheme: "cyber-neon",
        capabilities: [
            "TowerDefense",
            "PlaytimeRewards",
            "SpinWheel",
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
            "Ui",
            "Persistence",
            "Economy",
            "Progress",
            "Reward",
            "Monetization",
            "Analytics",
            "DailyRewards",
            "Leaderboard",
            "Audio",
            "Settings",
            "Achievements",
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Cyber",
                    MapRadius: 95,
                    IslandCount: 0,
                    CentralRadius: 48,
                    CentralHeight: 4,
                },
                ActionCamera: {
                    Mode: "Isometric",
                    AllowSwitch: true,
                    ShowAimRing: false,
                },
                Environment: {
                    Preset: "Cyber",
                    DayLengthSeconds: 240,
                    Day: { Atmosphere: [110, 178, 236], Ambient: [108, 128, 160] },
                },
                TowerDefense: {},
                PlaytimeRewards: {},
                SpinWheel: {},
                SeasonPass: {},
                DayEvents: {},
                VipChat: {},
                Progress: { Milestones: [5, 25, 100, 500] },
                Reward: {
                    Table: {
                        5: { coins: 50 },
                        25: { coins: 200 },
                        100: { coins: 1000 },
                        500: { coins: 5000 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Damage", PerLevel: 1, BaseCost: 35, Growth: 1.3, MaxLevel: 20 },
                        { Id: "Speed", PerLevel: 1, BaseCost: 30, Growth: 1.28, MaxLevel: 20 },
                    ],
                },
                Codes: {
                    Items: [
                        { Code: "RELEASE", Coins: 150 },
                        { Code: "DEFENSE", Coins: 250 },
                    ],
                },
                Achievements: {
                    Items: [
                        { Id: "first_wave", Title: "Wave Defender", Counter: "waves_cleared", Target: 1, RewardCoins: 100 },
                        { Id: "veteran", Title: "Tower Master", Counter: "coins", Target: 500, RewardCoins: 250 },
                    ],
                },
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "waves_cleared", Label: "waves", Color: [64, 240, 255], Size: 20 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "waves_cleared", Source: "Progress", Counter: "waves_cleared" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [{ Capability: "Shop", Signal: "purchased", Sfx: "Pickup" }],
                },
            };
        },
    },
    "survival-horror": {
        description:
            "First-person dungeon survival horror with resource meter (stamina/battery), enemies, melee combat, abilities, boosts, and day events.",
        defaultTheme: "dark-dungeon",
        capabilities: [
            "ResourceMeter",
            "Enemies",
            "Combat",
            "Abilities",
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
            "Ui",
            "Persistence",
            "Economy",
            "Progress",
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
        ],
        defaultConfig({ name, title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 30 },
                Worldgen: {
                    Mode: "Bounded",
                    Style: "Dungeon",
                    MapRadius: 85,
                    IslandCount: 0,
                    CentralRadius: 42,
                    CentralHeight: 4,
                },
                ActionCamera: {
                    Mode: "FirstPersonBob",
                    AllowSwitch: true,
                    ShowAimRing: false,
                },
                Environment: {
                    Preset: "Dungeon",
                    DayLengthSeconds: 240,
                    Day: { Atmosphere: [152, 96, 138], Ambient: [110, 88, 120] },
                },
                ResourceMeter: {},
                Enemies: {
                    BaseCount: 3,
                    CountPerWave: 2,
                    BaseHp: 40,
                    HpGrowth: 1.25,
                    BaseSpeed: 10,
                    SpeedPerWave: 0.4,
                    RewardCoins: 15,
                    ContactDamage: 18,
                    WaveDelaySeconds: 3,
                    SpawnRadius: 22,
                },
                Combat: { PvpEnabled: false },
                Boosts: {},
                Progress: { Milestones: [5, 25, 100, 500] },
                Reward: {
                    Table: {
                        5: { coins: 50 },
                        25: { coins: 200 },
                        100: { coins: 1000 },
                        500: { coins: 5000 },
                    },
                },
                Shop: {
                    Offers: [
                        { Id: "Damage", PerLevel: 1, BaseCost: 35, Growth: 1.3, MaxLevel: 20 },
                        { Id: "Speed", PerLevel: 1, BaseCost: 30, Growth: 1.28, MaxLevel: 20 },
                    ],
                },
                Codes: {
                    Items: [
                        { Code: "RELEASE", Coins: 150 },
                        { Code: "SURVIVE", Coins: 250 },
                    ],
                },
                Achievements: {
                    Items: [
                        { Id: "first_blood", Title: "First Blood", Counter: "enemies_killed", Target: 1, RewardCoins: 50 },
                        { Id: "survivor", Title: "Night Survivor", Counter: "coins", Target: 500, RewardCoins: 250 },
                    ],
                },
                PlaytimeRewards: {},
                DayEvents: {},
                VipChat: {},
                Monetization: { Passes: [], Products: [] },
                Leaderboard: { Counter: "coins", PublishSeconds: 30, TopCount: 10 },
                Feedback: {
                    Title: title,
                    Rows: [
                        { Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 },
                        { Id: "enemies_killed", Label: "kills", Color: [255, 110, 72], Size: 18 },
                    ],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: {
                    Stats: [
                        { Id: "coins", Source: "Economy" },
                        { Id: "enemies_killed", Source: "Progress", Counter: "enemies_killed" },
                    ],
                },
                Analytics: {
                    Name: name,
                    Funnel: ["join", "first_pickup", "shop"],
                    Steps: { Join: "join", FirstCollectable: "first_pickup", Shop: "shop" },
                },
                DailyRewards: { Cycle: [50, 100, 250, 500, 1000], AutoClaim: false },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {
                    Ambient: { SoundId: "rbxassetid://137658646948907", Volume: 0.25 },
                    Sfx: {
                        Hit: { SoundId: "rbxassetid://9113161406", Volume: 0.5 },
                        Pickup: { SoundId: "rbxassetid://93529351909119", Volume: 0.45 },
                    },
                    Hooks: [
                        { Capability: "Enemies", Signal: "killed", Sfx: "Hit" },
                        { Capability: "Shop", Signal: "purchased", Sfx: "Pickup" },
                    ],
                },
            };
        },
    },
    minimal: {
        description: "Minimal playable base: Persistence, Economy, Worldgen, Environment, Feedback, Hud, Ui.",
        capabilities: ["Persistence", "Economy", "Worldgen", "Environment", "Feedback", "Hud", "Ui"],
        defaultConfig({ title, accent, helpLines }) {
            return {
                Persistence: { AutosaveSeconds: 45 },
                Worldgen: { Mode: "Bounded", MapRadius: 60, IslandCount: 2, CentralRadius: 24 },
                Environment: { DayLengthSeconds: 240 },
                Feedback: {
                    Title: title,
                    Rows: [{ Id: "coins", Label: "coins", Color: [255, 214, 92], Size: 22 }],
                    Toasts: { Capacity: 4, Ttl: 3 },
                },
                Hud: { Stats: [{ Id: "coins", Source: "Economy" }] },
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
            };
        },
    },
};

export function listPresets() {
    return Object.entries(PRESETS).map(([id, preset]) => ({
        id,
        description: preset.description,
        capabilities: preset.capabilities,
    }));
}

export function listThemes() {
    return Object.entries(THEMES).map(([id, theme]) => ({
        id,
        description: theme.description,
        ui: theme.ui,
        day: theme.day,
    }));
}
