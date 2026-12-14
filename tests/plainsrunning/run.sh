#!/usr/bin/env bash
# Standalone model checks only. Run from any working directory.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
include="$here/../../src/Racials/Tauren"
build=$(mktemp -d)
trap 'rm -rf -- "$build"' EXIT
for mode in debug optimized; do
    flags=(-O2)
    if [[ "$mode" == debug ]]; then flags=(-O0 -g -fsanitize=undefined); fi
    for source in "$here"/test_*.cpp; do
        "${CXX:-g++}" -std=c++17 -Wall -Wextra -Werror "${flags[@]}" -I "$include" "$source" -o "$build/test"
        printf '%s %s: ' "$mode" "$(basename "$source")"
        "$build/test"
    done
done
