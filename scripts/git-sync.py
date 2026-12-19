"""Sync private Roblox worktrees. Never stage, commit, force push or merge branches."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

ORIGIN = re.compile(r"(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)Aitooor/Roblox(?:\.git)?/?", re.I)


def git(root, *args, optional=False):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0", GCM_INTERACTIVE="never")
    result = subprocess.run(["git", "-C", root, *args], env=env, capture_output=True,
                            encoding="utf-8", errors="replace", timeout=90,
                            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if result.returncode:
        if optional and result.returncode == 1:
            return ""
        raise RuntimeError(f"git {args[0]} failed in {root.name}. Inspect git status and origin.")
    return result.stdout.strip()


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
    subprocess.run(["schtasks", "/Create", "/SC", "MINUTE", "/MO", "3", "/TN", name,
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
        sys.stdout = sys.stderr = log.open("w", encoding="utf8")
        print(time.strftime("%Y-%m-%d %H:%M:%S"))
    while True:
        try:
            sync(root)
        except (RuntimeError, subprocess.TimeoutExpired) as exc:
            if not args.watch:
                raise
            print(type(exc).__name__, "sync will retry")
        if not args.watch:
            break
        time.sleep(180)


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, subprocess.SubprocessError, OSError) as exc:
        sys.exit(str(exc) if isinstance(exc, RuntimeError) else "Sync failed: " + type(exc).__name__)
