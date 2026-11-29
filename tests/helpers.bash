#!/usr/bin/env bash
# Shared fixtures for the aii bats suite.

AII_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AII="$AII_ROOT/bin/aii"

setup_tmp() {
  local base="${TMPDIR:-/tmp}/opencode"
  mkdir -p "$base"
  TEST_TMP="$(mktemp -d "$base/aii-test.XXXXXX")"
  export TEST_TMP
  export XDG_CONFIG_HOME="$TEST_TMP/config"
  mkdir -p "$XDG_CONFIG_HOME"
}

teardown_tmp() {
  if [ -n "${TEST_TMP:-}" ] && [ -d "$TEST_TMP" ]; then
    rm -rf "$TEST_TMP"
  fi
}

# make_pack creates a git pack with tags v1.0.0 and v1.1.0.
# v1.1.0 differs from v1.0.0 only in core/ci-cd.md.
make_pack() {
  PACK="$TEST_TMP/pack"
  mkdir -p "$PACK"
  cp -R "$AII_ROOT/core" "$AII_ROOT/languages" "$AII_ROOT/README.md" "$AII_ROOT/VERSION" "$PACK/"
  (
    cd "$PACK" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
    git add -A
    git commit -qm "chore: initial pack"
    git tag v1.0.0
    printf '\nPromoted line for v1.1.0.\n' >>core/ci-cd.md
    git add -A
    git commit -qm "docs: bump ci-cd for v1.1.0"
    git tag v1.1.0
  )
}

make_consumer() {
  local dir=$1
  mkdir -p "$dir"
  (
    cd "$dir" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
  )
}

init_config() {
  local pack=$1
  shift
  "$AII" init --pack-path "$pack" "$@" >/dev/null
}

hash_tree() {
  local dir=$1
  (
    cd "$dir" || exit 1
    find . -type f -not -path './.git/*' -exec sha256sum {} + | LC_ALL=C sort
  ) | sha256sum | awk '{print $1}'
}

block_count() {
  grep -cF '<!-- ai-instructions:begin -->' "$1"
}
