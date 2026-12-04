#!/usr/bin/env bash
# Sprawdza rozwiązania na testach tests/*.in -> tests/*.out.
# Użycie: scripts/test.sh [KATALOG_KATA] [JĘZYK]
#   scripts/test.sh                              # wszystkie kata, wszystkie języki
#   scripts/test.sh katas/pa2013-raper python    # jedno kata, jeden język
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
            echo "FAIL $(basename "$dir") [$l]: kompilacja"; fail=1; continue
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
