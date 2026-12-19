import { test } from "node:test"
import { spawnSync } from "node:child_process"
import { randomBytes } from "node:crypto"
import { mkdtempSync, rmSync, mkdirSync, writeFileSync, readFileSync, readdirSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join, resolve } from "node:path"
import assert from "node:assert/strict"

test("setup preserves JSONC, unrelated settings, backups and rotates credentials", t => {
    const home = mkdtempSync(join(tmpdir(), "hub setup "))
    t.after(() => rmSync(home, { recursive: true, force: true }))
    const files = {
        ".config/opencode/opencode.jsonc": '{ // keep\n "x":"http://x", "mcp":{"other":{},},}',
        ".codex/config.toml": '[mcp_servers.swarm-hub]\nenabled = true\n[other]\nx = "keep"\n',
        ".gemini/config/mcp_config.json": '{"keep":true}',
        ".cursor/mcp.json": '{"keep":true}',
        ".claude.json": '{"keep":true}',
        [process.platform === "darwin" ? "Library/Application Support/Code/User/mcp.json"
            : ".config/Code/User/mcp.json"]: '{"keep":true}'
    }
    const paths = Object.keys(files)
    for (const [file, raw] of Object.entries(files)) {
        mkdirSync(dirname(join(home, file)), { recursive: true })
        writeFileSync(join(home, file), raw)
    }
    const run = (token, expected = 0, actor = "aldo") => {
        const env = { ...process.env, HOME: home, USERPROFILE: home, APPDATA: join(home, ".config"),
            XDG_CONFIG_HOME: join(home, ".config"), SWARM_HUB_URL: "", SWARM_HUB_TOKEN: token, SWARM_HUB_ACTOR: actor }
        const py = process.platform === "win32" ? "python" : "python3"
        const r = spawnSync(py, ["-I", "-c", `
import sys,runpy,tempfile,pathlib
m=runpy.run_path(sys.argv.pop(1))
g=m["main"].__globals__
g["HERE"]=pathlib.Path.cwd()/"scripts"
import io,json
class LocalIdentity:
    def open(self,req,timeout):
        assert req.full_url=="https://aldoaitor.casaarias.eu/v1/me"
        assert req.get_header("User-agent","").startswith("Aura67HubSetup/")
        assert req.get_header("Authorization","").startswith("Bearer ")
        return io.BytesIO(json.dumps({"repo":"Aitooor/Roblox","actor":"aldo"}).encode())
g["request"].build_opener=lambda *args: LocalIdentity()
m["main"]()
`, resolve("scripts/setup-hub.py"), "--no-sync"],
            { env, encoding: "utf8", cwd: home })
        assert.equal(r.status, expected)
        assert.ok(!(r.stdout + r.stderr).includes(token))
    }
    const first = "hub_" + randomBytes(32).toString("hex")
    const next = "hub_" + randomBytes(32).toString("hex")
    run(first, 1, "aitor")
    run(first)
    run(next)
    run(next)
    for (const file of paths) {
        const path = join(home, file)
        const text = readFileSync(path, "utf8")
        assert.ok(text.includes("keep") && text.includes(next) && !text.includes(first))
        assert.equal(readdirSync(dirname(path)).filter(x => x.includes(".bak-")).length, 2)
    }
    const broken = join(home, paths[0])
    writeFileSync(broken, "{invalid")
    run(next, 1)
    assert.equal(readFileSync(broken, "utf8"), "{invalid")
})
