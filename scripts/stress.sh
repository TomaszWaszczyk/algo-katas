#!/usr/bin/env bash
# Stress test: porównuje solutions/<JĘZYK>/solution.* z solutions/cpp/brute.cpp
# na losowych testach z gen.py.
# Użycie: scripts/stress.sh KATALOG_KATA [JĘZYK=cpp] [ITERACJE=500]
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
source "$root/scripts/lang.sh"
dir=${1%/}; lang=${2:-cpp}; iters=${3:-500}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/sol" "$tmp/brute"
sol=$(build_solution "$(ls "$dir"/solutions/"$lang"/solution.*)" "$tmp/sol")
brute=$(build_solution "$(ls "$dir"/solutions/*/brute.* | head -1)" "$tmp/brute")
for ((i = 1; i <= iters; i++)); do
    python3 "$dir/gen.py" "$i" > "$tmp/in"
    a=$($sol < "$tmp/in"); b=$($brute < "$tmp/in")
    if [[ "$a" != "$b" ]]; then
        echo "BŁĄD na seedzie $i: $lang=$a brute=$b"; cat "$tmp/in"; exit 1
    fi
done
echo "OK [$lang]: $iters testów zgodnych z brute"
