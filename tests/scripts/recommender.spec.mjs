import assert from "node:assert/strict";
import { test } from "node:test";
import { recommendBlueprint } from "../../mcp/lib/recommender.mjs";
import { THEMES } from "../../mcp/lib/presets.mjs";

const VALID_THEMES = new Set(Object.keys(THEMES));
const VALID_PRESETS = new Set([
    "simulator",
    "sandbox-rp",
    "endless-collectathon",
    "timed-rounds",
    "party-minigames",
    "roguelike-arena",
    "tycoon",
    "obby",
    "pvp-arena",
    "tower-defense",
    "survival-horror",
    "minimal",
]);

function assertValidShape(rec) {
    assert.ok(VALID_PRESETS.has(rec.preset), `unexpected preset: ${rec.preset}`);
    assert.ok(VALID_THEMES.has(rec.theme), `unexpected theme: ${rec.theme}`);
    assert.equal(typeof rec.cameraMode, "string");
    assert.ok(Array.isArray(rec.extraCapabilities));
    assert.equal(typeof rec.suggestedName, "string");
    assert.ok(rec.suggestedName.length > 0);
    assert.equal(typeof rec.reasoning, "string");
    assert.ok(rec.reasoning.length > 0);
}

test("recommends English game ideas across all major genres", () => {
    const cases = [
        ["Archero 2 roguelike dungeon", "roguelike-arena", "dark-dungeon"],
        ["Doors survival horror escape", "survival-horror", "dark-dungeon"],
        ["Tower Defense waves", "tower-defense", "cyber-neon"],
        ["Blade Ball PvP ranked duel", "pvp-arena", "cyber-neon"],
        ["Adopt Me pets simulator", "simulator", "candy-pop"],
        ["Build your factory Tycoon", "tycoon", "sunset-adventure"],
        ["Cyber Obby parkour checkpoints", "obby", "cyber-neon"],
        ["Endless Collectathon open world", "endless-collectathon", "sunset-adventure"],
        ["Timed rounds party minigames", "timed-rounds", "candy-pop"],
        ["Blank starter template", "minimal", "sunset-adventure"],
    ];

    for (const [idea, expectedPreset, expectedTheme] of cases) {
        const rec = recommendBlueprint(idea);
        assertValidShape(rec);
        assert.equal(rec.preset, expectedPreset, `idea: ${idea}`);
        assert.equal(rec.theme, expectedTheme, `idea: ${idea}`);
    }
});

test("recommends Spanish game ideas across genres with diacritics", () => {
    const cases = [
        ["Juego de terror y miedo con linterna en habitaciones oscuras", "survival-horror", "dark-dungeon"],
        ["Mazmorra roguelike con oleadas y autodisparo", "roguelike-arena", "dark-dungeon"],
        ["Defensa de torres futurista con torretas", "tower-defense", "cyber-neon"],
        ["Arena PvP de duelos 1v1 clasificatoria con Elo", "pvp-arena", "cyber-neon"],
        ["Simulador de mascotas adorables con huevos gacha", "simulator", "candy-pop"],
        ["Tycoon de fábrica e imperio de restaurante", "tycoon", "sunset-adventure"],
        ["Obby de obstáculos y saltos con puntos de control", "obby", "cyber-neon"],
        ["Exploración de mundo abierto infinito para coleccionar", "endless-collectathon", "sunset-adventure"],
        ["Minijuegos por rondas con cuenta atrás", "timed-rounds", "candy-pop"],
    ];

    for (const [idea, expectedPreset, expectedTheme] of cases) {
        const rec = recommendBlueprint(idea);
        assertValidShape(rec);
        assert.equal(rec.preset, expectedPreset, `idea: ${idea}`);
        assert.equal(rec.theme, expectedTheme, `idea: ${idea}`);
    }
});

test("recommendBlueprint is deterministic and enriches PvP with Matchmaking", () => {
    const prompt = "Duelos PvP 2v2 por equipos";
    const first = recommendBlueprint(prompt);
    const second = recommendBlueprint(prompt);
    assert.deepEqual(first, second);
    assert.ok(first.extraCapabilities.includes("Matchmaking"));
});

test("recommends party-minigames for Fall Guys, Epic Minigames, racing, and checkpoints in English and Spanish", () => {
    const cases = [
        "Fall Guys party minigames racing with checkpoints",
        "Epic Minigames race to finish line",
        "Juego de fiesta tipo Fall Guys con carreras y puntos de control",
    ];
    for (const idea of cases) {
        const rec = recommendBlueprint(idea);
        assertValidShape(rec);
        assert.equal(rec.preset, "party-minigames", `idea: ${idea}`);
        assert.equal(rec.theme, "candy-pop", `idea: ${idea}`);
    }
});

