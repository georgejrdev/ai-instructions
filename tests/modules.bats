#!/usr/bin/env bats
#
# Tests for the module rename: legacy locks, migration, empty-directory
# pruning and the tag fallback. The suite builds its own pack with a legacy
# tag (languages/) and a migrated tag (modules/), so it needs no Docker and
# no network.

load helpers

setup() {
  setup_tmp
  make_module_pack
  CONSUMER="$TEST_TMP/consumer"
  ROOT="$TEST_TMP/root"
  mkdir -p "$ROOT"
  init_config "$PACK" --roots "$ROOT"
}

teardown() {
  teardown_tmp
}

# make_module_pack creates a pack whose v2.1.0 tree has languages/java and
# whose v3.0.0 tree has modules/java instead. The module content is identical.
make_module_pack() {
  PACK="$TEST_TMP/pack"
  mkdir -p "$PACK"
  cp -R "$AII_ROOT/core" "$PACK/"
  mkdir -p "$PACK/languages/java"
  cp "$AII_ROOT/modules/java/INSTRUCTIONS.md" "$PACK/languages/java/INSTRUCTIONS.md"
  (
    cd "$PACK" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
    git add -A
    git commit -qm "chore: legacy pack"
    git tag v2.1.0

    git rm -rq languages
    mkdir -p modules/java
    cp "$AII_ROOT/modules/java/INSTRUCTIONS.md" modules/java/INSTRUCTIONS.md
    git add -A
    git commit -qm "feat!: modules replace languages"
    git tag v3.0.0
  )
}

# make_dual_pack creates a pack whose v4.0.0 tree has both modules/java and
# languages/java, with distinguishable contents, so the preferred path is
# visible in the installed file.
make_dual_pack() {
  DUAL_PACK="$TEST_TMP/dual-pack"
  mkdir -p "$DUAL_PACK/modules/java" "$DUAL_PACK/languages/java"
  cp -R "$AII_ROOT/core" "$DUAL_PACK/"
  printf 'MODULES-CANONICAL\n' >"$DUAL_PACK/modules/java/INSTRUCTIONS.md"
  printf 'LEGACY-COPY\n' >"$DUAL_PACK/languages/java/INSTRUCTIONS.md"
  (
    cd "$DUAL_PACK" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
    git add -A
    git commit -qm "chore: pack with both module trees"
    git tag v4.0.0
  )
}

@test "a legacy lock keeps check, diff and status working" {
  make_consumer "$CONSUMER"

  run "$AII" install "$CONSUMER" --version v2.1.0 --module java
  [ "$status" -eq 0 ]
  [ -f "$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md" ]

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok"* ]]

  run "$AII" status --root "$TEST_TMP"
  [ "$status" -ne 5 ]
  [[ "$output" == *"$CONSUMER"* ]]
  [[ "$output" == *"v2.1.0"* ]]

  printf '\nlocal edit\n' >>"$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md"

  run "$AII" diff "$CONSUMER"
  [ "$status" -eq 1 ]
  [[ "$output" == *"local edit"* ]]
}

@test "update migrates a legacy layout to modules and prunes the empty directory" {
  make_consumer "$CONSUMER"
  "$AII" install "$CONSUMER" --version v2.1.0 --module java >/dev/null

  run "$AII" update "$CONSUMER" --version v3.0.0
  [ "$status" -eq 0 ]

  [ -f "$CONSUMER/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  [ ! -e "$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md" ]
  [ ! -d "$CONSUMER/.ai-instructions/languages" ]

  local lock="$CONSUMER/.ai-instructions.lock"
  grep -qx 'version=3.0.0' "$lock"
  ! grep -q 'languages/' "$lock"
  grep -q '  modules/java/INSTRUCTIONS.md$' "$lock"
  grep -qF 'Installed modules: java.' "$CONSUMER/AGENTS.md"

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 0 ]
}

