#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
  make_pack
  CONSUMER="$TEST_TMP/consumer"
  make_consumer "$CONSUMER"
  ROOT="$TEST_TMP/root"
  mkdir -p "$ROOT"
  init_config "$PACK" --roots "$ROOT"
  "$AII" install "$CONSUMER" --version v1.0.0 >/dev/null
}

teardown() {
  teardown_tmp
}

@test "promote creates a docs/promote branch and commit without moving main" {
  printf '\npromoted change\n' >> "$CONSUMER/.ai-instructions/core/written-tests.md"
  local main_before
  main_before="$(git -C "$PACK" rev-parse main)"

  run "$AII" promote "$CONSUMER"
  [ "$status" -eq 0 ]

  local branch
  branch="$(git -C "$PACK" branch --list 'docs/promote-*' --format='%(refname:short)')"
  [ -n "$branch" ]
  [[ "$output" == *"$branch"* ]]
  [ "$(git -C "$PACK" rev-parse main)" = "$main_before" ]
  [ "$(git -C "$PACK" log -1 --format=%s "$branch")" = "docs: promote changes from $(basename "$CONSUMER")" ]
  cmp -s "$CONSUMER/.ai-instructions/core/written-tests.md" "$PACK/core/written-tests.md"
  git -C "$PACK" show "$branch:core/written-tests.md" | grep -qF 'promoted change'
}

@test "promote refuses a dirty pack with exit 3" {
  printf '\npromoted change\n' >> "$CONSUMER/.ai-instructions/core/written-tests.md"
  printf 'dirty\n' >> "$PACK/README.md"

  run "$AII" promote "$CONSUMER"

  [ "$status" -eq 3 ]
  [[ "$output" == *"not clean"* ]]
  [ -z "$(git -C "$PACK" branch --list 'docs/promote-*' --format='%(refname:short)')" ]
}

@test "promote --branch uses the given branch name" {
  printf '\npromoted change\n' >> "$CONSUMER/.ai-instructions/core/written-tests.md"

  run "$AII" promote "$CONSUMER" --branch docs/custom-promote

  [ "$status" -eq 0 ]
  [ "$(git -C "$PACK" rev-parse --abbrev-ref HEAD)" = "docs/custom-promote" ]
}

@test "promote requires --include-new for a new file" {
  printf 'new rule\n' > "$CONSUMER/.ai-instructions/core/extra.md"

  run "$AII" promote core/extra.md "$CONSUMER"
  [ "$status" -eq 3 ]
  [[ "$output" == *"--include-new"* ]]

  run "$AII" promote core/extra.md "$CONSUMER" --include-new
  [ "$status" -eq 0 ]
  git -C "$PACK" show "HEAD:core/extra.md" | grep -qxF 'new rule'
}
