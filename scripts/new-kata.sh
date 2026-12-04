#!/usr/bin/env bash
# Tworzy nowe kata z szablonu.
# Użycie: scripts/new-kata.sh NAZWA [JĘZYK...]
#   scripts/new-kata.sh oi2020-cukierki cpp python go
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
name=$1; shift
dest="$root/katas/$name"
[[ -e "$dest" ]] && { echo "$dest już istnieje" >&2; exit 1; }
cp -r "$root/templates/kata" "$dest"
sed -i "s/{{NAZWA}}/$name/g" "$dest/README.md"
for l in "$@"; do mkdir -p "$dest/solutions/$l"; done
echo "Utworzono $dest"
