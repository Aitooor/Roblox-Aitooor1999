
export const infoTools = [
    {
        name: "list_capabilities",
        description:
            "List all plug-and-play capabilities in the Roblox GameFramework with their dependencies, priority, realms, and pure submodules.",
        inputSchema: { type: "object", properties: {}, additionalProperties: false },
    },
    {
        name: "get_capability_details",
        description:
            "Inspect a single capability's descriptor, realms, and pure shared module sources so you know its exact config keys and API.",
        inputSchema: {
            type: "object",
            properties: {
                id: { type: "string", description: "Capability Id in PascalCase (e.g. Economy, Shop, Rebirth)." },
            },
            required: ["id"],
            additionalProperties: false,
        },
    },
    {
        name: "list_presets",
        description:
            "List ready-to-use game blueprints (simulator, endless-collectathon, timed-rounds, roguelike-arena, tycoon, obby, pvp-arena, tower-defense, survival-horror, party-minigames, sandbox-rp, minimal).",
        inputSchema: { type: "object", properties: {}, additionalProperties: false },
    },
    {
        name: "recommend_blueprint",
        description:
            "Recommend the best matching preset, theme, cameraMode, and capability additions for a 1-line game idea.",
        inputSchema: {
            type: "object",
            properties: {
                idea: { type: "string", description: "Short game idea or reference title (e.g. 'horror survival dungeon')." },
            },
            required: ["idea"],
            additionalProperties: false,
        },
    },
    {
        name: "list_themes",
        description:
            "List available visual themes (dark-dungeon, candy-pop, cyber-neon, sunset-adventure) with UI palette, Font, Style, Corner, and Environment lighting.",
        inputSchema: { type: "object", properties: {}, additionalProperties: false },
    },
];
