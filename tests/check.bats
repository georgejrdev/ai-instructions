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

@test "check exits 0 and prints ok for an intact installation" {
  run "$AII" check "$CONSUMER"

  [ "$status" -eq 0 ]
  [[ "$output" == *"ok"* ]]
}

@test "check exits 1 and names a modified file" {
  printf '\nlocal edit\n' >> "$CONSUMER/.ai-instructions/core/ci-cd.md"

  run "$AII" check "$CONSUMER"

  [ "$status" -eq 1 ]
  [[ "$output" == *"modified: core/ci-cd.md"* ]]
}

@test "check reports a missing file" {
  rm "$CONSUMER/.ai-instructions/core/written-tests.md"

  run "$AII" check "$CONSUMER"

  [ "$status" -eq 1 ]
  [[ "$output" == *"missing: core/written-tests.md"* ]]
}

@test "check --ignore suppresses only the current run" {
  printf '\nlocal edit\n' >> "$CONSUMER/.ai-instructions/core/ci-cd.md"

  run "$AII" check "$CONSUMER" --ignore core/ci-cd.md
  [ "$status" -eq 0 ]

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 1 ]
  [[ "$output" == *"modified: core/ci-cd.md"* ]]
}

@test "check exits 4 when the configuration does not exist" {
  mkdir -p "$TEST_TMP/empty-config"

  run env XDG_CONFIG_HOME="$TEST_TMP/empty-config" "$AII" check "$CONSUMER"

  [ "$status" -eq 4 ]
}

@test "check exits 4 when the repository has no lock" {
  local bare="$TEST_TMP/no-lock"
  make_consumer "$bare"

  run "$AII" check "$bare"

  [ "$status" -eq 4 ]
}

@test "check does not touch the network and exits 0 with an unreachable remote" {
  git -C "$PACK" remote add origin "https://invalid.invalid/ai-instructions.git"

  run timeout 15 "$AII" check "$CONSUMER"

  [ "$status" -eq 0 ]
}

@test "check resolves the repository from the current directory" {
  run bash -c 'cd "$1" && "$2" check' _ "$CONSUMER" "$AII"

  [ "$status" -eq 0 ]
  [[ "$output" == *"ok"* ]]
}