test("recommends sandbox-rp for Brookhaven, Adopt Me, roleplay, housing, garden, farm, and sandbox in English and Spanish", () => {
    const cases = [
        "Brookhaven roleplay housing town",
        "Adopt Me roleplay with pets and house",
        "Grow a Garden farm sandbox",
        "Juego de rol estilo Brookhaven con casa, granja y jardín",
        "Simulación de vida en vecindario sandbox para adoptar mascotas",
    ];
    for (const idea of cases) {
        const rec = recommendBlueprint(idea);
        assertValidShape(rec);
        assert.equal(rec.preset, "sandbox-rp", `idea: ${idea}`);
        assert.equal(rec.theme, "candy-pop", `idea: ${idea}`);
    }
});

test("recommends dopamine capabilities for dopamina and cofres prompts", () => {
    const dopamineRec = recommendBlueprint("Juego con mucha dopamina");
    assertValidShape(dopamineRec);
    for (const cap of ["Combo", "FloatingText", "TreasureChest", "ScreenJuice"]) {
        assert.ok(dopamineRec.extraCapabilities.includes(cap), `expected ${cap} for dopamina`);
    }

    const chestRec = recommendBlueprint("Aventura de cofres secretos");
    assertValidShape(chestRec);
    assert.ok(chestRec.extraCapabilities.includes("TreasureChest"));
});

test("recommends RobuxStore for micropagos por robux and enriches roguelike-arena and simulator", () => {
    const robuxRec = recommendBlueprint("Juego con micropagos por robux");
    assertValidShape(robuxRec);
    assert.ok(robuxRec.extraCapabilities.includes("RobuxStore"));

    const rogueRec = recommendBlueprint("Mazmorra roguelike con oleadas");
    assert.equal(rogueRec.preset, "roguelike-arena");
    for (const cap of ["Combo", "FloatingText", "StatusEffects"]) {
        assert.ok(rogueRec.extraCapabilities.includes(cap), `expected ${cap} in roguelike-arena`);
    }

    const simRec = recommendBlueprint("Simulador de mascotas");
    assert.equal(simRec.preset, "simulator");
    for (const cap of ["TreasureChest", "RobuxStore"]) {
        assert.ok(simRec.extraCapabilities.includes(cap), `expected ${cap} in simulator`);
    }
});

test("recommends Auras, LuckMeter, FlashSale, and Party for RNG, auras, suerte, oferta, and coop prompts", () => {
    const rngRec = recommendBlueprint("Juego RNG de auras con mucha suerte");
    assertValidShape(rngRec);
    for (const cap of ["Auras", "LuckMeter"]) {
        assert.ok(rngRec.extraCapabilities.includes(cap), `expected ${cap} for RNG/auras/suerte`);
    }

    const saleCoopRec = recommendBlueprint("Aventura coop con amigos y oferta flash sale");
    assertValidShape(saleCoopRec);
    for (const cap of ["FlashSale", "Party"]) {
        assert.ok(saleCoopRec.extraCapabilities.includes(cap), `expected ${cap} for oferta/coop`);
    }
});

test("recommends SkillTree, GroupRewards, CollectionBook, and OfflineEarnings from their hints", () => {
    const cases = [
        ["Juego con arbol de habilidades", "SkillTree"],
        ["Recompensas por unirse al grupo y dar likes", "GroupRewards"],
        ["Pokedex con coleccion de criaturas", "CollectionBook"],
        ["Idle game con ganancias offline", "OfflineEarnings"],
    ];
    for (const [idea, cap] of cases) {
        assert.ok(recommendBlueprint(idea).extraCapabilities.includes(cap), `expected ${cap} for ${idea}`);
    }
});

test("recommends GlobalAnnounce, Bounties, Fishing, GiftShop, Enchants, and DungeonRuns from their hints", () => {
    const cases = [
        ["Global banner con anuncio mythic", "GlobalAnnounce"],
        ["Sistema de bounty y recompensa", "Bounties"],
        ["Juego de pesca de peces", "Fishing"],
        ["Tienda para regalar regalos", "GiftShop"],
        ["Sistema de enchants y reroll", "Enchants"],
        ["Dungeon raid dificultad nightmare", "DungeonRuns"],
    ];
    for (const [idea, cap] of cases) {
        assert.ok(recommendBlueprint(idea).extraCapabilities.includes(cap), `expected ${cap} for ${idea}`);
    }
});
