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

@test "update moves files, lock and block to the new version and leaves unmanaged files alone" {
  printf 'keep me\n' > "$CONSUMER/notes.txt"
  local notes_before
  notes_before="$(sha256sum "$CONSUMER/notes.txt" | awk '{print $1}')"
  printf '# Local\n\n<!-- ai-instructions:begin -->\nstale block\n<!-- ai-instructions:end -->\n' > "$CONSUMER/AGENTS.md"

  run "$AII" update "$CONSUMER" --version v1.1.0
  [ "$status" -eq 0 ]

  grep -qx 'version=1.1.0' "$CONSUMER/.ai-instructions.lock"
  grep -qF 'Promoted line for v1.1.0.' "$CONSUMER/.ai-instructions/core/ci-cd.md"
  grep -qxF '# Local' "$CONSUMER/AGENTS.md"
  grep -qF '## AI instructions' "$CONSUMER/AGENTS.md"
  ! grep -qF 'stale block' "$CONSUMER/AGENTS.md"
  [ "$(block_count "$CONSUMER/AGENTS.md")" -eq 1 ]
  [ "$(sha256sum "$CONSUMER/notes.txt" | awk '{print $1}')" = "$notes_before" ]
}

@test "update aborts with exit 3 and changes nothing when a managed file was edited" {
  printf '\nlocal edit\n' >> "$CONSUMER/.ai-instructions/core/ci-cd.md"
  local before after
  before="$(hash_tree "$CONSUMER")"

  run "$AII" update "$CONSUMER" --version v1.1.0

  [ "$status" -eq 3 ]
  [[ "$output" == *"conflict: core/ci-cd.md"* ]]
  after="$(hash_tree "$CONSUMER")"
  [ "$before" = "$after" ]
  [ ! -f "$CONSUMER/.ai-instructions/core/ci-cd.md.bak" ]
}

@test "update --force overwrites the edited file and writes a .bak" {
  printf '\nlocal edit\n' >> "$CONSUMER/.ai-instructions/core/ci-cd.md"

  run "$AII" update "$CONSUMER" --version v1.1.0 --force

  [ "$status" -eq 0 ]
  [ -f "$CONSUMER/.ai-instructions/core/ci-cd.md.bak" ]
  grep -qF 'local edit' "$CONSUMER/.ai-instructions/core/ci-cd.md.bak"
  grep -qF 'Promoted line for v1.1.0.' "$CONSUMER/.ai-instructions/core/ci-cd.md"
  grep -qx 'version=1.1.0' "$CONSUMER/.ai-instructions.lock"

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 0 ]
}
