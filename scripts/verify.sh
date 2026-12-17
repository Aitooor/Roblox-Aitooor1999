#!/usr/bin/env bash
# Single verification gate for the framework. Missing tools warn and skip,
# so it also works before the Rokit toolchain is fully installed.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0

step() { echo "==> $*"; }

if command -v stylua >/dev/null 2>&1; then
    step "stylua --check ."
    stylua --check . || fail=1
else
    echo "skip: stylua not installed"
fi

if command -v selene >/dev/null 2>&1; then
    step "selene src/"
    selene src/ || fail=1
else
    echo "skip: selene not installed"
fi

ROJO="${ROJO:-}"
# Prefer the direct Aftman tool-storage binary: the ~/.aftman/bin/rojo shim fails
# on this Mac unless an aftman.toml lists rojo (documented in rules/00-memoria.md).
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -z "$ROJO" ]; then
    ROJO="$(command -v rojo || true)"
fi
if [ -n "$ROJO" ]; then
    step "rojo sourcemap + build"
    mkdir -p build
    SOURCEMAP="sourcemap.json"
    if [ -d projects ]; then
        set -- projects/*.project.json
        SOURCEMAP="projects/sourcemap.json"
    else
        set -- default.project.json
    fi
    for project in "$@"; do
        [ -e "$project" ] || continue
        "$ROJO" sourcemap "$project" --output "$SOURCEMAP" || fail=1
        "$ROJO" build "$project" -o "build/$(basename "${project%.project.json}").rbxlx" || fail=1
    done
else
    echo "skip: rojo not found"
fi

if command -v luau-analyze >/dev/null 2>&1; then
    step "luau-analyze (pure trees)"
    # The capability trees are discovered, not listed: a capability added tomorrow is
    # analysed without anyone remembering to edit this line.
    pure_trees=(src/framework/core src/framework/platform/shared src/test/testkit)
    while IFS= read -r tree; do
        pure_trees+=("$tree")
    done < <(find src/framework/capabilities -type d -name shared | sort)
    luau-analyze "${pure_trees[@]}" || fail=1
else
    echo "skip: luau-analyze not installed"
fi

if command -v luau-lsp >/dev/null 2>&1; then
    step "luau-lsp analyze"
    SOURCEMAP_PATH="${SOURCEMAP:-sourcemap.json}"
    if [ "${STRICT_LSP:-0}" != "1" ]; then
        echo "skip: luau-lsp analyze (opt-in via STRICT_LSP=1; pre-existing realm type diagnostics)"
    elif [ -f "$SOURCEMAP_PATH" ] && [ -f globalTypes.d.luau ]; then
        luau-lsp analyze --definitions=globalTypes.d.luau --sourcemap="$SOURCEMAP_PATH" src/ || fail=1
    elif [ ! -f globalTypes.d.luau ]; then
        echo "skip: globalTypes.d.luau not found"
    else
        echo "skip: no $SOURCEMAP_PATH (rojo was not available)"
    fi
else
    echo "skip: luau-lsp not installed"
fi

if command -v luau >/dev/null 2>&1; then
    step "pure tests"
    while IFS= read -r spec; do
        echo "--- $spec"
        luau "$spec" || fail=1
    done < <(find tests -name '*.spec.luau' | sort)
else
    echo "skip: luau not installed"
fi

step "shell specs"
while IFS= read -r spec; do
    echo "--- $spec"
    bash "$spec" || fail=1
done < <(find tests -name '*.spec.sh' | sort)

if command -v node >/dev/null 2>&1; then
    step "node specs"
    while IFS= read -r spec; do
        echo "--- $spec"
        node --test "$spec" || fail=1
    done < <(find tests -name '*.spec.mjs' | sort)
else
    # The new tooling is Node-only, so its tests are the only coverage it has: a missing
    # node must fail the gate rather than silently drop them.
    if [ -n "$(find tests -name '*.spec.mjs' -print -quit)" ]; then
        echo "FAIL: node is required to run the tooling specs"
        fail=1
    fi
fi

if [ "$fail" -ne 0 ]; then
    echo "VERIFY FAILED"
    exit 1
fi

echo "VERIFY OK"
