// Curated catalog of verified free Roblox Creator Store audio IDs for zero-placeholder games.

export const ASSET_CATEGORIES = ["ambient", "combat", "ui", "collect"];

export const AUDIO_ASSETS = [
    {
        id: "ambient-loop",
        soundId: "rbxassetid://137658646948907",
        category: "ambient",
        genre: "adventure",
        name: "Ambient Loop",
        defaultVolume: 0.25,
        description: "Verified free Creator Store ambient background loop.",
    },
    {
        id: "ambient-dungeon",
        soundId: "rbxassetid://83107417896713",
        category: "ambient",
        genre: "dungeon",
        name: "Dungeon Ambience",
        defaultVolume: 0.3,
        description: "Verified free Creator Store atmospheric dungeon and arena loop.",
    },
    {
        id: "combat-hit",
        soundId: "rbxassetid://9113161406",
        category: "combat",
        genre: "action",
        name: "Impact Hit",
        defaultVolume: 0.5,
        description: "Verified free Creator Store combat hit and enemy defeated SFX.",
    },
    {
        id: "combat-blast",
        soundId: "rbxassetid://119370493144159",
        category: "combat",
        genre: "action",
        name: "Action Shot",
        defaultVolume: 0.45,
        description: "Verified free Creator Store ranged attack and impact SFX.",
    },
    {
        id: "collect-pickup",
        soundId: "rbxassetid://93529351909119",
        category: "collect",
        genre: "arcade",
        name: "Coin Pickup",
        defaultVolume: 0.45,
        description: "Verified free Creator Store coin and orb pickup chime.",
    },
    {
        id: "collect-reward",
        soundId: "rbxassetid://86604842687155",
        category: "collect",
        genre: "arcade",
        name: "Reward Fanfare",
        defaultVolume: 0.5,
        description: "Verified free Creator Store milestone and quest reward chime.",
    },
    {
        id: "ui-click",
        soundId: "rbxassetid://2415965014",
        category: "ui",
        genre: "ui",
        name: "UI Click",
        defaultVolume: 0.4,
        description: "Verified free Creator Store UI button click and purchase SFX.",
    },
];

export function listAssets(filter) {
    if (!filter) {
        return AUDIO_ASSETS;
    }

    if (typeof filter === "string") {
        const q = filter.trim().toLowerCase();
        if (!q) {
            return AUDIO_ASSETS;
        }
        return AUDIO_ASSETS.filter(
            (a) =>
                a.category.toLowerCase() === q ||
                a.genre.toLowerCase() === q ||
                a.id.toLowerCase().includes(q) ||
                a.name.toLowerCase().includes(q) ||
                a.description.toLowerCase().includes(q)
        );
    }

    const category = typeof filter.category === "string" ? filter.category.trim().toLowerCase() : "";
    const genre = typeof filter.genre === "string" ? filter.genre.trim().toLowerCase() : "";
    const query = typeof filter.query === "string" ? filter.query.trim().toLowerCase() : "";

    return AUDIO_ASSETS.filter((a) => {
        if (category && a.category.toLowerCase() !== category) {
            return false;
        }
        if (genre && a.genre.toLowerCase() !== genre) {
            return false;
        }
        if (query) {
            const haystack = `${a.id} ${a.name} ${a.category} ${a.genre} ${a.description}`.toLowerCase();
            if (!haystack.includes(query)) {
                return false;
            }
        }
        return true;
    });
}
