#!/usr/bin/env node
// Safe external kit importer/sanitizer for manual downloads placed in assets/incoming/
// (BuiltByBit, Kenney, Quaternius, Poly Pizza). Scans XML .rbxmx/.rbxlx files for scripts
// and suspicious require(id) patterns, strips unsafe scripts into a sanitized copy, and emits
// a ready-to-paste AssetKit catalog snippet.

import fs from "node:fs";
import path from "node:path";

const SCRIPT_CLASSES = new Set(["Script", "LocalScript", "ModuleScript"]);
const SUPPORTED_EXT = new Set([".rbxm", ".rbxmx", ".rbxl", ".rbxlx", ".glb", ".fbx", ".obj"]);
const BACKDOOR_RE = /\b(require\s*\(\s*\d+|getfenv|setfenv|loadstring|HttpService)\b/gi;

export function scanXmlContent(xml) {
    const findings = [];
    let strippedCount = 0;
    const itemRe = /<Item\s+class="([^"]+)"[^>]*>([\s\S]*?)<\/Item>/g;
    const sanitized = xml.replace(itemRe, (full, className, body) => {
        if (SCRIPT_CLASSES.has(className)) {
            strippedCount += 1;
            const matches = [...body.matchAll(BACKDOOR_RE)].map((m) => m[0]);
            findings.push({ className, suspicious: [...new Set(matches)] });
            return "";
        }
        return full;
    });
    return { sanitized, strippedCount, findings };
}

export function scanIncomingDir(dirPath) {
    if (!fs.existsSync(dirPath)) {
        return { files: [], catalog: [], warnings: [] };
    }
    const entries = fs.readdirSync(dirPath, { withFileTypes: true });
    const files = [];
    const catalog = [];
    const warnings = [];

    for (const entry of entries) {
        if (!entry.isFile()) continue;
        const ext = path.extname(entry.name).toLowerCase();
        if (!SUPPORTED_EXT.has(ext)) continue;

        const fullPath = path.join(dirPath, entry.name);
        const key = path.basename(entry.name, ext).toLowerCase().replace(/[^a-z0-9]+/g, "_");
        files.push(entry.name);

        if (ext === ".rbxmx" || ext === ".rbxlx") {
            const raw = fs.readFileSync(fullPath, "utf8");
            const result = scanXmlContent(raw);
            if (result.strippedCount > 0) {
                warnings.push(`${entry.name}: stripped ${result.strippedCount} script(s)`);
                const outPath = path.join(dirPath, `${path.basename(entry.name, ext)}.sanitized${ext}`);
                fs.writeFileSync(outPath, result.sanitized, "utf8");
            }
        }

        catalog.push({
            key,
            category: "Props",
            localName: path.basename(entry.name, ext),
            license: "Verify",
            source: `assets/incoming/${entry.name}`,
            defaultScale: 1.0,
        });
    }

    return { files, catalog, warnings };
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === path.resolve(new URL(import.meta.url).pathname.replace(/^\/([A-Z]:)/, "$1"));
if (isMain) {
    const targetDir = process.argv[2] || path.resolve("assets/incoming");
    const report = scanIncomingDir(targetDir);
    console.log(JSON.stringify(report, null, 2));
}
