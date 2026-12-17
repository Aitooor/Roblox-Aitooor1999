#!/usr/bin/env node
// Zero-dependency MCP server (JSON-RPC 2.0 over stdio) for the Roblox GameFramework.
// Gives any AI client deterministic tools to inspect capabilities, scaffold new
// plug-and-play capabilities, compose games, verify the gate, and ship places.

import { readFileSync } from "node:fs";
import path from "node:path";
import { createInterface } from "node:readline";
import { fileURLToPath } from "node:url";
import { ASSET_CATEGORIES, MODEL_CATEGORIES, listAssets } from "./lib/assets.mjs";
import { EXTERNAL_KIT_CATEGORIES, listExternalKits } from "./lib/external-kits.mjs";
import { CAMERA_MODES, createGame, inspectGame, refreshProject, scaffoldCapability } from "./lib/generator.mjs";
import { listPresets, listThemes } from "./lib/presets.mjs";
import { recommendBlueprint } from "./lib/recommender.mjs";
import { getCapabilityDetails, listCapabilities, listGames } from "./lib/registry.mjs";
import { shipGame, verifyProject } from "./lib/runner.mjs";

const DEFAULT_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

const TOOLS = [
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

const RESOURCES = [
    {
        uri: "roblox://guide/how-to-create-a-game",
        name: "How to Create a Game",
        description: "Step-by-step recipe for composing games from framework capabilities.",
        mimeType: "text/markdown",
        filePath: "docs/guides/how-to-create-a-game.md",
    },
    {
        uri: "roblox://guide/modules",
        name: "Framework Modules Index",
        description: "One-line index of core, platform, and capability modules.",
        mimeType: "text/markdown",
        filePath: "MODULES.md",
    },
];

const PROMPTS = [
    {
        name: "build_game_from_idea",
        description: "Autonomous workflow to turn a 1-line game idea (e.g. 'Archero 2') into a verified game using existing capabilities + new plug-and-play ones.",
        arguments: [
            { name: "idea", description: "Game idea or reference title (e.g. 'Archero 2').", required: true },
        ],
    },
];

function buildGamePromptText(idea) {
    return [
        `Build a complete, playable Roblox game inspired by "${idea}" using the plug-and-play GameFramework.`,
        "",
        "Follow these steps strictly:",
        "1. Call `list_capabilities`, `list_presets`, `list_themes`, and `list_assets` to see everything already implemented (including verified free Creator Store audio IDs).",
        "2. Reuse every existing capability that fits (Persistence, Economy, Progress, Reward, Enemies, AutoAttack, ActionCamera, SkillDraft, RunLoop, Quests, Pets, Zones, Shop, Monetization, Analytics, DailyRewards, Leaderboard, Audio, Hud, Ui, Feedback, Environment, Worldgen, Timers, Rebirth).",
        "3. Only for core mechanics not covered yet, call `scaffold_capability` to create clean, server-authoritative, reusable capabilities with pure logic + headless Luau tests. Never modify or break existing games.",
        "4. Call `create_game` (with a matching `preset`, `theme`, and verified `list_assets` audio IDs) or `inspect_game` + `refresh_project` after manifest edits.",
        "5. Call `verify_project` and ensure every stage passes (`ok: true`) with zero regressions on existing games.",
        "6. If Roblox Studio MCP (`Roblox_Studio`) is connected, run a live playtest (`start_stop_play`), inspect logs (`get_console_output`), and verify visuals (`screen_capture`).",
        "7. Call `ship_game` with `dryRun: true` to validate the publish config and generate storefront art.",
    ].join("\n");
}

function jsonContent(data) {
    return { content: [{ type: "text", text: JSON.stringify(data, null, 2) }] };
}

function executeTool(name, args, repoRoot) {
    switch (name) {
        case "list_capabilities":
            return jsonContent({ capabilities: listCapabilities(repoRoot) });
        case "get_capability_details":
            return jsonContent(getCapabilityDetails(repoRoot, args?.id));
        case "list_presets":
            return jsonContent({ presets: listPresets() });
        case "recommend_blueprint":
            return jsonContent(recommendBlueprint(args?.idea));
        case "list_themes":
            return jsonContent({ themes: listThemes() });
        case "list_assets":
            return jsonContent({
                assets: listAssets(args),
                categories: ASSET_CATEGORIES,
                modelCategories: MODEL_CATEGORIES,
            });
        case "list_external_kits":
            return jsonContent({
                kits: listExternalKits(args),
                categories: EXTERNAL_KIT_CATEGORIES,
            });
        case "list_games":
            return jsonContent({ games: listGames(repoRoot) });
        case "inspect_game":
            return jsonContent(inspectGame(repoRoot, args?.game));
        case "scaffold_capability":
            return jsonContent(scaffoldCapability(repoRoot, args));
        case "create_game":
            return jsonContent(createGame(repoRoot, args));
        case "refresh_project":
            return jsonContent(refreshProject(repoRoot, args?.game));
        case "verify_project": {
            const res = verifyProject(repoRoot);
            return { ...jsonContent(res), isError: !res.ok };
        }
        case "ship_game": {
            const res = shipGame(repoRoot, args ?? {});
            return { ...jsonContent(res), isError: !res.ok };
        }
        default:
            throw new Error(`Unknown tool '${name}'`);
    }
}

export function handleRequest(msg, repoRoot = DEFAULT_ROOT) {
    if (!msg || typeof msg !== "object") {
        return { jsonrpc: "2.0", id: null, error: { code: -32600, message: "Invalid Request" } };
    }
    const { id, method, params } = msg;

    // Notifications require no response.
    if (id === undefined || id === null) {
        return null;
    }

    try {
        switch (method) {
            case "initialize":
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        protocolVersion: params?.protocolVersion ?? "2024-11-05",
                        capabilities: { tools: {}, resources: {}, prompts: {} },
                        serverInfo: { name: "roblox-gamefactory", version: "1.0.0" },
                    },
                };
            case "ping":
                return { jsonrpc: "2.0", id, result: {} };
            case "tools/list":
                return { jsonrpc: "2.0", id, result: { tools: TOOLS } };
            case "tools/call": {
                try {
                    return {
                        jsonrpc: "2.0",
                        id,
                        result: executeTool(params?.name, params?.arguments ?? {}, repoRoot),
                    };
                } catch (err) {
                    return {
                        jsonrpc: "2.0",
                        id,
                        result: {
                            content: [{ type: "text", text: err instanceof Error ? err.message : String(err) }],
                            isError: true,
                        },
                    };
                }
            }
            case "resources/list":
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        resources: RESOURCES.map(({ uri, name, description, mimeType }) => ({
                            uri,
                            name,
                            description,
                            mimeType,
                        })),
                    },
                };
            case "resources/read": {
                const res = RESOURCES.find((r) => r.uri === params?.uri);
                if (!res) {
                    return { jsonrpc: "2.0", id, error: { code: -32002, message: `Resource not found: ${params?.uri}` } };
                }
                const text = readFileSync(path.join(repoRoot, res.filePath), "utf8");
                return {
                    jsonrpc: "2.0",
                    id,
                    result: { contents: [{ uri: res.uri, mimeType: res.mimeType, text }] },
                };
            }
            case "prompts/list":
                return { jsonrpc: "2.0", id, result: { prompts: PROMPTS } };
            case "prompts/get": {
                if (params?.name !== "build_game_from_idea") {
                    return { jsonrpc: "2.0", id, error: { code: -32602, message: `Unknown prompt: ${params?.name}` } };
                }
                const idea = params?.arguments?.idea ?? "Original Game";
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        description: PROMPTS[0].description,
                        messages: [{ role: "user", content: { type: "text", text: buildGamePromptText(idea) } }],
                    },
                };
            }
            default:
                return { jsonrpc: "2.0", id, error: { code: -32601, message: `Method not found: ${method}` } };
        }
    } catch (err) {
        return {
            jsonrpc: "2.0",
            id,
            error: { code: -32603, message: err instanceof Error ? err.message : String(err) },
        };
    }
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isMain) {
    const rl = createInterface({ input: process.stdin, crlfDelay: Infinity });
    rl.on("line", (line) => {
        const trimmed = line.trim();
        if (!trimmed) {
            return;
        }
        let msg;
        try {
            msg = JSON.parse(trimmed);
        } catch {
            process.stdout.write(
                `${JSON.stringify({ jsonrpc: "2.0", id: null, error: { code: -32700, message: "Parse error" } })}\n`
            );
            return;
        }
        const reply = handleRequest(msg);
        if (reply !== null) {
            process.stdout.write(`${JSON.stringify(reply)}\n`);
        }
    });
}
