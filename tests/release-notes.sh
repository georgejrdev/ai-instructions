#!/bin/sh
# Print release notes grouped by conventional commit type.
# Commits are taken between the previous tag and <tag>; no network is used.
set -eu

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <tag>" >&2
  exit 2
fi

tag=$1

if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null 2>&1; then
  echo "release-notes: tag not found: $tag" >&2
  exit 1
fi

prev=$(git describe --tags --abbrev=0 "$tag^" 2>/dev/null || true)
if [ -n "$prev" ]; then
  range="$prev..$tag"
else
  range="$tag"
fi

tmp=$(mktemp "${TMPDIR:-/tmp}/aii-release-notes.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT HUP INT TERM

git log --no-merges --format='%s' "$range" >"$tmp"

for type in feat fix docs refactor perf test build ci style chore; do
  matches=$(grep -E "^${type}(\([^)]*\))?!?:" "$tmp" || true)
  if [ -n "$matches" ]; then
    printf '### %s\n\n' "$type"
    printf '%s\n' "$matches" | sed 's/^/- /'
    printf '\n'
  fi
done
