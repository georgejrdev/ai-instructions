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

@test "install creates the managed set, lock and blocks in all three files" {
  run "$AII" install "$CONSUMER" --version v1.0.0 --module java
  [ "$status" -eq 0 ]

  [ -d "$CONSUMER/.ai-instructions" ]
  [ -f "$CONSUMER/.ai-instructions.lock" ]
  [ -f "$CONSUMER/.ai-instructions/core/README.md" ]
  [ ! -f "$CONSUMER/.ai-instructions/README.md" ]
  [ -f "$CONSUMER/.ai-instructions/core/ci-cd.md" ]
  [ -f "$CONSUMER/.ai-instructions/core/commits-and-branches.md" ]
  [ -f "$CONSUMER/.ai-instructions/core/documentation.md" ]
  [ -f "$CONSUMER/.ai-instructions/core/written-tests.md" ]
  [ -f "$CONSUMER/.ai-instructions/modules/java/INSTRUCTIONS.md" ]

  local file
  for file in AGENTS.md CLAUDE.md .cursorrules; do
    [ -f "$CONSUMER/$file" ]
    [ "$(block_count "$CONSUMER/$file")" -eq 1 ]
  done

  local lock="$CONSUMER/.ai-instructions.lock"
  grep -qx 'version=1.0.0' "$lock"
  grep -q '^source=.' "$lock"
  grep -qx 'module=java' "$lock"

  local expected actual
  expected="$(cd "$CONSUMER/.ai-instructions" && find . -type f | sed 's#^\./##' | LC_ALL=C sort)"
  actual="$(awk 'length($1) == 64 && $1 ~ /^[0-9a-f]+$/ { print $2 }' "$lock" | LC_ALL=C sort)"
  [ "$expected" = "$actual" ]
}

@test "install of the same version changes no file and does not duplicate the block" {
  "$AII" install "$CONSUMER" --version v1.0.0 --module java >/dev/null
  local before after
  before="$(hash_tree "$CONSUMER")"

  run "$AII" install "$CONSUMER" --version v1.0.0 --module java

  [ "$status" -eq 0 ]
  after="$(hash_tree "$CONSUMER")"
  [ "$before" = "$after" ]
  [ "$(block_count "$CONSUMER/AGENTS.md")" -eq 1 ]
}

@test "install preserves content outside the managed block in an existing AGENTS.md" {
  printf '# Local project\n\nKeep this line.\n' > "$CONSUMER/AGENTS.md"

  run "$AII" install "$CONSUMER" --version v1.0.0
  [ "$status" -eq 0 ]

  grep -qxF '# Local project' "$CONSUMER/AGENTS.md"
  grep -qxF 'Keep this line.' "$CONSUMER/AGENTS.md"
  grep -qF '## AI instructions' "$CONSUMER/AGENTS.md"
  [ "$(block_count "$CONSUMER/AGENTS.md")" -eq 1 ]
}

@test "install --module java installs the module and without --module it does not" {
  local with_module="$TEST_TMP/with-module"
  local without_module="$TEST_TMP/without-module"
  make_consumer "$with_module"
  make_consumer "$without_module"

  run "$AII" install "$with_module" --version v1.0.0 --module java
  [ "$status" -eq 0 ]
  [ -f "$with_module/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  grep -qF 'Installed modules: java.' "$with_module/AGENTS.md"
  grep -qx 'module=java' "$with_module/.ai-instructions.lock"

  run "$AII" install "$without_module" --version v1.0.0
  [ "$status" -eq 0 ]
  [ ! -d "$without_module/.ai-instructions/modules" ]
  grep -qF 'Installed modules: none.' "$without_module/AGENTS.md"
  ! grep -q '^module=' "$without_module/.ai-instructions.lock"
}

@test "install over .ai-instructions without a lock aborts with exit 3 and changes nothing" {
  mkdir -p "$CONSUMER/.ai-instructions/core"
  printf 'custom readme\n' > "$CONSUMER/.ai-instructions/README.md"
  printf 'custom core\n' > "$CONSUMER/.ai-instructions/core/ci-cd.md"
  local before after
  before="$(hash_tree "$CONSUMER")"

  run "$AII" install "$CONSUMER" --version v1.0.0

  [ "$status" -eq 3 ]
  after="$(hash_tree "$CONSUMER")"
  [ "$before" = "$after" ]
  [ ! -f "$CONSUMER/.ai-instructions.lock" ]
  grep -qxF 'custom readme' "$CONSUMER/.ai-instructions/README.md"
}

@test "install --adopt registers tag hashes and reports existing files as modified" {
  mkdir -p "$CONSUMER/.ai-instructions/core"
  printf 'custom readme\n' > "$CONSUMER/.ai-instructions/core/README.md"

  run "$AII" install "$CONSUMER" --version v1.0.0 --adopt

  [ "$status" -eq 0 ]
  [[ "$output" == *"modified: core/README.md"* ]]
  grep -qx 'version=1.0.0' "$CONSUMER/.ai-instructions.lock"

  local tag_hash lock_hash
  tag_hash="$(git -C "$PACK" show v1.0.0:core/README.md | sha256sum | awk '{print $1}')"
  lock_hash="$(awk '$2 == "core/README.md" { print $1 }' "$CONSUMER/.ai-instructions.lock")"
  [ "$tag_hash" = "$lock_hash" ]

  grep -qxF 'custom readme' "$CONSUMER/.ai-instructions/core/README.md"
  [ -f "$CONSUMER/.ai-instructions/core/ci-cd.md" ]
}

@test "install --force at the same version restores modified and missing managed files" {
  run "$AII" install "$CONSUMER" --version v1.0.0
  [ "$status" -eq 0 ]

  printf '\nlocal edit\n' >>"$CONSUMER/.ai-instructions/core/ci-cd.md"
  rm -f "$CONSUMER/.ai-instructions/core/written-tests.md"

  run "$AII" install "$CONSUMER" --version v1.0.0 --force

  [ "$status" -eq 0 ]
  [[ "$output" == *"Restored v1.0.0"* ]]
  [ -f "$CONSUMER/.ai-instructions/core/ci-cd.md.bak" ]
  grep -qF 'local edit' "$CONSUMER/.ai-instructions/core/ci-cd.md.bak"
  [ -f "$CONSUMER/.ai-instructions/core/written-tests.md" ]

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 0 ]
}

@test "install --module on an already installed version adds the module" {
  "$AII" install "$CONSUMER" --version v1.0.0 >/dev/null

  run "$AII" install "$CONSUMER" --version v1.0.0 --module java

  [ "$status" -eq 0 ]
  [ -f "$CONSUMER/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  grep -qx 'module=java' "$CONSUMER/.ai-instructions.lock"
  grep -qF 'Installed modules: java.' "$CONSUMER/AGENTS.md"
}
