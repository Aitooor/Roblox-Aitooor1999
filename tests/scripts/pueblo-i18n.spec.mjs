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
