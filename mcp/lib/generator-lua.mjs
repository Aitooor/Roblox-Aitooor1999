// Luau table serializer (StyLua-compatible formatting).

import { isPlainObject } from "./generator-util.mjs";

function isIdentifier(key) {
    return /^[A-Za-z_][A-Za-z0-9_]*$/.test(key);
}

function formatKey(key) {
    if (/^\d+$/.test(key)) {
        return `[${key}]`;
    }
    if (isIdentifier(key)) {
        return key;
    }
    return `[${JSON.stringify(key)}]`;
}

export function luaSerialize(value, indent = 0) {
    if (value === null || value === undefined) {
        return "nil";
    }
    if (typeof value === "boolean" || typeof value === "number") {
        return String(value);
    }
    if (typeof value === "string") {
        return JSON.stringify(value);
    }
    const pad = "    ".repeat(indent);
    const childPad = "    ".repeat(indent + 1);
    if (Array.isArray(value)) {
        if (value.length === 0) {
            return "{}";
        }
        const primitivesOnly = value.every((v) => !Array.isArray(v) && !isPlainObject(v));
        if (primitivesOnly && value.length <= 6) {
            const inline = `{ ${value.map((v) => luaSerialize(v, 0)).join(", ")} }`;
            if (inline.length <= 90) {
                return inline;
            }
        }
        const lines = value.map((v) => `${childPad}${luaSerialize(v, indent + 1)},`);
        return `{\n${lines.join("\n")}\n${pad}}`;
    }
    if (isPlainObject(value)) {
        const entries = Object.entries(value);
        if (entries.length === 0) {
            return "{}";
        }
        const allPrimitive = entries.every(([, v]) => !Array.isArray(v) && !isPlainObject(v));
        if (allPrimitive && entries.length <= 4) {
            const inline = `{ ${entries.map(([k, v]) => `${formatKey(k)} = ${luaSerialize(v, 0)}`).join(", ")} }`;
            if (inline.length <= 95) {
                return inline;
            }
        }
        const lines = entries.map(([k, v]) => `${childPad}${formatKey(k)} = ${luaSerialize(v, indent + 1)},`);
        return `{\n${lines.join("\n")}\n${pad}}`;
    }
    throw new Error(`Unsupported value type for Luau serialization: ${typeof value}`);
}
