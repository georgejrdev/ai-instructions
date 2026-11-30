#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
}

teardown() {
  teardown_tmp
}

fake_repo() {
  local repo=$1
  mkdir -p "$repo/tests" "$repo/docs/human_guide/en" "$repo/docs/human_guide/pt-BR"
  cp "$AII_ROOT/tests/docs-check.sh" "$repo/tests/docs-check.sh"
}

@test "docs-check fails clearly when docs/human_guide is absent" {
  local repo="$TEST_TMP/no-docs"
  mkdir -p "$repo/tests"
  cp "$AII_ROOT/tests/docs-check.sh" "$repo/tests/docs-check.sh"

  run sh "$repo/tests/docs-check.sh"

  [ "$status" -eq 1 ]
  [[ "$output" == *"does not exist"* ]]
}

@test "docs-check accepts mirrored trees with resolving links" {
  local repo="$TEST_TMP/good-docs"
  fake_repo "$repo"
  printf '# EN\n\n[PT](../pt-BR/README.md)\n' > "$repo/docs/human_guide/en/README.md"
  printf '# PT\n\n[EN](../en/README.md)\n' > "$repo/docs/human_guide/pt-BR/README.md"

  run sh "$repo/tests/docs-check.sh"

  [ "$status" -eq 0 ]
}

@test "docs-check detects a missing mirror" {
  local repo="$TEST_TMP/bad-parity"
  fake_repo "$repo"
  printf '# EN\n' > "$repo/docs/human_guide/en/README.md"
  printf '# PT\n' > "$repo/docs/human_guide/pt-BR/README.md"
  printf 'orphan\n' > "$repo/docs/human_guide/pt-BR/extra.md"

  run sh "$repo/tests/docs-check.sh"

  [ "$status" -eq 1 ]
  [[ "$output" == *"not mirrors"* ]]
}

@test "docs-check detects a broken relative link" {
  local repo="$TEST_TMP/bad-link"
  fake_repo "$repo"
  printf '# EN\n\n[bad](missing.md)\n' > "$repo/docs/human_guide/en/README.md"
  printf '# PT\n\n[bad](missing.md)\n' > "$repo/docs/human_guide/pt-BR/README.md"

  run sh "$repo/tests/docs-check.sh"

  [ "$status" -eq 1 ]
  [[ "$output" == *"broken link"* ]]
}

@test "docs-check detects a broken relative link in the root README" {
  local repo="$TEST_TMP/bad-root-link"
  fake_repo "$repo"
  printf '# EN\n' > "$repo/docs/human_guide/en/README.md"
  printf '# PT\n' > "$repo/docs/human_guide/pt-BR/README.md"
  printf '[bad](missing.md)\n' > "$repo/README.md"

  run sh "$repo/tests/docs-check.sh"

  [ "$status" -eq 1 ]
  [[ "$output" == *"broken link"* ]]
}
