// A capability that reads another capability **inside `Init`** is ordered before it and gets
// nil — unless the other is declared in its `Depends`, in which case the registry already
// guarantees the order. That bug shipped twice (`Analytics` in Plan 10, `Audio` in Plan 12)
// and neither the type checker nor a pure test can see it, because it depends on the boot
// order.
//
// So the rule this lint enforces is precise: **every `ctx.get("X")` inside `Init` must name a
// capability in `Depends`**. Anything else belongs in `Start`, which runs after every `Init`.

import assert from "node:assert/strict";
import { readdirSync, readFileSync, existsSync } from "node:fs";
import { test } from "node:test";

const CAPABILITIES = "src/framework/capabilities";

// The body of the first `function <Module>.Init(...)` in a source, or undefined. The repo is
// stylua-formatted, so a top-level function closes with `end` at column 0.
export function initBody(source) {
    const lines = source.split(/\r?\n/);
    const start = lines.findIndex((line) => /^function\s+[\w.]+\.Init\(/.test(line));
    if (start === -1) {
        return undefined;
    }
    for (let index = start + 1; index < lines.length; index += 1) {
        if (lines[index] === "end") {
            return lines.slice(start + 1, index).join("\n");
        }
    }
    return lines.slice(start + 1).join("\n");
}

export function declaredDepends(source) {
    const match = source.match(/Depends\s*=\s*\{([^}]*)\}/);
    if (!match) {
        return [];
    }
    return [...match[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((entry) => entry[1]);
}

export function lookups(source) {
    return [...source.matchAll(/ctx\.get\(\s*"([A-Za-z0-9_]+)"\s*\)/g)].map((entry) => entry[1]);
}

function priorityOf(descriptor) {
    const match = descriptor.match(/Priority\s*=\s*(-?\d+)/);
    return match ? Number(match[1]) : 0;
}

// The registry's order: lower priority first, ties broken by id.
export function bootsBefore(other, self) {
    if (other.priority !== self.priority) {
        return other.priority < self.priority;
    }
    return other.name < self.name;
}

// A lookup inside a closure defined in `Init` runs when the closure is called, not while the
// capability initialises. Saying so explicitly keeps the lint honest instead of clever.
export function isDeferred(line) {
    return line.includes("deferred:");
}

export function capabilities() {
    return readdirSync(CAPABILITIES, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => {
            const descriptor = `${CAPABILITIES}/${entry.name}/shared/init.lua`;
            const source = existsSync(descriptor) ? readFileSync(descriptor, "utf8") : undefined;
            return {
                name: entry.name,
                descriptor,
                priority: source === undefined ? 0 : priorityOf(source),
                source,
                realms: ["server", "client"]
                    .map((realm) => ({ realm, file: `${CAPABILITIES}/${entry.name}/${realm}/init.lua` }))
                    .filter((part) => existsSync(part.file)),
            };
        })
        .filter((capability) => capability.source !== undefined);
}

// Every lookup inside `Init` must be safe: declared in `Depends`, or belonging to a
// capability that already booted, or explicitly marked as deferred to a later call.
export function offendersIn(capability, all) {
    const found = [];
    for (const part of capability.realms) {
        const source = readFileSync(part.file, "utf8").split(/\r?\n/);
        const body = initBody(source.join("\n"));
        if (body === undefined) {
            continue;
        }
        // A part may declare its own Depends, and the kernel honours it: `Capability` orders each
        // realm's parts by the part's own list (core/Capability.lua, the compositions' Depends), so
        // the lint has to read the same place. Reading only the shared descriptor made a client part
        // that legitimately depends on a client-only capability look like a violation.
        const depends = [...declaredDepends(capability.source), ...declaredDepends(source.join("\n"))];
        const lines = body.split(/\r?\n/);
        for (const [index, line] of lines.entries()) {
            for (const lookedUp of lookups(line)) {
                const other = all.find((entry) => entry.name === lookedUp);
                const declared = depends.includes(lookedUp);
                const alreadyUp = other !== undefined && bootsBefore(other, capability);
                // A marker may sit on the lookup's line or in the comment above it.
                const marked = [lines[index], lines[index - 1], lines[index - 2]].some(
                    (candidate) => candidate !== undefined && isDeferred(candidate)
                );
                if (!declared && !alreadyUp && !marked) {
                    found.push(`${part.realm}/${capability.name} reads ${lookedUp} in Init`);
                }
            }
        }
    }
    return found;
}

test("the extractor finds an Init body and stops at its end", () => {
    const source = [
        "function Demo.Init(ctx: any): any",
        '    local other = ctx.get("Other")',
        "    return { ok = true }",
        "end",
        "",
        "function Demo.Start(ctx: any, api: any)",
        '    local later = ctx.get("Later")',
        "end",
    ].join("\n");

    const body = initBody(source);
    assert.match(body, /ctx\.get\("Other"\)/, "it sees the call inside Init");
    assert.ok(!body.includes('ctx.get("Later")'), "and does not wander into Start");
});

test("a source without an Init has no body, and a descriptor without Depends has none", () => {
    assert.equal(initBody("function Demo.Start() end"), undefined);
    assert.deepEqual(declaredDepends("return { Id = \"Demo\" }"), []);
    assert.deepEqual(declaredDepends('return { Depends = { "A", "B" } }'), ["A", "B"]);
});

test("a lookup in Init is only safe when the capability is a declared dependency", () => {
    const undeclared = "function Demo.Init(ctx: any)\n    ctx.get(\"Other\")\nend";
    const declared = "function Demo.Init(ctx: any)\n    ctx.get(\"Other\")\nend";

    assert.deepEqual(lookups(initBody(undeclared)), ["Other"], "the lookup is seen");
    assert.ok(!declaredDepends('return { Id = "Demo" }').includes("Other"), "and is not declared");
    assert.ok(declaredDepends('return { Depends = { "Other" } }').includes("Other"), "while here it is");
});

test("no capability reads an undeclared capability inside Init", () => {
    const all = capabilities();
    const offenders = all.flatMap((capability) => offendersIn(capability, all));

    assert.deepEqual(
        offenders,
        [],
        `these read a capability in Init that neither they declare in Depends nor boots ` +
            `earlier (read it in Start, or mark the line "deferred:"): ${offenders.join("; ")}`
    );
});

test("the check has capabilities to look at", () => {
    assert.ok(capabilities().length >= 5, "the capability trees are where this expects them");
});
