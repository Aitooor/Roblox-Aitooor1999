// Curated catalog of verified free Roblox Creator Store audio and 3D model IDs for zero-placeholder games.

import { AUDIO_ASSETS } from "./assets-audio.mjs";
import { MODEL_ASSETS } from "./assets-models.mjs";

export const ASSET_CATEGORIES = ["ambient", "combat", "ui", "collect"];
export const MODEL_CATEGORIES = ["dungeon", "nature", "cyber", "pets"];
export { AUDIO_ASSETS, MODEL_ASSETS };

const ALL_ASSETS = [...AUDIO_ASSETS, ...MODEL_ASSETS];

export function listAssets(filter) {
    if (!filter) {
        return ALL_ASSETS;
    }

    if (typeof filter === "string") {
        const q = filter.trim().toLowerCase();
        if (!q) {
            return ALL_ASSETS;
        }
        return ALL_ASSETS.filter(
            (a) =>
                (a.type ?? "").toLowerCase() === q ||
                a.category.toLowerCase() === q ||
                a.genre.toLowerCase() === q ||
                a.id.toLowerCase().includes(q) ||
                a.name.toLowerCase().includes(q) ||
                (a.creator ?? "").toLowerCase().includes(q) ||
                a.description.toLowerCase().includes(q)
        );
    }

    const type = typeof filter.type === "string" ? filter.type.trim().toLowerCase() : "";
    const category = typeof filter.category === "string" ? filter.category.trim().toLowerCase() : "";
    const genre = typeof filter.genre === "string" ? filter.genre.trim().toLowerCase() : "";
    const query = typeof filter.query === "string" ? filter.query.trim().toLowerCase() : "";

    return ALL_ASSETS.filter((a) => {
        if (type && (a.type ?? "").toLowerCase() !== type) {
            return false;
        }
        if (category && a.category.toLowerCase() !== category) {
            return false;
        }
        if (genre && a.genre.toLowerCase() !== genre) {
            return false;
        }
        if (query) {
            const haystack = `${a.id} ${a.name} ${a.type ?? ""} ${a.category} ${a.genre} ${a.creator ?? ""} ${a.description}`.toLowerCase();
            if (!haystack.includes(query)) {
                return false;
            }
        }
        return true;
    });
}
