
export const opsTools = [
    {
        name: "refresh_project",
        description: "Regenerate projects/<slug>.project.json from the game's src/games/<slug>/shared/Game.lua manifest.",
        inputSchema: {
            type: "object",
            properties: {
                game: { type: "string", description: "Game PascalCase Name or kebab-case slug." },
            },
            required: ["game"],
            additionalProperties: false,
        },
    },
    {
        name: "verify_project",
        description: "Run ./scripts/verify.sh (StyLua, Selene, Rojo build, luau-analyze, Luau/Shell/Node specs) and return structured results.",
        inputSchema: { type: "object", properties: {}, additionalProperties: false },
    },
    {
        name: "ship_game",
        description: "Build, publish version, push storefront metadata, and generate icon/thumbnail PNGs (dryRun: true by default).",
        inputSchema: {
            type: "object",
            properties: {
                slug: { type: "string", description: "Game kebab-case slug (e.g. orb-rush)." },
                dryRun: { type: "boolean", description: "Preview without touching Roblox Open Cloud (default true)." },
            },
            required: ["slug"],
            additionalProperties: false,
        },
    },
];
