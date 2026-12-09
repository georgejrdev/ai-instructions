#!/bin/sh
# install-tools - install the tools declared in tools.txt.
#
# This is the pack's single source of tool versions. The CI calls this script
# instead of hardcoding apt-get and curl commands in the workflow. A line with
# a URL is downloaded and verified against its sha256 and installed into
# /usr/local/bin; a line without a URL is installed from the OS package
# manager only when the command is missing or below the declared minimum.
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

TOOLS=${TOOLS_FILE:-tools.txt}
if [ ! -f "$TOOLS" ]; then
  printf 'install-tools: %s not found\n' "$TOOLS" >&2
  exit 1
fi

TMP_INSTALL=$(mktemp -d "${TMPDIR:-/tmp}/install-tools.XXXXXX") || {
  printf 'install-tools: cannot create a temporary directory\n' >&2
  exit 1
}
trap 'rm -rf "$TMP_INSTALL"' EXIT HUP INT TERM

version_ok() {
  awk -v have="$1" -v need="$2" 'BEGIN { n=split(have,a,"."); m=split(need,b,"."); for (i=1;i<=m;i++) { if ((a[i]+0) > (b[i]+0)) exit 0; if ((a[i]+0) < (b[i]+0)) exit 1 } exit 0 }'
}

installed_version() {
  "$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true
}

install_as_root() {
  tool=$1
  shift
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    printf 'install-tools: root or sudo is required to install %s\n' "$tool" >&2
    exit 1
  fi
}

valid_tool_name() {
  case "$1" in
    "" | . | .. | *[!A-Za-z0-9._-]*) return 1 ;;
  esac
  return 0
}

install_from_url() {
  name=$1
  url=$2
  sha=$3
  dest=$TMP_INSTALL/$name
  if ! command -v curl >/dev/null 2>&1; then
    printf 'install-tools: curl is required to download %s\n' "$name" >&2
    exit 1
  fi
  printf 'install-tools: downloading %s\n' "$url" >&2
  curl -fsSL -o "$dest" -- "$url" || {
    printf 'install-tools: cannot download %s\n' "$url" >&2
    exit 1
  }
  printf '%s  %s\n' "$sha" "$dest" | sha256sum -c - >/dev/null 2>&1 || {
    printf 'install-tools: checksum mismatch for %s\n' "$name" >&2
    exit 1
  }
  install_as_root "$name" install -m 0755 "$dest" "/usr/local/bin/$name"
}

install_from_apt() {
  name=$1
  printf 'install-tools: %s is missing; installing with apt-get\n' "$name" >&2
  if [ "$(id -u)" -eq 0 ]; then
    apt-get update && apt-get install -y --no-install-recommends "$name"
  elif command -v sudo >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y --no-install-recommends "$name"
  else
    printf 'install-tools: root or sudo is required to install %s\n' "$name" >&2
    exit 1
  fi
}

ensure_tool() {
  name=$1
  minimum=$2
  url=$3
  sha=$4
  if command -v "$name" >/dev/null 2>&1; then
    have=$(installed_version "$name")
    if [ -n "$have" ] && version_ok "$have" "$minimum"; then
      printf 'install-tools: %s %s is already installed\n' "$name" "$have" >&2
      return 0
    fi
    printf 'install-tools: %s is installed but below %s\n' "$name" "$minimum" >&2
  fi
  if [ -n "$url" ]; then
    install_from_url "$name" "$url" "$sha"
  else
    install_from_apt "$name"
  fi
  if ! command -v "$name" >/dev/null 2>&1; then
    printf 'install-tools: %s is still missing after installation\n' "$name" >&2
    exit 1
  fi
  have=$(installed_version "$name")
  if [ -z "$have" ] || ! version_ok "$have" "$minimum"; then
    printf 'install-tools: %s %s does not satisfy the minimum %s\n' "$name" "$have" "$minimum" >&2
    exit 1
  fi
}

line=0
while IFS=' ' read -r name minimum url sha || [ -n "$name" ]; do
  line=$((line + 1))
  [ -n "$name" ] || continue
  if [ "${name#\#}" != "$name" ]; then
    continue
  fi
  if [ -z "$minimum" ]; then
    printf 'install-tools: %s:%s: missing minimum version for %s\n' "$TOOLS" "$line" "$name" >&2
    exit 1
  fi
  if ! valid_tool_name "$name"; then
    printf 'install-tools: %s:%s: invalid tool name: %s\n' "$TOOLS" "$line" "$name" >&2
    exit 1
  fi
  ensure_tool "$name" "$minimum" "${url:-}" "${sha:-}"
done <"$TOOLS"

printf 'install-tools: all tools in %s are installed\n' "$TOOLS" >&2
