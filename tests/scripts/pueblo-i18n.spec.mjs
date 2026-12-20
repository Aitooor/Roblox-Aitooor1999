import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

const IDIOMAS_PATH = "src/games/escapa-pueblo-test/shared/Idiomas.lua";
const INTERFACE_PATH = "src/games/escapa-pueblo-test/client/Interface.lua";
const CATALOGO_PATH = "src/games/escapa-pueblo-test/shared/Catalogo.lua";

const TOFU_GLYPHS = ["\u2715", "\u25be", "\u{1fa99}"]; // ✕, ▾, 🪙

test("Idiomas.lua source table has 3 non-empty pipe-separated columns (es|en|pt) on every non-empty line", () => {
    const content = readFileSync(IDIOMAS_PATH, "utf8");
    const match = content.match(/local\s+source\s*=\s*\[\[([\s\S]*?)\]\]/);
    assert.ok(match, "Could not find `local source = [[ ... ]]` block in Idiomas.lua");

    const lines = match[1].split(/\r?\n/);
    const errors = [];
    for (let i = 0; i < lines.length; i += 1) {
        const line = lines[i];
        if (line.trim() === "") {
            continue;
        }
        const cols = line.split("|");
        if (cols.length !== 3 || cols.some((col) => col.trim().length === 0)) {
            errors.push(`source line ${i + 1}: expected 3 non-empty columns, got ${cols.length} -> ${JSON.stringify(line)}`);
        }
    }

    assert.deepEqual(errors, [], `Malformed Idiomas.lua source entries:\n${errors.join("\n")}`);
});

test("Interface.lua and Idiomas.lua contain no known Roblox Gotham tofu glyphs", () => {
    for (const filePath of [INTERFACE_PATH, IDIOMAS_PATH]) {
        const content = readFileSync(filePath, "utf8");
        for (const glyph of TOFU_GLYPHS) {
            assert.equal(
                content.includes(glyph),
                false,
                `${filePath} contains known Gotham tofu glyph ${JSON.stringify(glyph)}`
            );
        }
    }
});

test("Catalogo.lua defines modos.Ciudad.premios and badges", () => {
    const content = readFileSync(CATALOGO_PATH, "utf8");
    const ciudadMatch = content.match(/\bCiudad\s*=\s*\{[\s\S]*?\bpremios\s*=\s*\{/);
    assert.ok(ciudadMatch, "Catalogo.lua must define modos.Ciudad.premios");

    const badgesMatch = content.match(/\bbadges\s*=\s*\{/);
    assert.ok(badgesMatch, "Catalogo.lua must define badges");
});

test("Idiomas.lua has no duplicate keys, exposes translateText/watchAll, and covers 3D/Ciudad/NPC/Ceredy strings", () => {
    const content = readFileSync(IDIOMAS_PATH, "utf8");
    const match = content.match(/local\s+source\s*=\s*\[\[([\s\S]*?)\]\]/);
    assert.ok(match, "Could not find `local source = [[ ... ]]` block in Idiomas.lua");

    const seen = new Set();
    const dupes = [];
    for (const line of match[1].split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed) continue;
        const key = trimmed.split("|", 1)[0];
        if (seen.has(key)) {
            dupes.push(key);
        }
        seen.add(key);
    }
    assert.deepEqual(dupes, [], `Duplicate keys in Idiomas.lua:\n${dupes.join("\n")}`);

    const requiredKeys = [
        "LA PUERTA ROJA",
        "RULETA",
        "PASE DE BATALLA",
        "EL SEÑOR ROJO",
        "DISFRACES",
        "HUEVOS Y COFRES",
        "SALIDA  •  NORTE",
        "TOP • MONEDAS",
        "TOP • ESCAPES",
        "Sentarse",
        "Ver",
        "Hablar",
        "PASO 1/3 • ENCIENDE 4 LUCES   %s",
        "El monstruo volverá en %s s",
        "¡NO ME EMPUJES, BRO! 💢",
        "JUEGOS DE CEREDY",
        "Carrera a la Meta",
        "Elegí tu juego",
        "Huevo • Zorro de fuego",
    ];
    for (const key of requiredKeys) {
        assert.ok(seen.has(key), `Missing required Idiomas.lua key: ${JSON.stringify(key)}`);
    }

    assert.match(content, /function\s+lang\.translateText\s*\(/, "Idiomas.lua must define lang.translateText");
    assert.match(content, /function\s+lang\.watchAll\s*\(/, "Idiomas.lua must define lang.watchAll");

    const iface = readFileSync(INTERFACE_PATH, "utf8");
    assert.match(iface, /langBtn:SetAttribute\("NoAutoI18n",\s*true\)/, "Interface.lua must protect langBtn with NoAutoI18n");
    assert.match(iface, /langGrid:SetAttribute\("NoAutoI18n",\s*true\)/, "Interface.lua must protect langGrid with NoAutoI18n");
});
