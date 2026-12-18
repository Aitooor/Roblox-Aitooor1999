// Zero-dependency blueprint recommender for Spanish and English game ideas.
import { GENRES, THEME_HINTS, EXTRA_HINTS } from "./recommender-data.mjs";

function normaliseText(text) {
    return String(text ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}

function countHits(norm, terms) {
    let hits = 0;
    const matched = [];
    for (const term of terms) {
        if (norm.includes(term)) {
            hits += term.includes(" ") ? 2 : 1;
            matched.push(term);
        }
    }
    return { hits, matched };
}

function buildSuggestedName(idea, preset) {
    const clean = normaliseText(idea).replace(/[^a-z0-9\s-]/g, " ").trim();
    const words = clean ? clean.split(/\s+/).slice(0, 4) : preset.split("-");
    return words.map((w) => w.charAt(0).toUpperCase() + w.slice(1)).join(" ");
}

export function recommendBlueprint(idea) {
    const norm = normaliseText(idea);
    let best = { preset: "minimal", theme: "sunset-adventure", cameraMode: "ThirdPerson", extraCapabilities: [], hits: 0, matched: [] };

    for (const genre of GENRES) {
        const { hits, matched } = countHits(norm, genre.terms);
        if (hits > best.hits) {
            best = { ...genre, hits, matched };
        }
    }

    let theme = best.theme;
    for (const hint of THEME_HINTS) {
        if (countHits(norm, hint.terms).hits > 0) {
            theme = hint.theme;
            break;
        }
    }

    const extras = new Set(best.extraCapabilities);
    for (const hint of EXTRA_HINTS) {
        if (countHits(norm, hint.terms).hits > 0) {
            extras.add(hint.cap);
        }
    }

    const reasonParts = best.matched.length > 0
        ? `Matched ${best.preset} via keywords (${best.matched.slice(0, 3).join(", ")})`
        : "No specific genre keywords matched; defaulting to minimal starter";

    return {
        preset: best.preset,
        theme,
        cameraMode: best.cameraMode,
        extraCapabilities: [...extras],
        suggestedName: buildSuggestedName(idea, best.preset),
        reasoning: `${reasonParts}; theme=${theme}, camera=${best.cameraMode}.`,
    };
}
