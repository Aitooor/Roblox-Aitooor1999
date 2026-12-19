import { test } from "node:test"
import { execFileSync } from "node:child_process"
import { mkdtempSync, rmSync, writeFileSync, readFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { join, resolve } from "node:path"
import assert from "node:assert/strict"

test("two workers sync refs and clean checkouts without publishing main or losing edits", t => {
    const dir = mkdtempSync(join(tmpdir(), "hub git "))
    t.after(() => rmSync(dir, { recursive: true, force: true }))
    const [remote, a, b] = ["remote.git", "A", "B"].map(x => join(dir, x))
    const git = (cwd, ...args) => execFileSync("git", args, { cwd, encoding: "utf8", stdio: "pipe" }).trim()
    git(dir, "init", "-b", "main", "--bare", remote)
    const py = process.platform === "win32" ? "python" : "python3"
    const script = resolve("scripts/git-sync.py")
    const run = (root, ...args) => execFileSync(py, ["-I", "-c", `
import runpy,re,sys
m=runpy.run_path(sys.argv.pop(1))
m["validate"].__globals__["ORIGIN"]=re.compile(re.escape(sys.argv.pop(1)))
m["main"]()
`, script, git(root, "remote", "get-url", "origin"), ...args], { cwd: root, stdio: "pipe", encoding: "utf8" })
    const clone = path => {
        git(dir, "clone", remote, path)
        git(path, "config", "user.name", "test")
        git(path, "config", "user.email", "test@example.invalid")
        git(path, "config", "commit.gpgsign", "false")
    }
    const change = (path, value) => {
        writeFileSync(join(path, "file"), value)
        git(path, "add", "file")
        git(path, "commit", "-m", value)
    }
    clone(a)
    change(a, "start")
    git(a, "push", "origin", "main")
    clone(b)
    assert.throws(() => execFileSync(py, ["-I", script], { cwd: b, stdio: "pipe" }))
    assert.throws(() => run(b, "--share"))
    change(a, "new")
    git(a, "push", "origin", "main")
    writeFileSync(join(b, "file"), "unsaved")
    assert.match(run(b), /fetch only/)
    assert.equal(readFileSync(join(b, "file"), "utf8"), "unsaved")
    git(b, "restore", "file")
    run(b)
    assert.equal(git(a, "rev-parse", "HEAD"), git(b, "rev-parse", "HEAD"))
    git(a, "switch", "-c", "feat/one")
    change(a, "first")
    run(a, "--share")
    change(a, "second")
    run(a)
    run(b)
    assert.equal(git(b, "rev-parse", "origin/feat/one"), git(a, "rev-parse", "HEAD"))
    git(b, "switch", "feat/one")
    run(b, "--share")
    change(a, "left")
    change(b, "right")
    run(a)
    assert.match(run(b), /diverged/)
    assert.equal(readFileSync(join(b, "file"), "utf8"), "right")
    assert.equal(git(remote, "rev-parse", "feat/one"), git(a, "rev-parse", "HEAD"))
    run(b, "--unshare")
    git(a, "switch", "main")
    git(b, "switch", "main")
    const old = git(b, "rev-parse", "HEAD")
    writeFileSync(join(a, "AGENTS.md"), "protected")
    git(a, "add", "AGENTS.md")
    git(a, "commit", "-m", "infrastructure")
    git(a, "push", "origin", "main")
    assert.match(run(b), /infrastructure changed/)
    assert.equal(git(b, "rev-parse", "HEAD"), old)
})
