
export const gamesTools = [
    {
        name: "list_games",
        description: "List all existing games in src/games/ with their declared capabilities and Rojo/publish status.",
        inputSchema: { type: "object", properties: {}, additionalProperties: false },
    },
    {
        name: "inspect_game",
        description:
            "Inspect an existing game's Game.lua manifest, declared capabilities, realms, and Rojo/publish configuration.",
        inputSchema: {
            type: "object",
            properties: {
                game: { type: "string", description: "Game PascalCase Name or kebab-case slug (e.g. OrbRush or orb-rush)." },
            },
            required: ["game"],
            additionalProperties: false,
        },
    },
    {
        name: "scaffold_capability",
        description:
            "Create a new modular, plug-and-play capability (descriptor + optional pure logic module + headless Luau test + server/client stubs) without touching existing games.",
        inputSchema: {
            type: "object",
            properties: {
                id: { type: "string", description: "PascalCase capability Id (e.g. Combat, Waves, AutoAttack)." },
                description: { type: "string", description: "Short summary of what this capability provides." },
                depends: {
                    type: "array",
                    items: { type: "string" },
                    description: "Declared capability dependencies (e.g. [\"Persistence\", \"Economy\"]).",
                },
                priority: { type: "integer", description: "Boot priority (lower boots earlier, default 0)." },
                realms: {
                    type: "array",
                    items: { type: "string", enum: ["shared", "server", "client"] },
                    description: "Realms to generate (default [\"shared\", \"server\"]).",
                },
                pureModule: {
                    type: "string",
                    description: "Optional PascalCase pure Luau module + headless spec (e.g. \"Waves\").",
                },
                overwrite: { type: "boolean", description: "Replace if capability already exists (default false)." },
            },
            required: ["id"],
            additionalProperties: false,
        },
    },
];
