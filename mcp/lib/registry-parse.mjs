// Parses capability descriptors and game manifests from Luau source files.

export function parseDepends(source) {
    const match = source.match(/Depends\s*=\s*\{([^}]*)\}/);
    if (!match) {
        return [];
    }
    return [...match[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((m) => m[1]);
}

export function parsePriority(source) {
    const match = source.match(/Priority\s*=\s*(-?\d+)/);
    return match ? Number(match[1]) : 0;
}

export function parseDescription(source) {
    const lines = source.split(/\r?\n/);
    const comments = [];
    for (const line of lines) {
        if (line.startsWith("--!strict")) {
            continue;
        }
        if (line.startsWith("--")) {
            const text = line.replace(/^--\s?/, "").trim();
            if (text) {
                comments.push(text);
            }
        } else if (line.trim() === "") {
            if (comments.length > 0) {
                break;
            }
        } else {
            break;
        }
    }
    return comments.join(" ");
}

export function parseGameManifest(source, slug) {
    const nameMatch = source.match(/Name\s*=\s*"([^"]+)"/);
    const capsBlock = source.match(/Capabilities\s*=\s*\{([\s\S]*?)\n\s*\}/);
    const capabilities = capsBlock
        ? [...capsBlock[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((m) => m[1])
        : [];
    return {
        slug,
        name: nameMatch ? nameMatch[1] : slug,
        capabilities,
    };
}
