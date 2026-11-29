#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
  make_pack
}

teardown() {
  teardown_tmp
}

@test "init writes pack_path and roots to the XDG config" {
  local roots="$TEST_TMP/roots"
  mkdir -p "$roots"

  run "$AII" init --pack-path "$PACK" --roots "$roots"

  [ "$status" -eq 0 ]
  [ -f "$XDG_CONFIG_HOME/aii/config" ]
  grep -qxF "pack_path=$PACK" "$XDG_CONFIG_HOME/aii/config"
  grep -qxF "roots=$roots" "$XDG_CONFIG_HOME/aii/config"
}

@test "init is idempotent and does not duplicate roots" {
  local roots="$TEST_TMP/roots"
  mkdir -p "$roots"

  "$AII" init --pack-path "$PACK" --roots "$roots" >/dev/null
  "$AII" init --pack-path "$PACK" --roots "$roots" >/dev/null

  [ "$(grep -c '^roots=' "$XDG_CONFIG_HOME/aii/config")" -eq 1 ]
}

@test "init fails with exit 4 for an invalid pack path" {
  local roots="$TEST_TMP/roots"
  mkdir -p "$roots"

  run "$AII" init --pack-path "$TEST_TMP/missing-pack" --roots "$roots"

  [ "$status" -eq 4 ]
}

@test "init fails with exit 4 for an invalid root" {
  run "$AII" init --pack-path "$PACK" --roots "$TEST_TMP/missing-root"

  [ "$status" -eq 4 ]
}
