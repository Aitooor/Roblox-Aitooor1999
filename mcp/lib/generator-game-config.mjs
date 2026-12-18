// Game config assembly: camera modes, theme and preset merging.

import { THEMES } from "./presets.mjs";
import { deepMerge } from "./generator-util.mjs";

export const CAMERA_MODES = [
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
];

export function buildConfig(params, preset, name, title) {
    const accent = Array.isArray(params?.accent) && params.accent.length === 3 ? params.accent : [100, 210, 255];
    const helpLines = Array.isArray(params?.helpLines) && params.helpLines.length > 0
        ? params.helpLines
        : [
            "Explore the arena and collect pickups to earn coins.",
            "Spend coins in the shop to upgrade your stats.",
            "Climb the leaderboard and unlock milestones.",
        ];

    const baseConfig = preset.defaultConfig({ name, title, accent, helpLines });
    const themeId = params?.theme ?? preset.defaultTheme;
    if (themeId) {
        const theme = THEMES[themeId];
        if (!theme) {
            throw new Error(`Unknown theme '${themeId}'. Available: ${Object.keys(THEMES).join(", ")}`);
        }
        baseConfig.Ui = { ...(baseConfig.Ui ?? {}), ...theme.ui };
        if (params?.accent) {
            baseConfig.Ui.Accent = params.accent;
        }
        if (baseConfig.Environment) {
            baseConfig.Environment.Day = { ...theme.day };
        }
    }
    return params?.config ? deepMerge(baseConfig, params.config) : baseConfig;
}
