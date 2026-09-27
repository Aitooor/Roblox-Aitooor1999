// Writes the generated storefront art to disk. Roblox has no API for the main icon or for the
// thumbnails, so the only honest thing this flow can do is produce the files and say where they go.

import { mkdirSync, writeFileSync } from "node:fs";

export function writeArt(dir, art, options = {}) {
    const { dryRun = false } = options;
    const written = art.map((file) => ({ ...file, path: `${dir}/${file.name}` }));
    if (dryRun) {
        return written;
    }

    mkdirSync(dir, { recursive: true });
    for (const file of written) {
        writeFileSync(file.path, file.png);
    }
    return written;
}
