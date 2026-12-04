#!/usr/bin/env bash
# Creates a new kata from the template.
# Usage: scripts/new-kata.sh NAME [LANG...]
#   scripts/new-kata.sh oi2020-cukierki cpp python go
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
name=$1; shift
dest="$root/katas/$name"
[[ -e "$dest" ]] && { echo "$dest already exists" >&2; exit 1; }
cp -r "$root/templates/kata" "$dest"
sed -i "s/{{NAME}}/$name/g" "$dest/README.md"
for l in "$@"; do mkdir -p "$dest/solutions/$l"; done
echo "Created $dest"
