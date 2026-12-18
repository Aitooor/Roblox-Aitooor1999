export const RESOURCES = [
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

export const PROMPTS = [
    {
        name: "build_game_from_idea",
        description: "Autonomous workflow to turn a 1-line game idea (e.g. 'Archero 2') into a verified game using existing capabilities + new plug-and-play ones.",
        arguments: [
            { name: "idea", description: "Game idea or reference title (e.g. 'Archero 2').", required: true },
        ],
    },
];

export function buildGamePromptText(idea) {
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