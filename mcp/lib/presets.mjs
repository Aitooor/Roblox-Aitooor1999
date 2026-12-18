// Ready-to-use, Charts-oriented game blueprints so any AI can scaffold a full,
// balanced game in one call and only customize theme, numbers, and new mechanics.

import { THEMES } from "./themes.mjs";
import { PRESETS_CASUAL } from "./presets-casual.mjs";
import { PRESETS_PROGRESSION } from "./presets-progression.mjs";
import { PRESETS_COMPETITIVE } from "./presets-competitive.mjs";
import { PRESETS_SOCIAL } from "./presets-social.mjs";

export { THEMES };

export const PRESETS = {
    ...PRESETS_CASUAL,
    ...PRESETS_PROGRESSION,
    ...PRESETS_COMPETITIVE,
    ...PRESETS_SOCIAL,
};

export function listPresets() {
    return Object.entries(PRESETS).map(([id, preset]) => ({
        id,
        description: preset.description,
        capabilities: preset.capabilities,
    }));
}

export function listThemes() {
    return Object.entries(THEMES).map(([id, theme]) => ({
        id,
        description: theme.description,
        ui: theme.ui,
        day: theme.day,
    }));
}
