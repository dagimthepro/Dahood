#!/bin/sh
# Bundles every experience (src/Experiences/<Name>/Main.luau) into build/<Name>.luau.
# Requires darklua 0.19+ on PATH (cargo install darklua).
set -eu

cd "$(dirname "$0")"
mkdir -p build

status=0
for main in src/Experiences/*/Main.luau; do
    name=$(basename "$(dirname "$main")")
    if darklua process "$main" "build/$name.luau" --config darklua.json; then
        echo "built build/$name.luau ($(wc -c < "build/$name.luau") bytes)"
    else
        echo "FAILED: $name" >&2
        status=1
    fi
done

exit $status
