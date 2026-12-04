#!/usr/bin/env bash
# Checks solutions against tests/*.in -> tests/*.out.
# Usage: scripts/test.sh [KATA_DIR] [LANG]
#   scripts/test.sh                              # all katas, all languages
#   scripts/test.sh katas/pa2013-raper python    # one kata, one language
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
source "$root/scripts/lang.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

katas=("${1:-$root/katas/*}")
lang=${2:-*}
fail=0
for dir in ${katas[@]}; do
    dir=${dir%/}
    for src in "$dir"/solutions/$lang/solution.*; do
        [[ -f "$src" ]] || continue
        l=$(basename "$(dirname "$src")")
        mkdir -p "$tmp/$l"
        if ! cmd=$(build_solution "$src" "$tmp/$l"); then
            echo "FAIL $(basename "$dir") [$l]: build failed"; fail=1; continue
        fi
        for in in "$dir"/tests/*.in; do
            [[ -f "$in" ]] || continue
            if diff -q <($cmd < "$in") "${in%.in}.out" > /dev/null; then
                echo "PASS $(basename "$dir") [$l] $(basename "$in")"
            else
                echo "FAIL $(basename "$dir") [$l] $(basename "$in")"; fail=1
            fi
        done
    done
done
exit $fail