@test "a modified legacy file blocks the update and --force keeps a backup" {
  make_consumer "$CONSUMER"
  "$AII" install "$CONSUMER" --version v2.1.0 --module java >/dev/null
  printf '\nlocal edit\n' >>"$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md"
  local before after
  before="$(hash_tree "$CONSUMER")"

  run "$AII" update "$CONSUMER" --version v3.0.0
  [ "$status" -eq 3 ]
  [[ "$output" == *"conflict: languages/java/INSTRUCTIONS.md"* ]]
  after="$(hash_tree "$CONSUMER")"
  [ "$before" = "$after" ]

  run "$AII" update "$CONSUMER" --version v3.0.0 --force
  [ "$status" -eq 0 ]
  [ -f "$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md.bak" ]
  grep -qF 'local edit' "$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md.bak"
  [ -f "$CONSUMER/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  ! grep -q 'languages/' "$CONSUMER/.ai-instructions.lock"
}

@test "installing an old tag falls back to languages and a new tag installs modules" {
  local old_consumer="$TEST_TMP/old"
  make_consumer "$old_consumer"

  run "$AII" install "$old_consumer" --version v2.1.0 --module java
  [ "$status" -eq 0 ]
  [ -f "$old_consumer/.ai-instructions/languages/java/INSTRUCTIONS.md" ]
  [ ! -d "$old_consumer/.ai-instructions/modules" ]
  grep -q '  languages/java/INSTRUCTIONS.md$' "$old_consumer/.ai-instructions.lock"

  local new_consumer="$TEST_TMP/new"
  make_consumer "$new_consumer"

  run "$AII" install "$new_consumer" --version v3.0.0 --module java
  [ "$status" -eq 0 ]
  [ -f "$new_consumer/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  [ ! -d "$new_consumer/.ai-instructions/languages" ]
  grep -q '  modules/java/INSTRUCTIONS.md$' "$new_consumer/.ai-instructions.lock"
}

@test "unmanaged content under languages survives the update" {
  make_consumer "$CONSUMER"
  "$AII" install "$CONSUMER" --version v2.1.0 --module java >/dev/null
  mkdir -p "$CONSUMER/.ai-instructions/languages/local"
  printf 'keep me\n' >"$CONSUMER/.ai-instructions/languages/local/notes.txt"

  run "$AII" update "$CONSUMER" --version v3.0.0
  [ "$status" -eq 0 ]

  [ -f "$CONSUMER/.ai-instructions/languages/local/notes.txt" ]
  grep -qxF 'keep me' "$CONSUMER/.ai-instructions/languages/local/notes.txt"
  [ -d "$CONSUMER/.ai-instructions/languages" ]
  [ ! -e "$CONSUMER/.ai-instructions/languages/java/INSTRUCTIONS.md" ]
  [ -f "$CONSUMER/.ai-instructions/modules/java/INSTRUCTIONS.md" ]

  run "$AII" check "$CONSUMER"
  [ "$status" -eq 0 ]
}

@test "when a tag has both trees modules wins over languages" {
  make_dual_pack
  init_config "$DUAL_PACK" --roots "$ROOT"
  local consumer="$TEST_TMP/dual-consumer"
  make_consumer "$consumer"

  run "$AII" install "$consumer" --version v4.0.0 --module java
  [ "$status" -eq 0 ]

  [ -f "$consumer/.ai-instructions/modules/java/INSTRUCTIONS.md" ]
  grep -qxF 'MODULES-CANONICAL' "$consumer/.ai-instructions/modules/java/INSTRUCTIONS.md"
  [ ! -e "$consumer/.ai-instructions/languages/java/INSTRUCTIONS.md" ]
  [ ! -d "$consumer/.ai-instructions/languages" ]

  local lock="$consumer/.ai-instructions.lock"
  grep -q '  modules/java/INSTRUCTIONS.md$' "$lock"
  ! grep -q 'languages/' "$lock"
}
