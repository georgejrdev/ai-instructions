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

@test "diff prints a unified diff and exits 1 for a modified file" {
  printf '\nlocal change\n' >> "$CONSUMER/.ai-instructions/core/ci-cd.md"

  run "$AII" diff core/ci-cd.md "$CONSUMER"

  [ "$status" -eq 1 ]
  [[ "$output" == *"--- v1.0.0:core/ci-cd.md"* ]]
  [[ "$output" == *"+++ local:core/ci-cd.md"* ]]
  [[ "$output" == *"+local change"* ]]
}

@test "diff exits 0 with no output for an identical file" {
  run "$AII" diff core/ci-cd.md "$CONSUMER"

  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "diff exits 2 on bad usage" {
  run "$AII" diff a b c

  [ "$status" -eq 2 ]
}
