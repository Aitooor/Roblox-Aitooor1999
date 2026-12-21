import assert from "node:assert/strict";
import test from "node:test";
import { scanXmlContent } from "../../scripts/import-kit.mjs";

test("scanXmlContent strips Scripts and flags require(id)", () => {
    const sample = `<roblox>
        <Item class="Model"><Properties><string name="Name">Chest</string></Properties></Item>
        <Item class="Script"><Properties><ProtectedString name="Source">require(123456789)</ProtectedString></Properties></Item>
        <Item class="LocalScript"><Properties><ProtectedString name="Source">getfenv()</ProtectedString></Properties></Item>
    </roblox>`;
    const result = scanXmlContent(sample);
    assert.equal(result.strippedCount, 2);
    assert.equal(result.findings.length, 2);
    assert.ok(!result.sanitized.includes("require(123456789)"));
    assert.ok(result.sanitized.includes('class="Model"'));
});
