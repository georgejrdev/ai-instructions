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
}

teardown() {
  teardown_tmp
}

@test "check rejects a lock path that escapes the repository" {
  "$AII" install "$CONSUMER" --version v1.0.0 >/dev/null
  printf 'deadbeef  ../../escape.md\n' >>"$CONSUMER/.ai-instructions.lock"

  run "$AII" check "$CONSUMER"

  [ "$status" -eq 5 ]
  [[ "$output" == *"invalid path in lock"* ]]
  [ ! -e "$TEST_TMP/escape.md" ]
}

@test "a symlinked managed file is reported, never overwritten, and never promoted" {
  "$AII" install "$CONSUMER" --version v1.0.0 >/dev/null
  local target="$TEST_TMP/target"
  printf 'secret\n' >"$target"
  rm -f "$CONSUMER/.ai-instructions/core/ci-cd.md"
  ln -s "$target" "$CONSUMER/.ai-instructions/core/ci-cd.md"

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 1 ]
  [[ "$output" == *"modified: core/ci-cd.md"* ]]

  run "$AII" update "$CONSUMER" --version v1.1.0
  [ "$status" -eq 3 ]
  [[ "$output" == *"conflict: core/ci-cd.md"* ]]

  run "$AII" update "$CONSUMER" --version v1.1.0 --force
  [ "$status" -eq 3 ]
  [[ "$output" == *"symbolic link"* ]]

  run "$AII" promote core/ci-cd.md "$CONSUMER"
  [ "$status" -eq 3 ]
  [[ "$output" == *"symbolic link"* ]]

  [ "$(cat "$target")" = "secret" ]
}

@test "install refuses a symlinked managed block file" {
  local target="$TEST_TMP/target"
  printf 'keep\n' >"$target"
  ln -s "$target" "$CONSUMER/AGENTS.md"

  run "$AII" install "$CONSUMER" --version v1.0.0

  [ "$status" -eq 3 ]
  [[ "$output" == *"symbolic link"* ]]
  [ "$(cat "$target")" = "keep" ]
  [ ! -d "$CONSUMER/.ai-instructions" ]
}

@test "install aborts before writing when the managed block is unterminated" {
  printf '# Local\n\n<!-- ai-instructions:begin -->\nstale\n' >"$CONSUMER/AGENTS.md"
  local before
  before="$(hash_tree "$CONSUMER")"

  run "$AII" install "$CONSUMER" --version v1.0.0

  [ "$status" -eq 3 ]
  [[ "$output" == *"unterminated"* ]]
  [ "$(hash_tree "$CONSUMER")" = "$before" ]
}

@test "the lock strips credentials from the pack origin URL" {
  git -C "$PACK" remote add origin "https://user:secret@example.com/x.git"

  "$AII" install "$CONSUMER" --version v1.0.0 >/dev/null

  local source
  source="$(sed -n 's/^source=//p' "$CONSUMER/.ai-instructions.lock")"
  [ "$source" = "https://example.com/x.git" ]
}
