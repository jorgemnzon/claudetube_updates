#!/usr/bin/env bash
# Exports the Claudetube changes of a NewPipe checkout (default: the parent folder) as a patch.
# Usage: ./export.sh [checkout]
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source="${1:-$here/..}"
cd "$source"
base="$(git describe --tags --abbrev=0 --match 'v*')"
# a separate index, so that whatever is staged in the checkout stays as it is
index="$(mktemp)"
trap 'rm -f "$index"' EXIT
cp "$(git rev-parse --git-path index)" "$index"
export GIT_INDEX_FILE="$index"
git add -A
git diff --cached --binary --no-renames "$base" > "$here/claudetube.patch"
echo "$base" > "$here/base.txt"
git diff --cached --shortstat "$base"
