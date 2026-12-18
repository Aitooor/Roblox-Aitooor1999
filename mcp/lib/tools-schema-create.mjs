import { CAMERA_MODES } from "./generator.mjs";
export const createTools = [
    {
        name: "create_game",
        description:
            "Create a complete game from a preset and/or capability list. Automatically resolves transitive dependencies and generates Game.lua, hosts, Rojo project, and publish config.",
        inputSchema: {
            type: "object",
            properties: {
                name: { type: "string", description: "PascalCase game name (e.g. ArcherSurvivors)." },
                preset: {
                    type: "string",
                    enum: [
                        "simulator",
                        "endless-collectathon",
                        "timed-rounds",
                        "roguelike-arena",
                        "tycoon",
                        "obby",
                        "pvp-arena",
                        "tower-defense",
                        "survival-horror",
                        "party-minigames",
                        "sandbox-rp",
                        "minimal",
                    ],
                    description: "Base blueprint (default \"simulator\").",
                },
                theme: {
                    type: "string",
                    enum: ["dark-dungeon", "candy-pop", "cyber-neon", "sunset-adventure"],
                    description: "Optional visual theme overriding abstract UI/Environment colors and corners.",
                },
                cameraMode: {
                    type: "string",
                    enum: CAMERA_MODES,
                    description: "Optional ActionCamera mode; sets Config.ActionCamera.Mode and ensures ActionCamera is included.",
                },
                capabilities: {
                    type: "array",
                    items: { type: "string" },
                    description: "Optional capability list overriding the preset; transitive Depends are added automatically.",
                },
                title: { type: "string", description: "Human-readable game title." },
                description: { type: "string", description: "Storefront description." },
                accent: {
                    type: "array",
                    items: { type: "integer" },
                    description: "RGB accent color [r, g, b] for the UI shell.",
                },
                helpLines: {
                    type: "array",
                    items: { type: "string" },
                    description: "Short HOW TO PLAY lines.",
                },
                config: {
                    type: "object",
                    description: "Deep-merged overrides for Config sections (Worldgen, Shop, Rebirth, etc.).",
                },
                placeId: { type: "integer", description: "Optional Roblox Place ID (default 0)." },
                overwrite: { type: "boolean", description: "Overwrite existing game files (default false)." },
            },
            required: ["name"],
            additionalProperties: false,
        },
    },
];
