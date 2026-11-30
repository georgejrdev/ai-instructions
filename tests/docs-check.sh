#!/bin/sh
# Verify bilingual documentation parity and relative Markdown links.
set -eu

root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
docs="$root/docs/human_guide"

if [ ! -d "$docs" ]; then
  echo "docs-check: $docs does not exist yet; create the en/ and pt-BR/ documentation first." >&2
  exit 1
fi

en="$docs/en"
pt="$docs/pt-BR"

if [ ! -d "$en" ] || [ ! -d "$pt" ]; then
  echo "docs-check: both $en and $pt must exist." >&2
  exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/aii-docs-check.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

fail=0

(cd "$en" && find . -type f | LC_ALL=C sort) >"$tmp/en.files"
(cd "$pt" && find . -type f | LC_ALL=C sort) >"$tmp/pt.files"

if ! diff -u "$tmp/en.files" "$tmp/pt.files" >"$tmp/parity.diff"; then
  echo "docs-check: en/ and pt-BR/ are not mirrors:" >&2
  cat "$tmp/parity.diff" >&2
  fail=1
fi

: >"$tmp/bad-links"

{
  find "$docs" -type f -name '*.md'
  if [ -f "$root/README.md" ]; then printf '%s\n' "$root/README.md"; fi
  if [ -f "$root/AGENTS.md" ]; then printf '%s\n' "$root/AGENTS.md"; fi
  # LICENSE.md is a verbatim legal template; it is not project documentation.
  if [ -d "$root/core" ]; then find "$root/core" -type f -name '*.md' ! -name 'LICENSE.md'; fi
} | LC_ALL=C sort | while IFS= read -r file; do
  dir=$(dirname "$file")

  # Drop fenced code blocks and inline code so examples are not read as links.
  awk '
    /^[[:space:]]*(```|~~~)/ { fence = !fence; next }
    fence == 0 { print }
  ' "$file" | sed "s/\`[^\`]*\`//g" >"$tmp/body"

  {
    grep -oE '\]\([^)]+\)' "$tmp/body" 2>/dev/null |
      sed -e 's/^](//' -e 's/)$//' -e 's/^<//' -e 's/>$//' -e 's/[[:space:]].*$//' || true
    sed -n 's/^\[[^]]*\]:[[:space:]]*\([^[:space:]]*\).*/\1/p' "$tmp/body" || true
  } >"$tmp/targets"

  while IFS= read -r target; do
    [ -n "$target" ] || continue
    case "$target" in
      http://* | https://* | mailto:* | tel:* | ftp://* | //* | /*) continue ;;
    esac
    target=${target%%#*}
    [ -n "$target" ] || continue
    if [ ! -e "$dir/$target" ]; then
      printf '%s: broken link: %s\n' "$file" "$target" >>"$tmp/bad-links"
    fi
  done <"$tmp/targets"
done

if [ -s "$tmp/bad-links" ]; then
  echo "docs-check: broken relative links:" >&2
  cat "$tmp/bad-links" >&2
  fail=1
fi

exit "$fail"
