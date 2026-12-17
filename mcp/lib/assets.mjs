// Curated catalog of verified free Roblox Creator Store audio and 3D model IDs for zero-placeholder games.

export const ASSET_CATEGORIES = ["ambient", "combat", "ui", "collect"];
export const MODEL_CATEGORIES = ["dungeon", "nature", "cyber", "pets"];

export const AUDIO_ASSETS = [
    {
        id: "ambient-loop",
        type: "audio",
        soundId: "rbxassetid://137658646948907",
        category: "ambient",
        genre: "adventure",
        name: "Ambient Loop",
        defaultVolume: 0.25,
        description: "Verified free Creator Store ambient background loop.",
    },
    {
        id: "ambient-dungeon",
        type: "audio",
        soundId: "rbxassetid://83107417896713",
        category: "ambient",
        genre: "dungeon",
        name: "Dungeon Ambience",
        defaultVolume: 0.3,
        description: "Verified free Creator Store atmospheric dungeon and arena loop.",
    },
    {
        id: "combat-hit",
        type: "audio",
        soundId: "rbxassetid://9113161406",
        category: "combat",
        genre: "action",
        name: "Impact Hit",
        defaultVolume: 0.5,
        description: "Verified free Creator Store combat hit and enemy defeated SFX.",
    },
    {
        id: "combat-blast",
        type: "audio",
        soundId: "rbxassetid://119370493144159",
        category: "combat",
        genre: "action",
        name: "Action Shot",
        defaultVolume: 0.45,
        description: "Verified free Creator Store ranged attack and impact SFX.",
    },
    {
        id: "collect-pickup",
        type: "audio",
        soundId: "rbxassetid://93529351909119",
        category: "collect",
        genre: "arcade",
        name: "Coin Pickup",
        defaultVolume: 0.45,
        description: "Verified free Creator Store coin and orb pickup chime.",
    },
    {
        id: "collect-reward",
        type: "audio",
        soundId: "rbxassetid://86604842687155",
        category: "collect",
        genre: "arcade",
        name: "Reward Fanfare",
        defaultVolume: 0.5,
        description: "Verified free Creator Store milestone and quest reward chime.",
    },
    {
        id: "ui-click",
        type: "audio",
        soundId: "rbxassetid://2415965014",
        category: "ui",
        genre: "ui",
        name: "UI Click",
        defaultVolume: 0.4,
        description: "Verified free Creator Store UI button click and purchase SFX.",
    },
];

export const MODEL_ASSETS = [
    {
        id: "8074049556",
        assetId: 8074049556,
        rbxassetid: "rbxassetid://8074049556",
        type: "model",
        category: "dungeon",
        genre: "dungeon",
        name: "Torch",
        creator: "YeahIChangedMyName",
        description: "Verified free Creator Store 3D model: Torch by YeahIChangedMyName.",
    },
    {
        id: "666737805",
        assetId: 666737805,
        rbxassetid: "rbxassetid://666737805",
        type: "model",
        category: "dungeon",
        genre: "dungeon",
        name: "Tiki Torch",
        creator: "Kristuminati",
        description: "Verified free Creator Store 3D model: Tiki Torch by Kristuminati.",
    },
    {
        id: "13455620376",
        assetId: 13455620376,
        rbxassetid: "rbxassetid://13455620376",
        type: "model",
        category: "dungeon",
        genre: "dungeon",
        name: "Realm Archer Tower",
        creator: "LOVEPUGS12345678910a",
        description: "Verified free Creator Store 3D model: Realm Archer Tower by LOVEPUGS12345678910a.",
    },
    {
        id: "74092040814822",
        assetId: 74092040814822,
        rbxassetid: "rbxassetid://74092040814822",
        type: "model",
        category: "nature",
        genre: "nature",
        name: "Low Poly Nature Pack",
        creator: "K3LLo29",
        description: "Verified free Creator Store 3D model: Low Poly Nature Pack by K3LLo29.",
    },
    {
        id: "84668467276129",
        assetId: 84668467276129,
        rbxassetid: "rbxassetid://84668467276129",
        type: "model",
        category: "nature",
        genre: "nature",
        name: "Low Poly Pine Tree",
        creator: "Falar1401",
        description: "Verified free Creator Store 3D model: Low Poly Pine Tree by Falar1401.",
    },
    {
        id: "98888830458193",
        assetId: 98888830458193,
        rbxassetid: "rbxassetid://98888830458193",
        type: "model",
        category: "cyber",
        genre: "cyber",
        name: "Sci Fi Teleporter Portal",
        creator: "xxasdz_devroblox",
        description: "Verified free Creator Store 3D model: Sci Fi Teleporter Portal by xxasdz_devroblox.",
    },
    {
        id: "15177875883",
        assetId: 15177875883,
        rbxassetid: "rbxassetid://15177875883",
        type: "model",
        category: "cyber",
        genre: "cyber",
        name: "Portal",
        creator: "GFSGomes",
        description: "Verified free Creator Store 3D model: Portal by GFSGomes.",
    },
    {
        id: "74559523986890",
        assetId: 74559523986890,
        rbxassetid: "rbxassetid://74559523986890",
        type: "model",
        category: "pets",
        genre: "pets",
        name: "Cute Pet Companion",
        creator: "LukeEagleLucky8520",
        description: "Verified free Creator Store 3D model: Cute Pet Companion by LukeEagleLucky8520.",
    },
    {
        id: "102897928423678",
        assetId: 102897928423678,
        rbxassetid: "rbxassetid://102897928423678",
        type: "model",
        category: "pets",
        genre: "pets",
        name: "Dachshund Pet Companion",
        creator: "IcelQMechaM1687",
        description: "Verified free Creator Store 3D model: Dachshund Pet Companion by IcelQMechaM1687.",
    },
];

const ALL_ASSETS = [...AUDIO_ASSETS, ...MODEL_ASSETS];

export function listAssets(filter) {
    if (!filter) {
        return ALL_ASSETS;
    }

    if (typeof filter === "string") {
        const q = filter.trim().toLowerCase();
        if (!q) {
            return ALL_ASSETS;
        }
        return ALL_ASSETS.filter(
            (a) =>
                (a.type ?? "").toLowerCase() === q ||
                a.category.toLowerCase() === q ||
                a.genre.toLowerCase() === q ||
                a.id.toLowerCase().includes(q) ||
                a.name.toLowerCase().includes(q) ||
                (a.creator ?? "").toLowerCase().includes(q) ||
                a.description.toLowerCase().includes(q)
        );
    }

    const type = typeof filter.type === "string" ? filter.type.trim().toLowerCase() : "";
    const category = typeof filter.category === "string" ? filter.category.trim().toLowerCase() : "";
    const genre = typeof filter.genre === "string" ? filter.genre.trim().toLowerCase() : "";
    const query = typeof filter.query === "string" ? filter.query.trim().toLowerCase() : "";

    return ALL_ASSETS.filter((a) => {
        if (type && (a.type ?? "").toLowerCase() !== type) {
            return false;
        }
        if (category && a.category.toLowerCase() !== category) {
            return false;
        }
        if (genre && a.genre.toLowerCase() !== genre) {
            return false;
        }
        if (query) {
            const haystack = `${a.id} ${a.name} ${a.type ?? ""} ${a.category} ${a.genre} ${a.creator ?? ""} ${a.description}`.toLowerCase();
            if (!haystack.includes(query)) {
                return false;
            }
        }
        return true;
    });
}
