"""Sync private Roblox worktrees. Back up game edits separately without touching the working index."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import tempfile
import functools

ORIGIN = re.compile(r"(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)Aitooor/Roblox(?:\.git)?/?", re.I)


def git(root, *args, optional=False, stdin=None, extra=None):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0", GCM_INTERACTIVE="never")
    env.update(extra or {})
    result = subprocess.run(["git", "-C", root, *args], env=env, capture_output=True, input=stdin, timeout=90,
                            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if result.returncode:
        if optional and result.returncode == 1:
            return ""
        raise RuntimeError(f"git {args[0]} failed in {root.name}. Inspect git status and origin.")
    return result.stdout.decode("utf8", "replace").rstrip("\n")


def validate(root):
    for flags in [[], ["--push"]]:
        url = git(root, "remote", "get-url", *flags, "--all", "origin")
        if not ORIGIN.fullmatch(url):
            raise RuntimeError("Sync is restricted to Aitooor/Roblox.")


def touches_infrastructure(path, base, tip):
    protected = ("hub", "bot", ".github", ".gitignore", ".local", "AGENTS.md",
                 "docs/INFRASTRUCTURE.md", "scripts/setup-hub.*", "scripts/git-sync.py",
                 "tests/scripts/git-sync.spec.mjs", "tests/scripts/setup-hub.spec.mjs")
    paths = [":(icase)" + item for item in protected]
    return bool(git(path, "diff", "--no-renames", "--name-only", base, tip, "--", *paths))


# Recovery refs are independent of normal branch publication. Only include saved
# game source. Never walk the user's home, reuse their index or publish private ancestors.
SOURCE = re.compile(r"(?:src/(?:games|framework)/.+\.(?:lua|luau|json)|projects/[^/]+\.project\.json|tests/(?!scripts/).+\.(?:lua|luau|mjs|py|sh|json)|docs/escapa-pueblo/.+\.md|studio-backups/[^/]+\.rbxlx)$", re.I)
PRIVATE = re.compile(rb"(?i)(?:-----BEGIN [^\n]*PRIVATE KEY|gh[pousr]_[a-z0-9]{20,}|github_pat_|AKIA[A-Z0-9]{16}|\.ROBLOSECURITY|discord(?:app)?\.com/api/webhooks/|(?:api[_-]?key|token|password|secret|authorization)\s*[\"']?\s*[:=]\s*[\"']?(?!game\.HttpService:GenerateGUID\()[a-z0-9._+/=-]{12,}|[0-9]{8,}:[a-z0-9_-]{32,})")


@functools.lru_cache(maxsize=256)
def checked_blob(path, f, size, stamp):
    raw = f.read_bytes()
    if len(raw) != size or f.stat().st_mtime_ns != stamp:
        raise RuntimeError("File changed during checkpoint")
    if b"\x00" in raw or PRIVATE.search(raw):
        return None
    return git(path, "hash-object", "-w", "--stdin", stdin=raw)


def capture(path, branch, device):
    head = git(path, "rev-parse", "HEAD")
    unseen = git(path, "rev-list", "--first-parent", head, "--not", "--remotes=origin").splitlines()
    base = git(path, "rev-parse", unseen[-1] + "^") if unseen else head
    if unseen and not git(path, "branch", "-r", "--contains", base, "--list", "origin/*"):
        return
    names = set(git(path, "diff", "--no-renames", "--name-only", "-z", base, "--").split("\0"))
    names.update(git(path, "ls-files", "-oz", "--exclude-standard").split("\0"))
    folder = path / "studio-backups"
    if folder.is_dir() and not folder.is_symlink() and not getattr(folder, "is_junction", lambda: False)():
        names.update(p.relative_to(path).as_posix() for p in folder.glob("*.rbxlx"))
    slot = hashlib.sha256(str(path).encode()).hexdigest()[:7]
    ref = f"refs/aura67/{device}-{slot}/{branch}"
    old = git(path, "rev-parse", "--verify", "--quiet", ref, optional=True)
    previous = {}
    if old and any(names):
        for record in git(path, "ls-tree", "-r", "-z", old).split("\0"):
            if record:
                info, key = record.split("\t", 1)
                previous[key] = info.split()[-1]
    changes = []
    for name in sorted(names):
        if not SOURCE.fullmatch(name) or name.lower().startswith(("src/games/lumen/", "tests/lumen/")):
            continue
        if any(s.startswith(".") or s.lower() in {"node_modules", "vendor", "build", "packages", "private", "secrets"} for s in name.split("/")):
            continue
        f = path / name
        if f.resolve() != f.absolute() or f.is_symlink():
            continue
        if not f.exists():
            changes.append(f"0 {'0'*40}\t{name}\0")
            continue
        if not f.is_file() or f.stat().st_size > (90 if name.endswith(".rbxlx") else 2)*1024*1024:
            print("Skipped oversized file", name)
            continue
        stat = f.stat()
        known = previous.get(name)
        digest = hashlib.sha1(f"blob {stat.st_size}\0".encode(), usedforsecurity=False)
        with f.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                digest.update(chunk)
        sha = known if known == digest.hexdigest() else checked_blob(path, f, stat.st_size, stat.st_mtime_ns)
        if not sha:
            print("Skipped sensitive or binary file", name)
            continue
        mode = "100755" if name.endswith(".sh") else "100644"
        changes.append(f"{mode} {sha}\t{name}\0")
    if not changes:
        return
    with tempfile.TemporaryDirectory() as temp:
        index = {"GIT_INDEX_FILE": str(Path(temp) / "index")}
        git(path, "read-tree", base, extra=index)
        git(path, "update-index", "-z", "--index-info", extra=index, stdin="".join(changes).encode())
        tree = git(path, "write-tree", extra=index)
    if tree == git(path, "rev-parse", (old or base) + "^{tree}") or git(path, "rev-parse", "HEAD") != head:
        return
    if git(path, "symbolic-ref", "--short", "HEAD", optional=True) != branch:
        return
    snap = git(path, "-c", "user.name=Aura67 Backup", "-c", "user.email=backup@users.noreply.github.com",
               "commit-tree", tree, "-p", old or base, "-m", f"wip: {branch} from {base[:12]} (unverified)")
    git(path, "update-ref", ref, snap, old or "0"*40)
    print("Saved", ref, snap[:10])


def checkpoints(root, send=True):
    validate(root)
    device = git(root, "config", "--local", "--get", "aura67.device", optional=True)
    if not re.fullmatch("[a-f0-9]{10}", device):
        device = os.urandom(5).hex()
        git(root, "config", "--local", "aura67.device", device)
    active_refs = set()
    for record in git(root, "worktree", "list", "--porcelain", "-z").split("\0\0"):
        lines = record.split("\0")
        path = Path(lines[0].removeprefix("worktree "))
        branch = next((v[18:] for v in lines if v.startswith("branch refs/heads/")), "")
        if not branch or not path.is_dir() or branch.startswith("backup/") or any(v.startswith("locked") for v in lines):
            continue
        slot = hashlib.sha256(str(path).encode()).hexdigest()[:7]
        active_refs.add(f"refs/aura67/{device}-{slot}/{branch}")
        try:
            gitdir = Path(git(path, "rev-parse", "--absolute-git-dir"))
            if any((gitdir / flag).exists() for flag in ("index.lock", "MERGE_HEAD", "rebase-apply", "rebase-merge", "CHERRY_PICK_HEAD")):
                continue
            capture(path, branch, device)
        except (OSError, RuntimeError, subprocess.SubprocessError) as exc:
            print(f"{branch}: checkpoint pending ({type(exc).__name__})")
    if send:
        for line in git(root, "for-each-ref", "--format=%(refname) %(objectname)", "refs/aura67/").splitlines():
            ref, tip = line.split()
            if ref not in active_refs:
                continue
            dest = "backup/" + ref.removeprefix("refs/aura67/")
            remote = git(root, "rev-parse", "--verify", "--quiet", "refs/remotes/origin/" + dest, optional=True)
            if remote != tip:
                publish(root, dest, tip)


def sync(root):
    validate(root)
    git(root, "fetch", "--prune", "--no-tags", "--no-recurse-submodules", "origin",
        "+refs/heads/*:refs/remotes/origin/*")
    for record in git(root, "worktree", "list", "--porcelain", "-z").split("\0\0"):
        lines = record.split("\0")
        path = Path(lines[0].removeprefix("worktree "))
        branch = next((line[18:] for line in lines if line.startswith("branch refs/heads/")), "")
        if not branch or not path.is_dir() or any(l.startswith("locked") for l in lines):
            continue
        if branch != "main" and git(path, "config", "--local", "--get",
                                     f"branch.{branch}.aura67Share", optional=True) != "true":
            continue
        if git(path, "status", "--porcelain", "--untracked-files=normal"):
            print(f"{branch}: uncommitted changes, fetch only")
            continue
        gitdir = Path(git(path, "rev-parse", "--absolute-git-dir"))
        if any((gitdir / x).exists() for x in ["index.lock", "rebase-apply", "rebase-merge",
                                                "MERGE_HEAD", "CHERRY_PICK_HEAD", "REVERT_HEAD", "sequencer"]):
            print(f"{branch}: busy, fetch only")
            continue
        local = git(path, "rev-parse", "HEAD")
        remote = git(path, "rev-parse", "--verify", "--quiet", "refs/remotes/origin/" + branch, optional=True)
        if remote == local:
            continue
        if git(path, "symbolic-ref", "--short", "HEAD") != branch:
            continue
        base = git(path, "merge-base", local, remote, optional=True) if remote else ""
        if remote and touches_infrastructure(path, local, remote):
            print(f"{branch}: infrastructure changed, fetch only. Aitor review required.")
            continue
        if remote and base == local:
            if (git(path, "rev-parse", "HEAD") != local or
                    git(path, "symbolic-ref", "--short", "HEAD") != branch or
                    git(path, "status", "--porcelain", "--untracked-files=normal")):
                continue
            git(path, "-c", "merge.autoStash=false", "merge", "--no-autostash",
                "--ff-only", "--no-overwrite-ignore", remote)
            print(f"{branch}: advanced to {remote[:10]}")
        elif branch != "main" and remote and base == remote:
            publish(path, branch, local)
        else:
            print(f"{branch}: ahead, missing upstream or diverged. Manual review required.")
    print(git(root, "for-each-ref", "--sort=-committerdate", "--count=20",
              "--format=%(refname:short) %(objectname:short) %(committerdate:iso8601)", "refs/remotes/origin"))


def publish(path, branch, sha):
    validate(path)
    if branch == "main":
        raise RuntimeError("Automatic pushes to main are disabled.")
    git(path, "-c", "push.followTags=false", "push", "--no-recurse-submodules",
        "origin", f"{sha}:refs/heads/{branch}")
    print(f"{branch}: published {sha[:10]}")


def schedule(root, remove):
    # Run a fixed local copy, never a script from the incoming branch.
    if sys.platform != "win32":
        raise RuntimeError("Use --watch on macOS/Linux.")
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir"))
    name = "Aura67-Roblox-" + hashlib.sha256(str(common).lower().encode()).hexdigest()[:10]
    if remove:
        subprocess.run(["schtasks", "/Delete", "/TN", name, "/F"], check=True)
        return
    target = common / "aura67-sync.py"
    if not target.exists() or target.read_bytes() != Path(__file__).read_bytes():
        shutil.copyfile(__file__, target.with_suffix(".tmp"))
        target.with_suffix(".tmp").replace(target)
    canonical = Path(git(root, "worktree", "list", "--porcelain", "-z").split("\0")[0][9:])
    pythonw = str(Path(sys.executable).with_name("pythonw.exe"))
    command = subprocess.list2cmdline([pythonw, "-I", str(target), "--root", str(canonical), "--background"])
    subprocess.run(["schtasks", "/Create", "/SC", "MINUTE", "/MO", "1", "/TN", name,
                    "/TR", command, "/IT", "/F"], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path.cwd())
    modes = parser.add_mutually_exclusive_group()
    for flag in ["share", "unshare", "install", "uninstall", "watch", "background"]:
        modes.add_argument("--" + flag, action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    validate(root)
    if args.uninstall:
        return schedule(root, True)
    if args.install:
        schedule(root, False)
    if args.share or args.unshare:
        branch = git(root, "symbolic-ref", "--short", "HEAD")
        if args.share:
            if git(root, "status", "--porcelain"):
                raise RuntimeError("Commit or set aside edits before sharing.")
            git(root, "fetch", "--no-tags", "origin", "main")
            tip = git(root, "rev-parse", "HEAD")
            base = git(root, "merge-base", "origin/main", tip)
            if touches_infrastructure(root, base, tip):
                raise RuntimeError("Infrastructure requires manual publication by Aitor.")
            publish(root, branch, tip)
        git(root, "config", "--local", f"branch.{branch}.aura67Share", str(args.share).lower())
    if args.background:
        log = Path(__file__).with_suffix(".log")
        sys.stdout = sys.stderr = log.open("w", encoding="utf8", buffering=1)
        print(time.strftime("%Y-%m-%d %H:%M:%S"))
    tick = 0
    started = time.monotonic()
    while True:
        try:
            checkpoints(root, tick % 2 == 0)
            if tick % 4 == 0:
                sync(root)
        except (RuntimeError, subprocess.SubprocessError, OSError) as exc:
            if not (args.watch or args.background):
                raise
            print(type(exc).__name__, "sync will retry")
        tick += 1
        if not args.watch and (not args.background or tick >= 4):
            break
        if time.monotonic() > started + tick * 15:
            started = time.monotonic() - tick * 15
        time.sleep(max(0, started + tick * 15 - time.monotonic()))


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, subprocess.SubprocessError, OSError) as exc:
        sys.exit(str(exc) if isinstance(exc, RuntimeError) else "Sync failed: " + type(exc).__name__)
