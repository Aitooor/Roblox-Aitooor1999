// Zero-dependency blueprint recommender for Spanish and English game ideas.

const GENRES = [
    { preset: "survival-horror", theme: "dark-dungeon", cameraMode: "FirstPersonBob", extraCapabilities: ["ActionCamera", "Inventory", "Audio"], terms: ["doors", "horror", "terror", "miedo", "susto", "scary", "haunted", "asylum", "backrooms", "fnaf", "linterna", "flashlight", "habitaciones", "monstruo", "monster"] },
    { preset: "roguelike-arena", theme: "dark-dungeon", cameraMode: "TopDown", extraCapabilities: ["BossBar", "SkillDraft", "AutoAttack", "Combo", "FloatingText", "StatusEffects"], terms: ["archero", "roguelike", "rogue", "dungeon", "mazmorra", "calabozo", "oleada", "oleadas", "wave", "horde", "horda", "survivors", "autodisparo", "auto-shoot", "bullet hell"] },
    { preset: "tower-defense", theme: "cyber-neon", cameraMode: "Isometric", extraCapabilities: ["TowerDefense", "ActionCamera"], terms: ["tower defense", "defensa de torres", "torreta", "torretas", "torres", "anime defenders", "bloons", "defender la base", "defend the base"] },
    { preset: "pvp-arena", theme: "cyber-neon", cameraMode: "OverShoulder", extraCapabilities: ["Combat", "Lobby", "Matchmaking"], terms: ["blade ball", "bedwars", "pvp", "duelo", "duelos", "duel", "arena", "1v1", "2v2", "3v3", "combate", "pelea", "lucha", "fighting", "brawl", "batalla", "clash", "ranked", "clasificatoria", "elo"] },
    { preset: "tycoon", theme: "sunset-adventure", cameraMode: "ThirdPersonWide", extraCapabilities: ["Tycoon", "Zones", "Rebirth"], terms: ["tycoon", "magnate", "imperio", "fabrica", "negocio", "restaurante", "dropper", "conveyor", "construye tu", "build your", "base builder", "ciudad"] },
    { preset: "obby", theme: "cyber-neon", cameraMode: "ThirdPerson", extraCapabilities: ["Obby", "Timers"], terms: ["obby", "parkour", "obstaculo", "obstaculos", "obstacle", "checkpoint", "punto de control", "saltar", "saltos", "tower of hell", "plataforma", "plataformas"] },
    { preset: "party-minigames", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Timers", "Lobby", "Matchmaking"], terms: ["party-minigames", "party minigames", "fall guys", "epic minigames", "stumble guys", "racing", "race", "carrera", "carreras", "finish line", "checkpoints", "puntos de control", "eliminacion", "elimination", "knockout", "party game", "juego de fiesta"] },
    { preset: "timed-rounds", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Timers", "Lobby", "Matchmaking"], terms: ["timed", "ronda", "rondas", "round", "rounds", "minijuego", "minijuegos", "minigame", "minigames", "countdown", "cuenta atras", "tiempo limite", "party"] },
    { preset: "endless-collectathon", theme: "sunset-adventure", cameraMode: "ThirdPersonWide", extraCapabilities: ["Worldgen", "Collectables"], terms: ["collectathon", "endless", "infinito", "infinita", "mundo abierto", "open world", "explorar", "exploracion", "explore", "coleccionar", "recoger", "streaming world"] },
    { preset: "sandbox-rp", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Pets", "Trading", "Zones"], terms: ["sandbox-rp", "sandbox rp", "brookhaven", "adopt me", "roleplay", "juego de rol", "rol", "housing", "house", "casa", "casas", "hogar", "garden", "jardin", "farm", "granja", "cultivo", "cultivos", "sandbox", "life sim", "simulacion de vida", "vecindario", "neighborhood", "pueblo", "adoptar"] },
    { preset: "simulator", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Pets", "Gacha", "Trading", "TreasureChest", "RobuxStore"], terms: ["adopt me", "simulator", "simulador", "mascota", "mascotas", "pet", "pets", "clicker", "granja", "farm", "rebirth", "renacer", "huevos", "hatch", "gacha", "mineria", "mining", "pesca", "fishing", "jardin"] },
];

const THEME_HINTS = [
    { theme: "dark-dungeon", terms: ["dark", "oscuro", "oscura", "dungeon", "mazmorra", "gothic", "gotico", "terror", "horror", "medieval"] },
    { theme: "candy-pop", terms: ["candy", "caramelo", "dulce", "cute", "kawaii", "pastel", "colorido", "vibrant", "adorable"] },
    { theme: "cyber-neon", terms: ["cyber", "neon", "futurista", "sci-fi", "scifi", "cyberpunk", "espacial", "space", "laser"] },
    { theme: "sunset-adventure", terms: ["sunset", "atardecer", "aventura", "adventure", "tropical", "isla", "island", "pirata", "pirate"] },
];

const EXTRA_HINTS = [
    { cap: "Matchmaking", terms: ["matchmaking", "ranked", "clasificatoria", "elo", "equipos", "team", "pvp", "1v1", "2v2"] },
    { cap: "Pets", terms: ["pet", "pets", "mascota", "mascotas", "adopt"] },
    { cap: "Trading", terms: ["trade", "trading", "intercambio"] },
    { cap: "Gacha", terms: ["gacha", "egg", "huevos", "lootbox"] },
    { cap: "Quests", terms: ["quest", "quests", "mision", "misiones"] },
    { cap: "Combo", terms: ["combo", "racha", "streak", "fever", "dopamina", "dopamine", "arcade", "archero", "survivors"] },
    { cap: "FloatingText", terms: ["damage", "dano", "crit", "critico", "dopamina", "dopamine", "rpg", "archero", "combat"] },
    { cap: "TreasureChest", terms: ["chest", "cofre", "cofres", "crate", "cajas", "loot", "dopamina", "dopamine"] },
    { cap: "RobuxStore", terms: ["robux", "monetizacion", "monetization", "micropago", "micropagos", "gamepass", "vip", "tienda", "shop", "store"] },
    { cap: "StatusEffects", terms: ["buff", "buffs", "debuff", "status", "estados", "veneno", "poison", "fuego", "burn", "hielo", "freeze", "archero"] },
    { cap: "ScreenJuice", terms: ["juice", "dopamina", "dopamine", "flash", "impacto", "arcade"] },
    { cap: "Auras", terms: ["aura", "auras", "rng", "sols rng", "sol's rng", "brillo", "rareza"] },
    { cap: "FlashSale", terms: ["flash sale", "oferta", "ofertas", "descuento", "fomo", "rebajas"] },
    { cap: "LuckMeter", terms: ["luck", "suerte", "rng", "sols rng", "gacha", "cofre", "cofres"] },
    { cap: "Party", terms: ["party", "squad", "coop", "co-op", "cooperativo", "amigos", "friends", "grupo"] },
];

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
