
export const assetsTools = [
    {
        name: "list_assets",
        description:
            "List curated, verified free Roblox Creator Store audio and 3D model IDs grouped by category with optional filtering by type, category, genre, or query.",
        inputSchema: {
            type: "object",
            properties: {
                type: {
                    type: "string",
                    enum: ["audio", "model"],
                    description: "Optional asset type filter ('audio' or 'model').",
                },
                category: {
                    type: "string",
                    enum: ["ambient", "combat", "ui", "collect", "dungeon", "nature", "cyber", "pets"],
                    description: "Optional category filter.",
                },
                genre: {
                    type: "string",
                    description: "Optional genre filter (e.g. adventure, dungeon, action, arcade, ui, nature, cyber, pets).",
                },
                query: {
                    type: "string",
                    description: "Optional keyword filter matching id, name, type, category, genre, creator, or description.",
                },
            },
            additionalProperties: false,
        },
    },
    {
        name: "list_external_kits",
        description:
            "List curated CC0 external asset kits (3D models, PBR textures, and UI icons) ready for Roblox Studio import via AssetKit.",
        inputSchema: {
            type: "object",
            properties: {
                category: {
                    type: "string",
                    enum: ["environment", "characters", "props", "ui", "textures"],
                    description: "Optional category filter.",
                },
                format: {
                    type: "string",
                    description: "Optional file format filter (e.g. fbx, glb, obj, png, svg).",
                },
                creator: {
                    type: "string",
                    description: "Optional creator filter (e.g. Kenney, KayKit, Quaternius, Poly Haven).",
                },
                query: {
                    type: "string",
                    description: "Optional keyword filter matching id, name, creator, category, or description.",
                },
            },
            additionalProperties: false,
        },
    },
];
