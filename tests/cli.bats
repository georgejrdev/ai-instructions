#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
  make_pack
  ROOT="$TEST_TMP/root"
  mkdir -p "$ROOT"
}

teardown() {
  teardown_tmp
}

@test "usage errors exit 2" {
  run "$AII"
  [ "$status" -eq 2 ]

  run "$AII" install
  [ "$status" -eq 2 ]

  run "$AII" unknown-command
  [ "$status" -eq 2 ]
}

@test "missing configuration exits 4" {
  mkdir -p "$TEST_TMP/empty-config"

  run env XDG_CONFIG_HOME="$TEST_TMP/empty-config" "$AII" status

  [ "$status" -eq 4 ]
}

@test "a directory without a lock is a conflict and exits 3" {
  init_config "$PACK" --roots "$ROOT"
  local consumer="$TEST_TMP/consumer"
  make_consumer "$consumer"
  mkdir -p "$consumer/.ai-instructions"
  printf 'existing\n' > "$consumer/.ai-instructions/README.md"

  run "$AII" install "$consumer" --version v1.0.0

  [ "$status" -eq 3 ]
}

@test "divergence exits 1" {
  init_config "$PACK" --roots "$ROOT"
  local consumer="$TEST_TMP/consumer"
  make_consumer "$consumer"
  "$AII" install "$consumer" --version v1.0.0 >/dev/null
  printf '\nlocal edit\n' >> "$consumer/.ai-instructions/core/ci-cd.md"

  run "$AII" check "$consumer"

  [ "$status" -eq 1 ]
}

@test "--module installs a module and --lang is rejected" {
  init_config "$PACK" --roots "$ROOT"
  local consumer="$TEST_TMP/consumer"
  make_consumer "$consumer"

  run "$AII" install "$consumer" --version v1.0.0 --module java
  [ "$status" -eq 0 ]
  [ -f "$consumer/.ai-instructions/modules/java/INSTRUCTIONS.md" ]

  run "$AII" install "$consumer" --version v1.0.0 --lang java
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown option: --lang (use --module)"* ]]

  run "$AII" install "$consumer" --version v1.0.0 --module android
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown module: android"* ]]
}
