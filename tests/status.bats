#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
  make_pack
}

teardown() {
  teardown_tmp
}

@test "status lists two consumers and exits 0 when both are ok" {
  local root="$TEST_TMP/status-root"
  mkdir -p "$root"
  make_consumer "$root/c1"
  make_consumer "$root/c2"
  init_config "$PACK" --roots "$root"
  "$AII" install "$root/c1" --version v1.1.0 >/dev/null
  "$AII" install "$root/c2" --version v1.1.0 >/dev/null

  run "$AII" status

  [ "$status" -eq 0 ]
  printf '%s\n' "$output" | grep -qF "$root/c1  v1.1.0  ok"
  printf '%s\n' "$output" | grep -qF "$root/c2  v1.1.0  ok"
}

@test "status exits 1 when one consumer is modified" {
  local root="$TEST_TMP/status-root"
  mkdir -p "$root"
  make_consumer "$root/c1"
  make_consumer "$root/c2"
  init_config "$PACK" --roots "$root"
  "$AII" install "$root/c1" --version v1.1.0 >/dev/null
  "$AII" install "$root/c2" --version v1.1.0 >/dev/null
  printf '\nlocal edit\n' >> "$root/c2/.ai-instructions/core/ci-cd.md"

  run "$AII" status

  [ "$status" -eq 1 ]
  printf '%s\n' "$output" | grep -qF "$root/c1  v1.1.0  ok"
  printf '%s\n' "$output" | grep -qF "$root/c2  v1.1.0  modified"
}
