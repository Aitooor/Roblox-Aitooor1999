// Curated catalog of CC0 external asset kits (3D models, PBR textures, and UI icons)
// ready for Roblox Studio import via AssetKit.

import { EXTERNAL_KITS_PART1 } from "./external-kits-part1.mjs";
import { EXTERNAL_KITS_PART2 } from "./external-kits-part2.mjs";

export const EXTERNAL_KIT_CATEGORIES = ["environment", "characters", "props", "ui", "textures"];
export const EXTERNAL_KITS = [...EXTERNAL_KITS_PART1, ...EXTERNAL_KITS_PART2];

export function listExternalKits(filter) {
    if (!filter) {
        return EXTERNAL_KITS;
    }

    if (typeof filter === "string") {
        const q = filter.trim().toLowerCase();
        if (!q) {
            return EXTERNAL_KITS;
        }
        return EXTERNAL_KITS.filter(
            (kit) =>
                kit.category.toLowerCase() === q ||
                kit.id.toLowerCase().includes(q) ||
                kit.name.toLowerCase().includes(q) ||
                kit.creator.toLowerCase().includes(q) ||
                kit.description.toLowerCase().includes(q) ||
                kit.formats.some((fmt) => fmt.toLowerCase() === q)
        );
    }

    const category = typeof filter.category === "string" ? filter.category.trim().toLowerCase() : "";
    const format = typeof filter.format === "string" ? filter.format.trim().toLowerCase() : "";
    const creator = typeof filter.creator === "string" ? filter.creator.trim().toLowerCase() : "";
    const query = typeof filter.query === "string" ? filter.query.trim().toLowerCase() : "";

    return EXTERNAL_KITS.filter((kit) => {
        if (category && kit.category.toLowerCase() !== category) {
            return false;
        }
        if (format && !kit.formats.some((fmt) => fmt.toLowerCase() === format)) {
            return false;
        }
        if (creator && !kit.creator.toLowerCase().includes(creator)) {
            return false;
        }
        if (query) {
            const haystack = `${kit.id} ${kit.name} ${kit.creator} ${kit.category} ${kit.description}`.toLowerCase();
            if (!haystack.includes(query)) {
                return false;
            }
        }
        return true;
    });
}
