// Ready-to-use, Charts-oriented game blueprints so any AI can scaffold a full,
// balanced game in one call and only customize theme, numbers, and new mechanics.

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
                Ui: { Accent: accent },
                Help: { Title: "HOW TO PLAY", Lines: helpLines },
                Audio: {},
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
                Audio: {},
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
                Audio: {},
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
